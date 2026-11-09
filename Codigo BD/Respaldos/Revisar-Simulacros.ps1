<#
.SYNOPSIS
  Revisa que cada trimestre tenga un simulacro de restauración que cumple RPO y RTO.

.DESCRIPTION
  Lee simulacros.csv y verifica, para los últimos -Trimestres trimestres (el actual incluido),
  que exista al menos un simulacro con resultado Cumple. Imprime los tiempos de cada uno para
  adjuntarlos como evidencia. Termina con CUMPLE o NO CUMPLE (código de salida 0 o 1).
#>
param(
    [string]$Destino = "C:\Respaldos\CADISADB",
    [int]$Trimestres = 1
)

$ErrorActionPreference = "Stop"
$archivo = Join-Path $Destino "simulacros.csv"
$simulacros = if (Test-Path $archivo) { @(Import-Csv $archivo) } else { @() }

$pendientes = New-Object System.Collections.Generic.List[string]
$hoy = Get-Date
for ($i = 0; $i -lt $Trimestres; $i++) {
    $fecha = $hoy.AddMonths(-3 * $i)
    $etiqueta = "{0}-T{1}" -f $fecha.Year, [math]::Ceiling($fecha.Month / 3)
    $delTrimestre = @($simulacros | Where-Object Trimestre -eq $etiqueta)
    Write-Host "== $etiqueta =="
    foreach ($s in $delTrimestre) {
        Write-Host ("  {0}  {1}  restauración {2} s, total {3} s, respaldo de {4} h  {5}" -f `
            $s.FechaUtc, $s.Resultado, $s.RestauracionSeg, $s.TotalSeg, $s.EdadRespaldoHoras, $s.Detalle)
    }
    if (-not ($delTrimestre | Where-Object Resultado -eq "Cumple")) { $pendientes.Add("Sin simulacro que cumpla en $etiqueta") }
}

if ($pendientes.Count -eq 0) { Write-Host "CUMPLE"; exit 0 }
$pendientes | ForEach-Object { Write-Host "- $_" }
Write-Host "NO CUMPLE"
exit 1
