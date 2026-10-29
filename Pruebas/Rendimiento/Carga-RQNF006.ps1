<#
.SYNOPSIS
    RQNF-006: prueba de carga con 30 usuarios concurrentes, cada uno con su propia sesión.

.DESCRIPTION
    A diferencia de Medir-RQNF005.ps1 (una sola sesión repartida en varios hilos), aquí cada
    usuario inicia sesión con su propia cuenta, obtiene su token CSRF y trabaja en paralelo con
    los demás. El recorrido depende del rol:
      - Administrador y Operaciones: consultan órdenes, clientes, servicios y agenda, y crean
        una orden por vuelta (escritura real con CSRF). El Administrador además exporta un PDF.
      - Técnico: consulta su sesión, su listado de órdenes y los estados.
    Criterio: 0 errores y p95 <= 3 s por consulta (el límite de RQNF-005).

    El inicio de sesión tiene un límite de 5 intentos por minuto por dirección IP. Como todas las
    sesiones salen de esta computadora, el script inicia sesión de a poco (unos 6 minutos para 30
    usuarios) y la carga empieza cuando todos están dentro. Ese tiempo no se mide.

    Úselo SOLO contra una API conectada a una base desechable: crea órdenes de verdad.
    La contraseña de las cuentas de prueba se lee de CADISA_PERF_PASSWORD. Funciona en Windows
    PowerShell 5.1 y no necesita módulos externos.

.EXAMPLE
    $env:CADISA_PERF_PASSWORD = '<contraseña de prueba>'
    .\Pruebas\Rendimiento\Carga-RQNF006.ps1 -BaseUrl http://localhost:5091 -Usuarios 30 -Iteraciones 10
#>
param(
    [string]$BaseUrl = "http://localhost:5091",
    # carga01@rqnf006.test ... carga30@rqnf006.test. 1-5 Administrador, 6-25 Operaciones, 26-30 Técnico.
    [string]$PatronCorreo = "carga{0:00}@rqnf006.test",
    [int]$Usuarios = 30,
    [int]$Iteraciones = 10,
    [double]$LimiteMs = 3000,
    [switch]$SinEscrituras,
    # Valores existentes en una base cargada con los scripts de Codigo BD\Pruebas\RQNF005_*.sql.
    [int]$ClienteId = 1,
    [int]$DireccionId = 1,
    [int]$ServicioId = 1,
    [int]$OrdenId = 3001,
    [string]$SalidaCsv
)

$ErrorActionPreference = "Stop"
$password = $env:CADISA_PERF_PASSWORD
if ([string]::IsNullOrEmpty($password)) {
    throw "Defina la variable de entorno CADISA_PERF_PASSWORD antes de ejecutar la prueba."
}

function Rol-DeUsuario([int]$n) {
    if ($n -le 5) { return "Administrador" }
    if ($n -le 25) { return "Operaciones" }
    return "Tecnico"
}

# ---------- Fase 1: cada usuario inicia sesión con su cuenta (no se mide) ----------
$sesiones = New-Object System.Collections.Generic.List[object]
for ($n = 1; $n -le $Usuarios; $n++) {
    $correo = $PatronCorreo -f $n
    $sesion = New-Object Microsoft.PowerShell.Commands.WebRequestSession
    while ($true) {
        try {
            $csrf = Invoke-RestMethod -Uri "$BaseUrl/api/auth/csrf" -WebSession $sesion
            $cuerpo = @{ email = $correo; password = $password } | ConvertTo-Json
            Invoke-RestMethod -Uri "$BaseUrl/api/auth/login" -Method Post -WebSession $sesion `
                -ContentType "application/json" -Headers @{ "X-CSRF-TOKEN" = $csrf.token } -Body $cuerpo | Out-Null
            break
        }
        catch {
            $codigo = 0
            if ($_.Exception.Response) { $codigo = [int]$_.Exception.Response.StatusCode }
            if ($codigo -ne 429) { throw "No se pudo iniciar sesión con $correo (HTTP $codigo): $($_.Exception.Message)" }
            Write-Host "  límite de inicio de sesión alcanzado; esperando 15 s..."
            Start-Sleep -Seconds 15
        }
    }
    # El token CSRF queda ligado al usuario: se pide de nuevo ya con la sesión iniciada.
    $token = (Invoke-RestMethod -Uri "$BaseUrl/api/auth/csrf" -WebSession $sesion).token
    $sesiones.Add([pscustomobject]@{
        Numero  = $n
        Correo  = $correo
        Rol     = Rol-DeUsuario $n
        Cookies = $sesion.Cookies.GetCookieHeader([Uri]$BaseUrl)
        Token   = $token
    })
    Write-Host ("Sesión {0,2}/{1} lista: {2} ({3})" -f $n, $Usuarios, $correo, (Rol-DeUsuario $n))
}

# ---------- Fase 2: todos los usuarios trabajan al mismo tiempo ----------
$hoy = Get-Date
$lunes = $hoy.Date.AddDays(-((([int]$hoy.DayOfWeek) + 6) % 7))
$parametros = @{
    BaseUrl       = $BaseUrl
    Iteraciones   = $Iteraciones
    Escrituras    = -not $SinEscrituras
    ClienteId     = $ClienteId
    DireccionId   = $DireccionId
    ServicioId    = $ServicioId
    OrdenId       = $OrdenId
    FechaConsulta = $hoy.AddDays(7).ToString("yyyy-MM-dd")
    FechaOrden    = $hoy.AddDays(30).ToString("yyyy-MM-dd")
    Desde         = $lunes.ToString("yyyy-MM-dd")
    Hasta         = $lunes.AddDays(6).ToString("yyyy-MM-dd")
    # Todos empiezan a la vez, cuando el último hilo ya está creado.
    Inicio        = (Get-Date).AddSeconds(5)
}

$trabajo = {
    param($Usuario, $P)
    Add-Type -AssemblyName System.Net.Http
    $handler = New-Object System.Net.Http.HttpClientHandler
    $handler.UseCookies = $false
    $cliente = New-Object System.Net.Http.HttpClient($handler)
    $cliente.Timeout = [TimeSpan]::FromSeconds(60)
    $resultados = New-Object System.Collections.Generic.List[object]

    function Medir([string]$nombre, [string]$metodo, [string]$ruta, [string]$json) {
        $solicitud = New-Object System.Net.Http.HttpRequestMessage((New-Object System.Net.Http.HttpMethod($metodo)), "$($P.BaseUrl)$ruta")
        $solicitud.Headers.Add("Cookie", $Usuario.Cookies)
        if ($json) {
            $solicitud.Headers.Add("X-CSRF-TOKEN", $Usuario.Token)
            $solicitud.Content = New-Object System.Net.Http.StringContent($json, [Text.Encoding]::UTF8, "application/json")
        }
        $reloj = [System.Diagnostics.Stopwatch]::StartNew()
        $estado = 0
        try {
            $respuesta = $cliente.SendAsync($solicitud).GetAwaiter().GetResult()
            $null = $respuesta.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
            $estado = [int]$respuesta.StatusCode
        }
        catch { $estado = 0 }
        $reloj.Stop()
        $resultados.Add([pscustomobject]@{
            Usuario = $Usuario.Correo; Rol = $Usuario.Rol; Consulta = $nombre
            Ms = $reloj.Elapsed.TotalMilliseconds; Estado = $estado
        })
    }

    while ((Get-Date) -lt $P.Inicio) { Start-Sleep -Milliseconds 50 }

    for ($i = 0; $i -lt $P.Iteraciones; $i++) {
        Medir "Sesión actual" GET "/api/auth/me"
        Medir "Órdenes: listado" GET "/api/ordenes?pagina=1&tamanoPagina=10"
        if ($Usuario.Rol -eq "Tecnico") {
            Medir "Órdenes: estados" GET "/api/ordenes/estados"
            continue
        }
        Medir "Órdenes: filtro por estado" GET "/api/ordenes?pagina=1&tamanoPagina=10&estado=Pendiente"
        Medir "Órdenes: detalle" GET "/api/ordenes/$($P.OrdenId)/detalle"
        Medir "Clientes: buscar apellido" GET "/api/clientes/buscar?termino=Rodr%C3%ADguez&pagina=1&tamanoPagina=10"
        Medir "Clientes: expediente" GET "/api/clientes/$(1000 + ($Usuario.Numero * 100) + $i)"
        Medir "Servicios: listado" GET "/api/servicios"
        Medir "Agenda: disponibilidad" GET "/api/agenda/disponibilidad?fecha=$($P.FechaConsulta)&horaInicio=09:00"
        Medir "Agenda: calendario" GET "/api/agenda/calendario?desde=$($P.Desde)&hasta=$($P.Hasta)"
        if ($Usuario.Rol -eq "Administrador") {
            Medir "Órdenes: exportar PDF" GET "/api/ordenes/$($P.OrdenId)/exportar"
        }
        if ($P.Escrituras) {
            $orden = @{
                clienteID     = $P.ClienteId
                direccionID   = $P.DireccionId
                fechaServicio = "$($P.FechaOrden)T00:00:00"
                horaInicio    = "{0:00}:00:00" -f (8 + ($i % 8))
                prioridad     = "Normal"
                observaciones = "Prueba de carga RQNF-006 ($($Usuario.Correo), vuelta $i)"
                servicios     = @(@{ servicioID = $P.ServicioId; cantidad = 1 })
            } | ConvertTo-Json -Depth 4
            Medir "Órdenes: crear" POST "/api/ordenes" $orden
        }
    }
    $cliente.Dispose()
    , $resultados
}

# Calentamiento, igual que en Medir-RQNF005.ps1: la primera llamada de cada consulta compila
# la consulta de EF y el plan de SQL. Un usuario hace una vuelta completa y no se cuenta.
$calentamiento = $parametros.Clone()
$calentamiento.Iteraciones = 1
$calentamiento.Escrituras = $false
$calentamiento.Inicio = Get-Date
& $trabajo $sesiones[0] $calentamiento | Out-Null
$parametros.Inicio = (Get-Date).AddSeconds(5)

Write-Host ""
Write-Host "Carga: $Usuarios usuarios, $Iteraciones vueltas cada uno, escrituras: $(-not $SinEscrituras)."
$pool = [RunspaceFactory]::CreateRunspacePool($Usuarios, $Usuarios)
$pool.Open()
$reloj = [System.Diagnostics.Stopwatch]::StartNew()
$hilos = foreach ($usuario in $sesiones) {
    $ps = [PowerShell]::Create().AddScript($trabajo).AddArgument($usuario).AddArgument($parametros)
    $ps.RunspacePool = $pool
    [pscustomobject]@{ PS = $ps; Handle = $ps.BeginInvoke() }
}
$todos = foreach ($hilo in $hilos) { $hilo.PS.EndInvoke($hilo.Handle); $hilo.PS.Dispose() }
$pool.Close()
$reloj.Stop()
$todos = @($todos | ForEach-Object { $_ })
$duracion = [Math]::Max(0, $reloj.Elapsed.TotalSeconds - 5)

function Get-Percentil([double[]]$valores, [double]$p) {
    $ordenados = $valores | Sort-Object
    $indice = [Math]::Ceiling($p * $ordenados.Count) - 1
    return $ordenados[[Math]::Max(0, $indice)]
}

# Crear devuelve 201; cualquier 4xx/5xx o fallo de conexión (0) cuenta como error.
$filas = foreach ($grupo in ($todos | Group-Object Consulta)) {
    $ms = [double[]]($grupo.Group | ForEach-Object Ms)
    $errores = @($grupo.Group | Where-Object { $_.Estado -eq 0 -or $_.Estado -ge 400 }).Count
    $p95 = Get-Percentil $ms 0.95
    [pscustomobject]@{
        Consulta  = $grupo.Name
        Muestras  = $ms.Count
        Errores   = $errores
        "p50 ms"  = [Math]::Round((Get-Percentil $ms 0.50), 1)
        "p95 ms"  = [Math]::Round($p95, 1)
        "Máx ms"  = [Math]::Round(($ms | Measure-Object -Maximum).Maximum, 1)
        Resultado = if ($errores -eq 0 -and $p95 -le $LimiteMs) { "CUMPLE" } else { "NO CUMPLE" }
    }
}

$totalErrores = @($todos | Where-Object { $_.Estado -eq 0 -or $_.Estado -ge 400 }).Count
$global95 = Get-Percentil ([double[]]($todos | ForEach-Object Ms)) 0.95
$cumple = ($filas | Where-Object Resultado -ne "CUMPLE").Count -eq 0

Write-Host ("RQNF-006 | {0} | {1} usuarios concurrentes | {2} solicitudes en {3:N1} s ({4:N1} por segundo)" -f `
    $BaseUrl, $Usuarios, $todos.Count, $duracion, ($todos.Count / [Math]::Max(1, $duracion)))
$filas | Sort-Object Consulta | Format-Table -AutoSize | Out-String -Width 160 | Write-Host
if ($totalErrores -gt 0) {
    Write-Host "Errores por código HTTP (0 = sin respuesta):"
    $todos | Where-Object { $_.Estado -eq 0 -or $_.Estado -ge 400 } | Group-Object Estado, Consulta |
        Select-Object Count, Name | Format-Table -AutoSize | Out-String | Write-Host
}
Write-Host ("Errores: {0} | p95 global: {1:N1} ms (límite {2} ms) -> {3}" -f `
    $totalErrores, $global95, $LimiteMs, $(if ($cumple) { "CUMPLE" } else { "NO CUMPLE" }))

if ($SalidaCsv) {
    $todos | Export-Csv -Path $SalidaCsv -NoTypeInformation -Encoding UTF8
    Write-Host "Detalle por solicitud: $SalidaCsv"
}
if (-not $cumple) { exit 1 }
