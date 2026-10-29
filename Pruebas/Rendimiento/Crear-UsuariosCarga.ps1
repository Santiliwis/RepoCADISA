<#
.SYNOPSIS
    RQNF-006: crea las 30 cuentas de prueba de Carga-RQNF006.ps1 en una base DESECHABLE.

.DESCRIPTION
    carga01..carga05 = Administrador, carga06..carga25 = Operaciones, carga26..carga30 = Técnico
    (los técnicos se enlazan a los empleados 2 a 6, que tienen órdenes en las bases cargadas con
    Codigo BD\Pruebas\RQNF005_OrdenesRepresentativas.sql).

    La contraseña se lee de CADISA_PERF_PASSWORD y se guarda con el mismo formato que usa la API
    (ASP.NET Identity v3: PBKDF2-HMAC-SHA512, 100 000 iteraciones). Si una cuenta ya existe, no
    se toca. Se niega a trabajar sobre CADISADB.

.EXAMPLE
    $env:CADISA_PERF_PASSWORD = '<contraseña de prueba>'
    .\Pruebas\Rendimiento\Crear-UsuariosCarga.ps1 -BaseDatos CADISADB_RQNF006
#>
param(
    [Parameter(Mandatory = $true)][string]$BaseDatos,
    [string]$Servidor = ".\SQLEXPRESS",
    [string]$PatronCorreo = "carga{0:00}@rqnf006.test"
)

$ErrorActionPreference = "Stop"
if ($BaseDatos -eq "CADISADB") { throw "Use una base desechable (por ejemplo CADISADB_RQNF006), nunca CADISADB." }
$password = $env:CADISA_PERF_PASSWORD
if ([string]::IsNullOrEmpty($password)) { throw "Defina la variable de entorno CADISA_PERF_PASSWORD." }

function Get-HashIdentityV3([string]$clave) {
    $salt = New-Object byte[] 16
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($salt)
    $pbkdf2 = New-Object Security.Cryptography.Rfc2898DeriveBytes($clave, $salt, 100000, [Security.Cryptography.HashAlgorithmName]::SHA512)
    $subclave = $pbkdf2.GetBytes(32)
    # Formato: 0x01 | PRF (2 = HMACSHA512) | iteraciones | largo de la sal, en big-endian.
    $encabezado = [byte[]](0x01, 0, 0, 0, 2, 0, 1, 0x86, 0xA0, 0, 0, 0, 16)
    return [Convert]::ToBase64String($encabezado + $salt + $subclave)
}

$sql = New-Object System.Text.StringBuilder
[void]$sql.AppendLine("SET NOCOUNT ON;")
for ($n = 1; $n -le 30; $n++) {
    $rol = if ($n -le 5) { 1 } elseif ($n -le 25) { 2 } else { 3 }
    $empleado = if ($n -ge 26) { $n - 24 } else { "NULL" }
    $correo = $PatronCorreo -f $n
    $hash = Get-HashIdentityV3 $password
    $linea = ("IF NOT EXISTS (SELECT 1 FROM Usuario WHERE Correo = '{0}') " +
        "INSERT Usuario (EstadoID, RolID, EmpleadoID, Nombre, Correo, PasswordHash) " +
        "VALUES (2, {1}, {2}, N'Carga {3:00}', '{0}', '{4}');") -f $correo, $rol, $empleado, $n, $hash
    [void]$sql.AppendLine($linea)
}
[void]$sql.AppendLine("SELECT r.Descripcion AS Rol, COUNT(*) AS Cuentas FROM Usuario u JOIN Roles r ON r.RolID = u.RolID WHERE u.Correo LIKE 'carga%' GROUP BY r.Descripcion;")

$archivo = [IO.Path]::GetTempFileName()
try {
    [IO.File]::WriteAllText($archivo, $sql.ToString(), (New-Object Text.UTF8Encoding($false)))
    sqlcmd -S $Servidor -E -C -I -b -f 65001 -d $BaseDatos -i $archivo
    if ($LASTEXITCODE -ne 0) { throw "sqlcmd terminó con error." }
}
finally {
    Remove-Item $archivo -ErrorAction SilentlyContinue
}
