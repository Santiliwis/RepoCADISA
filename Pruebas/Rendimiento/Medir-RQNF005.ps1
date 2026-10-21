<#
.SYNOPSIS
    RQNF-005: mide el percentil 95 de las consultas interactivas de SGO-CADISA.

.DESCRIPTION
    Inicia sesión una vez, repite cada consulta GET y calcula p50, p95 y máximo en milisegundos.
    Con -Concurrencia mayor que 1, varias sesiones paralelas ejecutan las consultas al mismo tiempo.
    Úselo contra una API conectada a una base desechable con datos de
    Codigo BD\Pruebas\RQNF005_DatosRepresentativos.sql. Funciona en Windows PowerShell 5.1.

    La contraseña se lee de la variable de entorno CADISA_PERF_PASSWORD para que no quede
    en el historial de comandos.

.EXAMPLE
    $env:CADISA_PERF_PASSWORD = '<contraseña de prueba>'
    .\Pruebas\Rendimiento\Medir-RQNF005.ps1 -BaseUrl http://localhost:5091 -Email admin@rqnf005.test -Concurrencia 5
#>
param(
    [string]$BaseUrl = "http://localhost:5091",
    [Parameter(Mandatory = $true)][string]$Email,
    [int]$Repeticiones = 30,
    [int]$Concurrencia = 1,
    [double]$LimiteMs = 3000,
    # Valores existentes en una base cargada con RQNF005_OrdenesRepresentativas.sql.
    [int]$OrdenId = 3001,
    [int]$ClienteConOrdenes = 1589,
    [int]$TecnicoConOrdenes = 23
)

$ErrorActionPreference = "Stop"
$password = $env:CADISA_PERF_PASSWORD
if ([string]::IsNullOrEmpty($password)) {
    throw "Defina la variable de entorno CADISA_PERF_PASSWORD antes de ejecutar la medición."
}

$consultas = [ordered]@{
    "Sesión actual"                  = "/api/auth/me"
    "Estado del sistema"             = "/api/system/status"
    "Usuarios"                       = "/api/users"
    "Provincias"                     = "/api/catalogos/provincias"
    "Cantones"                       = "/api/catalogos/cantones?provinciaId=1"
    "Distritos"                      = "/api/catalogos/distritos?cantonId=1"
    "Tipos de pago"                  = "/api/catalogos/tipos-pago"
    "Categorías de servicio"         = "/api/servicios/categorias"
    "Buscar cliente: término amplio" = "/api/clientes/buscar?termino=a&pagina=1&tamanoPagina=10"
    "Buscar cliente: apellido"       = "/api/clientes/buscar?termino=Rodr%C3%ADguez&pagina=1&tamanoPagina=10"
    "Buscar cliente: empresa"        = "/api/clientes/buscar?termino=Constructora&pagina=1&tamanoPagina=10"
    "Buscar cliente: cédula exacta"  = "/api/clientes/buscar?termino=000004321&pagina=1&tamanoPagina=10"
    "Buscar cliente: última página"  = "/api/clientes/buscar?termino=a&pagina=200&tamanoPagina=50"
    "Expediente de cliente"          = "/api/clientes/4321"
}

# Órdenes (RM-04-03, RM-04-05) y agenda (RM-05-01, RM-05-02).
$hoy = (Get-Date).ToString("yyyy-MM-dd")
$enUnaSemana = (Get-Date).AddDays(7).ToString("yyyy-MM-dd")
$numeroOrden = "ORD-{0:000000}" -f $OrdenId
$consultas["Órdenes: primera página"]      = "/api/ordenes?pagina=1&tamanoPagina=10"
$consultas["Órdenes: última página"]       = "/api/ordenes?pagina=600&tamanoPagina=10"
$consultas["Órdenes: filtro por estado"]   = "/api/ordenes?pagina=1&tamanoPagina=10&estado=Pendiente"
$consultas["Órdenes: filtro por cliente"]  = "/api/ordenes?pagina=1&tamanoPagina=10&clienteId=$ClienteConOrdenes"
$consultas["Órdenes: filtro por técnico"]  = "/api/ordenes?pagina=1&tamanoPagina=10&tecnicoId=$TecnicoConOrdenes"
$consultas["Órdenes: filtro por fechas"]   = "/api/ordenes?pagina=1&tamanoPagina=10&fechaInicio=$hoy&fechaFin=$enUnaSemana"
$consultas["Órdenes: buscar por número"]   = "/api/ordenes/buscar?numeroOrden=$numeroOrden"
$consultas["Órdenes: detalle"]             = "/api/ordenes/$OrdenId/detalle"
$consultas["Órdenes: técnicos asignables"] = "/api/ordenes/tecnicos-disponibles"
$consultas["Agenda: opciones"]             = "/api/agenda/opciones"
$consultas["Agenda: disponibilidad"]       = "/api/agenda/disponibilidad?fecha=$enUnaSemana&horaInicio=09:00"

# Inicio de sesión: token CSRF + credenciales.
$sesion = New-Object Microsoft.PowerShell.Commands.WebRequestSession
$csrf = Invoke-RestMethod -Uri "$BaseUrl/api/auth/csrf" -WebSession $sesion
$cuerpo = @{ email = $Email; password = $password } | ConvertTo-Json
Invoke-RestMethod -Uri "$BaseUrl/api/auth/login" -Method Post -WebSession $sesion `
    -ContentType "application/json" -Headers @{ "X-CSRF-TOKEN" = $csrf.token } -Body $cuerpo | Out-Null
$cookies = $sesion.Cookies.GetCookieHeader([Uri]$BaseUrl)

# Cada hilo repite todas las consultas; se registra el tiempo de cada solicitud.
$trabajo = {
    param($BaseUrl, $Cookies, $Consultas, $Repeticiones)
    Add-Type -AssemblyName System.Net.Http
    $handler = New-Object System.Net.Http.HttpClientHandler
    $handler.UseCookies = $false
    $cliente = New-Object System.Net.Http.HttpClient($handler)
    $cliente.Timeout = [TimeSpan]::FromSeconds(30)
    $resultados = New-Object System.Collections.Generic.List[object]
    for ($i = 0; $i -lt $Repeticiones; $i++) {
        foreach ($nombre in $Consultas.Keys) {
            $solicitud = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Get, "$BaseUrl$($Consultas[$nombre])")
            $solicitud.Headers.Add("Cookie", $Cookies)
            $reloj = [System.Diagnostics.Stopwatch]::StartNew()
            $respuesta = $cliente.SendAsync($solicitud).GetAwaiter().GetResult()
            $null = $respuesta.Content.ReadAsStringAsync().GetAwaiter().GetResult()
            $reloj.Stop()
            $resultados.Add([pscustomobject]@{ Consulta = $nombre; Ms = $reloj.Elapsed.TotalMilliseconds; Estado = [int]$respuesta.StatusCode })
        }
    }
    $cliente.Dispose()
    , $resultados
}

# Calentamiento: la primera llamada compila consultas EF y abre conexiones; no se cuenta.
& $trabajo $BaseUrl $cookies $consultas 1 | Out-Null

$pool = [RunspaceFactory]::CreateRunspacePool(1, $Concurrencia)
$pool.Open()
$hilos = for ($h = 0; $h -lt $Concurrencia; $h++) {
    $ps = [PowerShell]::Create().AddScript($trabajo).AddArgument($BaseUrl).AddArgument($cookies).AddArgument($consultas).AddArgument($Repeticiones)
    $ps.RunspacePool = $pool
    [pscustomobject]@{ PS = $ps; Handle = $ps.BeginInvoke() }
}
$todos = foreach ($hilo in $hilos) { $hilo.PS.EndInvoke($hilo.Handle); $hilo.PS.Dispose() }
$pool.Close()
$todos = @($todos | ForEach-Object { $_ })

function Get-Percentil([double[]]$valores, [double]$p) {
    $ordenados = $valores | Sort-Object
    $indice = [Math]::Ceiling($p * $ordenados.Count) - 1
    return $ordenados[[Math]::Max(0, $indice)]
}

$filas = foreach ($nombre in $consultas.Keys) {
    $muestras = @($todos | Where-Object Consulta -eq $nombre)
    $ms = [double[]]($muestras | ForEach-Object Ms)
    $errores = @($muestras | Where-Object { $_.Estado -ge 400 }).Count
    $p95 = Get-Percentil $ms 0.95
    [pscustomobject]@{
        Consulta  = $nombre
        Muestras  = $ms.Count
        Errores   = $errores
        "p50 ms"  = [Math]::Round((Get-Percentil $ms 0.50), 1)
        "p95 ms"  = [Math]::Round($p95, 1)
        "Máx ms"  = [Math]::Round(($ms | Measure-Object -Maximum).Maximum, 1)
        Resultado = if ($errores -eq 0 -and $p95 -le $LimiteMs) { "CUMPLE" } else { "NO CUMPLE" }
    }
}

$global95 = Get-Percentil ([double[]]($todos | ForEach-Object Ms)) 0.95
Write-Host ("RQNF-005 | {0} | concurrencia {1} | {2} repeticiones | {3} solicitudes" -f $BaseUrl, $Concurrencia, $Repeticiones, $todos.Count)
$filas | Format-Table -AutoSize | Out-String -Width 160 | Write-Host
Write-Host ("p95 global: {0:N1} ms (límite {1} ms) -> {2}" -f $global95, $LimiteMs, $(if (($filas | Where-Object Resultado -ne "CUMPLE").Count -eq 0) { "CUMPLE" } else { "NO CUMPLE" }))
