<#
.SYNOPSIS
    RQNF-009: calcula la disponibilidad mensual a partir del registro del monitor.

.DESCRIPTION
    Lee el CSV de Monitorear-Disponibilidad.ps1 y, opcionalmente, un CSV de mantenimientos
    comunicados (Inicio,Fin,Motivo, con fechas en hora de Costa Rica), que se excluyen del cálculo
    como pide el requisito.

    Disponibilidad = minutos arriba / (minutos revisados - minutos en mantenimiento) x 100.
    Meta: 99,5 % (unas 3 h 39 min de caída como máximo en un mes de 31 días).

    También informa la cobertura (minutos revisados frente a minutos del mes). Si el monitor
    estuvo apagado, el porcentaje no representa el mes completo y el reporte lo advierte.
    Funciona en Windows PowerShell 5.1.

.EXAMPLE
    .\Pruebas\Disponibilidad\Reporte-Disponibilidad.ps1 -Archivo .\disponibilidad.csv -Mes 2026-11 -Mantenimientos .\mantenimientos.csv
#>
param(
    [string]$Archivo = (Join-Path $PSScriptRoot "disponibilidad.csv"),
    # Formato AAAA-MM. Sin valor se usa el mes actual.
    [string]$Mes = (Get-Date).ToString("yyyy-MM"),
    [string]$Mantenimientos,
    [int]$IntervaloSegundos = 60,
    [double]$Meta = 99.5
)

$ErrorActionPreference = "Stop"
$horaCostaRica = [TimeSpan]::FromHours(-6)
$inicioMes = [DateTimeOffset]::new([DateTime]::ParseExact("$Mes-01", "yyyy-MM-dd", $null), $horaCostaRica)
$finMes = $inicioMes.AddMonths(1)

$revisiones = @(Import-Csv $Archivo | ForEach-Object {
    [pscustomobject]@{
        Fecha     = [DateTimeOffset]::Parse($_.FechaUtc, [Globalization.CultureInfo]::InvariantCulture)
        Arriba    = $_.Resultado -eq "Arriba"
        Detalle   = $_.Detalle
    }
} | Where-Object { $_.Fecha -ge $inicioMes -and $_.Fecha -lt $finMes } | Sort-Object Fecha)

$ventanas = @()
if ($Mantenimientos) {
    $ventanas = @(Import-Csv $Mantenimientos | ForEach-Object {
        [pscustomobject]@{
            Inicio = [DateTimeOffset]::new([DateTime]::Parse($_.Inicio, [Globalization.CultureInfo]::InvariantCulture), $horaCostaRica)
            Fin    = [DateTimeOffset]::new([DateTime]::Parse($_.Fin, [Globalization.CultureInfo]::InvariantCulture), $horaCostaRica)
            Motivo = $_.Motivo
        }
    })
}

function En-Mantenimiento([DateTimeOffset]$fecha) {
    foreach ($v in $ventanas) { if ($fecha -ge $v.Inicio -and $fecha -lt $v.Fin) { return $true } }
    return $false
}

$validas = @($revisiones | Where-Object { -not (En-Mantenimiento $_.Fecha) })
$excluidas = $revisiones.Count - $validas.Count
$arriba = @($validas | Where-Object Arriba).Count
$minutosPorRevision = $IntervaloSegundos / 60.0
$minutosMes = ($finMes - $inicioMes).TotalMinutes
$cobertura = if ($minutosMes -gt 0) { 100.0 * $revisiones.Count * $minutosPorRevision / $minutosMes } else { 0 }

# Caídas: revisiones "Abajo" seguidas (fuera de mantenimiento) se agrupan en un solo incidente.
$caidas = New-Object System.Collections.Generic.List[object]
$actual = $null
foreach ($r in $validas) {
    if (-not $r.Arriba) {
        if ($null -eq $actual) { $actual = [pscustomobject]@{ Inicio = $r.Fecha; Fin = $r.Fecha; Revisiones = 0; Detalle = $r.Detalle } }
        $actual.Fin = $r.Fecha
        $actual.Revisiones++
    }
    elseif ($null -ne $actual) { $caidas.Add($actual); $actual = $null }
}
if ($null -ne $actual) { $caidas.Add($actual) }

Write-Host "RQNF-009 | Disponibilidad de $Mes (hora de Costa Rica)"
Write-Host ("Revisiones: {0} | fuera de mantenimiento: {1} | en mantenimiento: {2}" -f $revisiones.Count, $validas.Count, $excluidas)
Write-Host ("Cobertura del monitor: {0:N1} % del mes" -f $cobertura)
if ($validas.Count -eq 0) {
    Write-Host "Sin revisiones válidas en el mes: no se puede calcular la disponibilidad."
    exit 1
}
$porcentaje = 100.0 * $arriba / $validas.Count
$minutosCaida = ($validas.Count - $arriba) * $minutosPorRevision
Write-Host ("Disponibilidad: {0:N3} % (meta {1} %) | caída acumulada: {2:N0} min" -f $porcentaje, $Meta, $minutosCaida)

if ($caidas.Count -gt 0) {
    Write-Host ""
    Write-Host "Incidentes:"
    $caidas | ForEach-Object {
        [pscustomobject]@{
            Inicio   = $_.Inicio.ToOffset($horaCostaRica).ToString("yyyy-MM-dd HH:mm")
            Fin      = $_.Fin.ToOffset($horaCostaRica).ToString("yyyy-MM-dd HH:mm")
            Minutos  = [Math]::Round($_.Revisiones * $minutosPorRevision)
            Detalle  = $_.Detalle
        }
    } | Format-Table -AutoSize | Out-String -Width 160 | Write-Host
}
if ($cobertura -lt 95) {
    Write-Host "Advertencia: el monitor no cubrió todo el mes; el porcentaje describe solo el tiempo revisado."
}

$cumple = $porcentaje -ge $Meta
Write-Host $(if ($cumple) { "CUMPLE" } else { "NO CUMPLE" })
if (-not $cumple) { exit 1 }
