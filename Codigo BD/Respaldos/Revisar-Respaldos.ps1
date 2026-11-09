<#
.SYNOPSIS
  Revisión mensual de los respaldos de CADISADB.

.DESCRIPTION
  Lee respaldos.csv y los archivos de -Destino y comprueba, para el mes indicado:
    - hubo un respaldo correcto cada día del mes;
    - el último respaldo existe en disco y pasa RESTORE VERIFYONLY;
    - la retención se cumple: nada en Diarios supera -DiasDiarios, nada en Mensuales supera
      -MesesMensuales y existe la copia mensual.
  Termina con CUMPLE o NO CUMPLE (código de salida 0 o 1) para adjuntarlo como evidencia.
#>
param(
    [string]$Mes = (Get-Date).AddMonths(-1).ToString("yyyy-MM"),
    [string]$Servidor = "localhost",
    [string]$Destino = "C:\Respaldos\CADISADB",
    [int]$DiasDiarios = 30,
    [int]$MesesMensuales = 12,
    [switch]$OmitirVerificacion
)

$ErrorActionPreference = "Stop"
$bitacora = Join-Path $Destino "respaldos.csv"
if (-not (Test-Path $bitacora)) { Write-Host "No existe $bitacora. NO CUMPLE"; exit 1 }

$inicio = [datetime]::ParseExact("$Mes-01", "yyyy-MM-dd", $null)
$fin = $inicio.AddMonths(1)
$problemas = New-Object System.Collections.Generic.List[string]

$registros = @(Import-Csv $bitacora | ForEach-Object {
    $_ | Add-Member -NotePropertyName Fecha -NotePropertyValue ([datetime]::Parse($_.FechaUtc).ToLocalTime()) -PassThru
})
$delMes = $registros | Where-Object { $_.Fecha -ge $inicio -and $_.Fecha -lt $fin }
$correctos = @($delMes | Where-Object Resultado -eq "Correcto")
$fallos = @($delMes | Where-Object Resultado -eq "Fallo")

Write-Host "== Revisión de respaldos $Mes =="
Write-Host "Respaldos correctos: $($correctos.Count)   Fallos: $($fallos.Count)"
foreach ($f in $fallos) { Write-Host "  Fallo $($f.Fecha): $($f.Detalle)" }

$diasConRespaldo = $correctos | ForEach-Object { $_.Fecha.Day } | Sort-Object -Unique
$diasEnMes = [datetime]::DaysInMonth($inicio.Year, $inicio.Month)
$sinRespaldo = 1..$diasEnMes | Where-Object { $_ -notin $diasConRespaldo -and $inicio.AddDays($_ - 1) -lt (Get-Date) }
if ($sinRespaldo) { $problemas.Add("Días sin respaldo correcto: $($sinRespaldo -join ', ')") }

$diarios = @(Get-ChildItem (Join-Path $Destino "Diarios") -Filter "*.bak" -ErrorAction SilentlyContinue)
$mensuales = @(Get-ChildItem (Join-Path $Destino "Mensuales") -Filter "*.bak" -ErrorAction SilentlyContinue)
$vencidosD = @($diarios | Where-Object LastWriteTime -lt (Get-Date).AddDays(-($DiasDiarios + 1)))
$vencidosM = @($mensuales | Where-Object LastWriteTime -lt (Get-Date).AddMonths(-$MesesMensuales).AddDays(-1))
if ($vencidosD) { $problemas.Add("Respaldos diarios fuera de la retención de $DiasDiarios días: $($vencidosD.Count)") }
if ($vencidosM) { $problemas.Add("Respaldos mensuales fuera de la retención de $MesesMensuales meses: $($vencidosM.Count)") }
if ($correctos.Count -gt 0 -and -not ($mensuales | Where-Object Name -like "*_$($inicio.ToString('yyyyMM'))*")) {
    $problemas.Add("No hay copia mensual de $Mes en Mensuales")
}
Write-Host "Retención: diarios $DiasDiarios días ($($diarios.Count) archivos), mensuales $MesesMensuales meses ($($mensuales.Count) archivos)"

$ultimo = $registros | Where-Object Resultado -eq "Correcto" | Sort-Object Fecha | Select-Object -Last 1
if (-not $ultimo) { $problemas.Add("No hay ningún respaldo correcto registrado") }
elseif (-not (Test-Path $ultimo.Archivo)) { $problemas.Add("El último respaldo registrado no existe: $($ultimo.Archivo)") }
elseif (-not $OmitirVerificacion) {
    $conexion = New-Object System.Data.SqlClient.SqlConnection(
        "Server=$Servidor;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True")
    try {
        $conexion.Open()
        $comando = $conexion.CreateCommand()
        $comando.CommandTimeout = 0
        $comando.CommandText = "RESTORE VERIFYONLY FROM DISK = N'$($ultimo.Archivo.Replace("'", "''"))' WITH CHECKSUM"
        [void]$comando.ExecuteNonQuery()
        Write-Host "Último respaldo verificado: $($ultimo.Archivo) ($($ultimo.TamanoMB) MB, $($ultimo.Fecha))"
    }
    catch { $problemas.Add("El último respaldo no pasa RESTORE VERIFYONLY: $($_.Exception.Message)") }
    finally { $conexion.Dispose() }
}

if ($problemas.Count -eq 0) { Write-Host "CUMPLE"; exit 0 }
$problemas | ForEach-Object { Write-Host "- $_" }
Write-Host "NO CUMPLE"
exit 1
