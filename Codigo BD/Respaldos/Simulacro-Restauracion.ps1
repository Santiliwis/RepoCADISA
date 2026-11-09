<#
.SYNOPSIS
  Simulacro de restauración de CADISADB en una base desechable, con tiempos y evaluación de RPO y RTO.

.DESCRIPTION
  1. Toma el último respaldo correcto de respaldos.csv.
  2. RPO: mide la antigüedad de ese respaldo y la mayor brecha entre respaldos correctos de los
     últimos 30 días. Ambas deben ser <= -RpoHoras (la brecha admite -ToleranciaMinutos por la
     duración del propio respaldo).
  3. RTO: cronometra la restauración en -BaseRestaurada, DBCC CHECKDB y la comparación de tablas y
     filas con la base original. El total debe ser <= -RtoHoras.
  4. Elimina la base restaurada (salvo -Conservar) y agrega una fila a simulacros.csv.

  Solo restaura en una base cuyo nombre termina en _SIMULACRO; nunca sobrescribe la base real.
  Las filas de la base original pueden diferir de las del respaldo si hubo cambios después de él:
  se informan, pero solo fallan el simulacro un CHECKDB con errores o diferencias de tablas.
#>
param(
    [string]$Servidor = "localhost",
    [string]$BaseDatos = "CADISADB",
    [string]$BaseRestaurada = "CADISADB_SIMULACRO",
    [string]$Destino = "C:\Respaldos\CADISADB",
    [double]$RpoHoras = 24,
    [double]$RtoHoras = 4,
    [int]$ToleranciaMinutos = 30,
    [switch]$Conservar
)

$ErrorActionPreference = "Stop"
if ($BaseRestaurada -notmatch "_SIMULACRO$" -or $BaseRestaurada -eq $BaseDatos) {
    Write-Host "La base restaurada debe terminar en _SIMULACRO y ser distinta de $BaseDatos."
    exit 1
}

$bitacoraRespaldos = Join-Path $Destino "respaldos.csv"
$bitacoraSimulacros = Join-Path $Destino "simulacros.csv"
$nombre = $BaseRestaurada.Replace("]", "]]")

function Open-Conexion([string]$base) {
    $c = New-Object System.Data.SqlClient.SqlConnection(
        "Server=$Servidor;Database=$base;Integrated Security=True;Encrypt=True;TrustServerCertificate=True")
    $c.Open()
    $c
}

function Invoke-Sql([string]$consulta, [string]$base = "master") {
    $c = Open-Conexion $base
    try {
        $cmd = $c.CreateCommand(); $cmd.CommandText = $consulta; $cmd.CommandTimeout = 0
        [void]$cmd.ExecuteNonQuery()
    }
    finally { $c.Dispose() }
}

function Get-Filas([string]$consulta, [string]$base = "master") {
    $c = Open-Conexion $base
    try {
        $cmd = $c.CreateCommand(); $cmd.CommandText = $consulta; $cmd.CommandTimeout = 0
        $tabla = New-Object System.Data.DataTable
        [void](New-Object System.Data.SqlClient.SqlDataAdapter($cmd)).Fill($tabla)
        , $tabla.Rows
    }
    finally { $c.Dispose() }
}

function Get-Resumen([string]$base) {
    $f = (Get-Filas "SELECT COUNT(DISTINCT t.object_id), ISNULL(SUM(p.rows), 0) FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)" $base)[0]
    [pscustomobject]@{ Tablas = [int]$f[0]; Filas = [long]$f[1] }
}

function Write-Simulacro($datos) {
    [pscustomobject]$datos | Export-Csv -Path $bitacoraSimulacros -Append -NoTypeInformation -Encoding UTF8
}

$ahora = Get-Date
$trimestre = "{0}-T{1}" -f $ahora.Year, [math]::Ceiling($ahora.Month / 3)
$resultado = [ordered]@{
    FechaUtc = $ahora.ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss"); Trimestre = $trimestre; Archivo = ""
    EdadRespaldoHoras = ""; MaxBrechaHoras = ""; RestauracionSeg = ""; VerificacionSeg = ""; TotalSeg = ""
    Tablas = ""; Filas = ""; Resultado = "Fallo"; Detalle = ""
}
$problemas = New-Object System.Collections.Generic.List[string]
$total = [System.Diagnostics.Stopwatch]::StartNew()

try {
    if (-not (Test-Path $bitacoraRespaldos)) { throw "No existe $bitacoraRespaldos; ejecute primero Respaldar-BaseDatos.ps1." }
    $correctos = @(Import-Csv $bitacoraRespaldos | Where-Object Resultado -eq "Correcto" | ForEach-Object {
        $_ | Add-Member -NotePropertyName Fecha -NotePropertyValue ([datetime]::Parse($_.FechaUtc).ToLocalTime()) -PassThru
    } | Sort-Object Fecha)
    if ($correctos.Count -eq 0) { throw "No hay ningún respaldo correcto registrado." }

    $ultimo = $correctos[-1]
    if (-not (Test-Path $ultimo.Archivo)) { throw "El último respaldo no existe en disco: $($ultimo.Archivo)" }
    $resultado.Archivo = $ultimo.Archivo

    # RPO
    $edad = [math]::Round(($ahora - $ultimo.Fecha).TotalHours, 2)
    $recientes = @($correctos | Where-Object Fecha -ge $ahora.AddDays(-30))
    $brecha = 0.0
    for ($i = 1; $i -lt $recientes.Count; $i++) {
        $brecha = [math]::Max($brecha, ($recientes[$i].Fecha - $recientes[$i - 1].Fecha).TotalHours)
    }
    $brecha = [math]::Round($brecha, 2)
    $resultado.EdadRespaldoHoras = $edad; $resultado.MaxBrechaHoras = $brecha
    if ($edad -gt $RpoHoras) { $problemas.Add("RPO: el último respaldo tiene $edad h (máximo $RpoHoras h)") }
    if ($brecha -gt $RpoHoras + $ToleranciaMinutos / 60) { $problemas.Add("RPO: brecha de $brecha h entre respaldos (máximo $RpoHoras h)") }

    # Restauración (RTO)
    $archivoSql = $ultimo.Archivo.Replace("'", "''")
    $rutas = (Get-Filas "SELECT CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS nvarchar(260)), CAST(SERVERPROPERTY('InstanceDefaultLogPath') AS nvarchar(260))")[0]
    $archivos = Get-Filas "RESTORE FILELISTONLY FROM DISK = N'$archivoSql'"
    $mover = foreach ($a in $archivos) {
        $destino = if ($a["Type"] -eq "L") { $rutas[1] } else { $rutas[0] }
        $extension = [System.IO.Path]::GetExtension([string]$a["PhysicalName"])
        $fisico = Join-Path $destino ("{0}_{1}{2}" -f $BaseRestaurada, $a["LogicalName"], $extension)
        "MOVE N'$(([string]$a['LogicalName']).Replace("'", "''"))' TO N'$($fisico.Replace("'", "''"))'"
    }

    $existe = Get-Filas "SELECT 1 FROM sys.databases WHERE name = N'$($BaseRestaurada.Replace("'", "''"))'"
    if ($existe.Count -gt 0) { Invoke-Sql "ALTER DATABASE [$nombre] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$nombre];" }

    $relojRestauracion = [System.Diagnostics.Stopwatch]::StartNew()
    Invoke-Sql "RESTORE DATABASE [$nombre] FROM DISK = N'$archivoSql' WITH $($mover -join ', '), CHECKSUM, REPLACE, RECOVERY"
    $relojRestauracion.Stop()

    $relojVerificacion = [System.Diagnostics.Stopwatch]::StartNew()
    Invoke-Sql "DBCC CHECKDB ([$nombre]) WITH NO_INFOMSGS, ALL_ERRORMSGS"
    $restaurada = Get-Resumen $BaseRestaurada
    $original = Get-Resumen $BaseDatos
    $relojVerificacion.Stop()
    $total.Stop()

    $resultado.RestauracionSeg = [math]::Round($relojRestauracion.Elapsed.TotalSeconds, 1)
    $resultado.VerificacionSeg = [math]::Round($relojVerificacion.Elapsed.TotalSeconds, 1)
    $resultado.TotalSeg = [math]::Round($total.Elapsed.TotalSeconds, 1)
    $resultado.Tablas = $restaurada.Tablas; $resultado.Filas = $restaurada.Filas

    if ($restaurada.Tablas -ne $original.Tablas) { $problemas.Add("Tablas restauradas: $($restaurada.Tablas); en la base original: $($original.Tablas)") }
    if ($restaurada.Tablas -eq 0) { $problemas.Add("La base restaurada no tiene tablas") }
    if ($total.Elapsed.TotalHours -gt $RtoHoras) { $problemas.Add("RTO: $([math]::Round($total.Elapsed.TotalHours, 2)) h (máximo $RtoHoras h)") }
    $resultado.Detalle = "Filas en la base original: $($original.Filas)"
}
catch {
    $mensaje = $_.Exception.Message -replace "\s+", " "
    $problemas.Add($mensaje)
}
finally {
    if (-not $Conservar) {
        try { Invoke-Sql "IF DB_ID(N'$($BaseRestaurada.Replace("'", "''"))') IS NOT NULL BEGIN ALTER DATABASE [$nombre] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$nombre]; END" }
        catch {
            $mensaje = $_.Exception.Message -replace "\s+", " "
            $problemas.Add("No se pudo eliminar ${BaseRestaurada}: $mensaje")
        }
    }
}

New-Item -ItemType Directory -Force -Path $Destino | Out-Null
$resultado.Resultado = if ($problemas.Count -eq 0) { "Cumple" } else { "NoCumple" }
if ($problemas.Count -gt 0) { $resultado.Detalle = (($problemas -join " | "), $resultado.Detalle | Where-Object { $_ }) -join " | " }
Write-Simulacro $resultado

Write-Host "== Simulacro de restauración $trimestre =="
Write-Host "Respaldo: $($resultado.Archivo)"
Write-Host "RPO  edad del respaldo: $($resultado.EdadRespaldoHoras) h | mayor brecha 30 días: $($resultado.MaxBrechaHoras) h | máximo $RpoHoras h"
Write-Host "RTO  restauración: $($resultado.RestauracionSeg) s | verificación: $($resultado.VerificacionSeg) s | total: $($resultado.TotalSeg) s | máximo $RtoHoras h"
Write-Host "Tablas: $($resultado.Tablas)   Filas: $($resultado.Filas)"
if ($problemas.Count -gt 0) { $problemas | ForEach-Object { Write-Host "- $_" }; Write-Host "NO CUMPLE"; exit 1 }
Write-Host "CUMPLE"
