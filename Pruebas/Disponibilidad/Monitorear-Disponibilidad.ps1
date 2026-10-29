<#
.SYNOPSIS
    RQNF-009: registra cada minuto si SGO-CADISA está disponible.

.DESCRIPTION
    Consulta /health/ready, que responde 200 solo si la API está arriba Y la base de datos responde.
    Cada revisión agrega una línea al archivo CSV:
        FechaUtc, Resultado (Arriba/Abajo), CodigoHttp, Ms, Detalle
    El CSV es la fuente de Reporte-Disponibilidad.ps1, que calcula el porcentaje mensual.

    Dos formas de uso:
      - En una consola: queda revisando hasta Ctrl+C (o hasta -DuracionMinutos).
      - Con el Programador de tareas de Windows: -UnaVez, en una tarea que se repite cada minuto
        (ver Documentacion\Requisitos\RQNF-009-Disponibilidad.md).

    Debe correr en una máquina distinta a la del servidor: si se apaga el servidor, también se
    apagaría un monitor instalado en él y no quedaría registro de la caída.
    Funciona en Windows PowerShell 5.1 y no necesita módulos externos.

.EXAMPLE
    .\Pruebas\Disponibilidad\Monitorear-Disponibilidad.ps1 -Url https://localhost:7043/health/ready -Archivo .\disponibilidad.csv
#>
param(
    [string]$Url = "https://localhost:7043/health/ready",
    [string]$Archivo = (Join-Path $PSScriptRoot "disponibilidad.csv"),
    [int]$IntervaloSegundos = 60,
    [int]$TiempoLimiteSegundos = 10,
    [double]$DuracionMinutos = 0,
    [switch]$UnaVez
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$handler = New-Object System.Net.Http.HttpClientHandler
# El certificado de desarrollo de ASP.NET no es de confianza en otras máquinas; en producción
# el certificado sí lo es y esta excepción no cambia el resultado.
$handler.ServerCertificateCustomValidationCallback = { $true }
$cliente = New-Object System.Net.Http.HttpClient($handler)
$cliente.Timeout = [TimeSpan]::FromSeconds($TiempoLimiteSegundos)

if (-not (Test-Path $Archivo)) {
    "FechaUtc,Resultado,CodigoHttp,Ms,Detalle" | Out-File -FilePath $Archivo -Encoding utf8
}

function Revisar {
    $fecha = [DateTime]::UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ")
    $reloj = [System.Diagnostics.Stopwatch]::StartNew()
    $codigo = 0
    $detalle = ""
    try {
        $respuesta = $cliente.GetAsync($Url).GetAwaiter().GetResult()
        $codigo = [int]$respuesta.StatusCode
        $detalle = $respuesta.Content.ReadAsStringAsync().GetAwaiter().GetResult()
    }
    catch {
        $detalle = $_.Exception.GetBaseException().Message
    }
    $reloj.Stop()
    $resultado = if ($codigo -eq 200) { "Arriba" } else { "Abajo" }
    $detalle = ($detalle -replace '[\r\n,"]', ' ').Trim()
    if ($detalle.Length -gt 120) { $detalle = $detalle.Substring(0, 120) }
    $linea = "{0},{1},{2},{3},{4}" -f $fecha, $resultado, $codigo, [Math]::Round($reloj.Elapsed.TotalMilliseconds), $detalle
    Add-Content -Path $Archivo -Value $linea -Encoding utf8
    Write-Host $linea
}

try {
    if ($UnaVez) {
        Revisar
        return
    }
    $fin = if ($DuracionMinutos -gt 0) { (Get-Date).AddMinutes($DuracionMinutos) } else { [DateTime]::MaxValue }
    while ((Get-Date) -lt $fin) {
        $siguiente = (Get-Date).AddSeconds($IntervaloSegundos)
        Revisar
        $espera = ($siguiente - (Get-Date)).TotalMilliseconds
        if ($espera -gt 0) { Start-Sleep -Milliseconds $espera }
    }
}
finally {
    $cliente.Dispose()
}
