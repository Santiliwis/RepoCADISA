<#
.SYNOPSIS
    Ejecuta todas las pruebas automáticas y deja un reporte en Markdown como evidencia.

.DESCRIPTION
    1. Backend: dotnet test sobre SGO-CADISA.slnx en Release, con resultados TRX.
    2. Frontend: vitest con resultados JSON.
    3. Escribe Documentacion\Pruebas\Reportes\Reporte-AAAA-MM-DD.md con:
       - fecha, rama y commit;
       - totales;
       - resultado por grupo de pruebas;
       - el detalle de cada falla.

    Los archivos crudos (TRX y JSON) quedan en Reportes\crudos (no se suben al repositorio).
    El reporte .md sí se sube: es la evidencia del sprint.
    Termina con código 1 si alguna prueba falla. Funciona en Windows PowerShell 5.1.

.EXAMPLE
    .\Pruebas\Generar-ReportePruebas.ps1
#>
param(
    [string]$Salida = (Join-Path (Split-Path $PSScriptRoot -Parent) "Documentacion\Pruebas\Reportes")
)

$ErrorActionPreference = "Stop"
$raiz = Split-Path $PSScriptRoot -Parent
$fecha = Get-Date
$crudos = Join-Path $Salida "crudos\$($fecha.ToString('yyyy-MM-dd_HHmm'))"
New-Item -ItemType Directory -Force -Path $crudos | Out-Null

$rama = (git -C $raiz rev-parse --abbrev-ref HEAD 2>$null)
$commit = (git -C $raiz rev-parse --short HEAD 2>$null)

# ---------- Backend ----------
Write-Host "== Backend (dotnet test)"
dotnet test (Join-Path $raiz "SGO-CADISA.slnx") -c Release --logger "trx" --results-directory $crudos | Out-Host
$backendCorrecto = $LASTEXITCODE -eq 0

$grupos = @{}
$fallas = New-Object System.Collections.Generic.List[string]
foreach ($trx in Get-ChildItem $crudos -Filter *.trx) {
    [xml]$xml = Get-Content -Raw -Encoding UTF8 $trx.FullName
    $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
    $ns.AddNamespace("t", $xml.DocumentElement.NamespaceURI)
    $clases = @{}
    foreach ($def in $xml.SelectNodes("//t:UnitTest", $ns)) {
        $metodo = $def.SelectSingleNode("t:TestMethod", $ns)
        $clases[$def.id] = ($metodo.className -split '\.')[-1]
    }
    foreach ($r in $xml.SelectNodes("//t:UnitTestResult", $ns)) {
        $clase = $clases[$r.testId]
        if (-not $grupos.ContainsKey($clase)) { $grupos[$clase] = [pscustomobject]@{ Total = 0; Correctas = 0 } }
        $grupos[$clase].Total++
        if ($r.outcome -eq "Passed") { $grupos[$clase].Correctas++ }
        else {
            $mensaje = $r.SelectSingleNode("t:Output/t:ErrorInfo/t:Message", $ns)
            $texto = if ($mensaje) { ($mensaje.InnerText -replace '\s+', ' ').Trim() } else { $r.outcome }
            $fallas.Add("- Backend · ``$($r.testName)``: $texto")
        }
    }
}

# ---------- Frontend ----------
Write-Host "== Frontend (vitest)"
$jsonVitest = Join-Path $crudos "vitest.json"
Push-Location (Join-Path $raiz "Codigo VSC\FrontEnd")
try {
    npx.cmd vitest run --reporter=default --reporter=json --outputFile.json="$jsonVitest" | Out-Host
    $frontendCorrecto = $LASTEXITCODE -eq 0
}
finally { Pop-Location }

$archivosFront = @()
if (Test-Path $jsonVitest) {
    $vitest = Get-Content -Raw -Encoding UTF8 $jsonVitest | ConvertFrom-Json
    foreach ($archivo in $vitest.testResults) {
        $nombre = ($archivo.name -replace '\\', '/') -replace '^.*/src/', 'src/'
        $correctas = @($archivo.assertionResults | Where-Object status -eq "passed").Count
        $archivosFront += [pscustomobject]@{ Archivo = $nombre; Total = @($archivo.assertionResults).Count; Correctas = $correctas }
        foreach ($a in @($archivo.assertionResults | Where-Object status -ne "passed")) {
            $texto = (($a.failureMessages -join ' ') -replace '\x1b\[[0-9;]*m', '' -replace '\s+', ' ').Trim()
            if ($texto.Length -gt 300) { $texto = $texto.Substring(0, 300) + "…" }
            $fallas.Add("- Frontend · ``$($a.fullName)``: $texto")
        }
    }
}

# ---------- Reporte ----------
$totalBack = ($grupos.Values | Measure-Object -Property Total -Sum).Sum
$okBack = ($grupos.Values | Measure-Object -Property Correctas -Sum).Sum
$totalFront = ($archivosFront | Measure-Object -Property Total -Sum).Sum
$okFront = ($archivosFront | Measure-Object -Property Correctas -Sum).Sum
$todoBien = $backendCorrecto -and $frontendCorrecto -and $fallas.Count -eq 0

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine("# Reporte de pruebas automáticas — $($fecha.ToString('dd/MM/yyyy HH:mm'))")
[void]$md.AppendLine()
[void]$md.AppendLine("Rama ``$rama``, commit ``$commit``. Generado con ``Pruebas/Generar-ReportePruebas.ps1`` en $env:COMPUTERNAME.")
[void]$md.AppendLine()
[void]$md.AppendLine("**Resultado: $(if ($todoBien) { 'TODAS CORRECTAS' } else { 'HAY FALLAS' })**")
[void]$md.AppendLine()
[void]$md.AppendLine("| Suite | Correctas | Total |")
[void]$md.AppendLine("|---|---:|---:|")
[void]$md.AppendLine("| Backend (xUnit) | $okBack | $totalBack |")
[void]$md.AppendLine("| Frontend (Vitest) | $okFront | $totalFront |")
[void]$md.AppendLine("| **Total** | **$($okBack + $okFront)** | **$($totalBack + $totalFront)** |")
[void]$md.AppendLine()
[void]$md.AppendLine("## Backend por clase de prueba")
[void]$md.AppendLine()
[void]$md.AppendLine("| Clase | Correctas | Total |")
[void]$md.AppendLine("|---|---:|---:|")
foreach ($clase in ($grupos.Keys | Sort-Object)) {
    [void]$md.AppendLine("| $clase | $($grupos[$clase].Correctas) | $($grupos[$clase].Total) |")
}
[void]$md.AppendLine()
[void]$md.AppendLine("## Frontend por archivo")
[void]$md.AppendLine()
[void]$md.AppendLine("| Archivo | Correctas | Total |")
[void]$md.AppendLine("|---|---:|---:|")
foreach ($a in ($archivosFront | Sort-Object Archivo)) {
    [void]$md.AppendLine("| ``$($a.Archivo)`` | $($a.Correctas) | $($a.Total) |")
}
[void]$md.AppendLine()
[void]$md.AppendLine("## Fallas")
[void]$md.AppendLine()
if ($fallas.Count -eq 0) { [void]$md.AppendLine("Ninguna.") } else { $fallas | ForEach-Object { [void]$md.AppendLine($_) } }

$archivoReporte = Join-Path $Salida "Reporte-$($fecha.ToString('yyyy-MM-dd')).md"
[IO.File]::WriteAllText($archivoReporte, $md.ToString(), (New-Object Text.UTF8Encoding($false)))
Write-Host ""
Write-Host "Reporte: $archivoReporte"
Write-Host "Backend $okBack/$totalBack · Frontend $okFront/$totalFront · $(if ($todoBien) { 'TODAS CORRECTAS' } else { 'HAY FALLAS' })"
if (-not $todoBien) { exit 1 }
