<#
.SYNOPSIS
    Instala o actualiza la base de SGO-CADISA en un servidor remoto (Azure SQL) y, si se pide,
    carga los datos ficticios de demostración y una cuenta por rol.

.DESCRIPTION
    Azure SQL no permite CREATE DATABASE ni USE dentro de los scripts: la base se crea antes en
    el portal y este script trabaja sobre ella. Se usan copias temporales de los .sql sin esas
    instrucciones; los archivos del repositorio no se modifican.

    1. Si la base está vacía, ejecuta 1-Esquema\CrearBaseDatos.sql.
    2. Ejecuta en orden los scripts de 2-Actualizaciones (se pueden repetir).
    3. Con -ConDatosDemo: carga Pruebas\Demo_5Clientes_5Tecnicos_5Ordenes.sql y
       Pruebas\Demo_Sprint3_AgendaYFacturacion.sql (solo la primera vez) y crea las cuentas
       admin/operaciones/tecnico/facturacion/gerente.demo@cadisa.test con -ClaveDemo.

    La contraseña del usuario SQL se toma de la variable SQLCMDPASSWORD o se pide al
    ejecutar; nunca se escribe en archivos. Sin -Usuario se usa autenticación de Windows
    (para probar sobre un SQL Server local).

    Funciona en Windows PowerShell 5.1.

.EXAMPLE
    .\Codigo BD\Instalar-BaseDatosRemota.ps1 -Servidor sgo-cadisa.database.windows.net -BaseDatos CADISADB -Usuario cadisaadmin -ConDatosDemo -ClaveDemo "Demo-Cadisa-2026"
#>
param(
    [Parameter(Mandatory = $true)][string]$Servidor,
    [string]$BaseDatos = "CADISADB",
    [string]$Usuario,
    [switch]$ConDatosDemo,
    [string]$ClaveDemo
)

$ErrorActionPreference = "Stop"

if ($ConDatosDemo -and -not $ClaveDemo) {
    $ClaveDemo = Read-Host "Clave para las cuentas de demostración (8+ caracteres, mayúscula, minúscula y número)"
}

if ($ConDatosDemo -and ($ClaveDemo.Length -lt 8 -or $ClaveDemo -notmatch '[A-Z]' -or $ClaveDemo -notmatch '[a-z]' -or $ClaveDemo -notmatch '[0-9]')) {
    throw "Con -ConDatosDemo indique -ClaveDemo: 8 o más caracteres con mayúscula, minúscula y número."
}

$autenticacion = @("-E")
if ($Usuario) {
    if (-not $env:SQLCMDPASSWORD) {
        $segura = Read-Host "Contraseña del usuario SQL $Usuario" -AsSecureString
        $env:SQLCMDPASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR(
            [Runtime.InteropServices.Marshal]::SecureStringToBSTR($segura))
    }
    $autenticacion = @("-U", $Usuario)
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
$temporal = Join-Path ([IO.Path]::GetTempPath()) ("cadisa-remota-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $temporal | Out-Null

function Invoke-Sql([string[]]$Argumentos) {
    $salida = & sqlcmd -S $Servidor @autenticacion -d $BaseDatos -C -I -b -f 65001 -h -1 -W @Argumentos
    if ($LASTEXITCODE -ne 0) { throw ($salida -join [Environment]::NewLine) }
    return $salida
}

function Get-Consulta([string]$Sql) {
    return ((Invoke-Sql @("-Q", "SET NOCOUNT ON; $Sql")) | Select-Object -First 1).Trim()
}

function Invoke-Archivo([string]$Ruta, [string]$Etiqueta) {
    $texto = [IO.File]::ReadAllText($Ruta)
    # Quita la creación de la base y los USE: en Azure SQL la base ya existe y es la conexión actual.
    $texto = [Text.RegularExpressions.Regex]::Replace($texto, "(?is)IF\s+DB_ID\('CADISADB'\)\s+IS\s+NULL\s+BEGIN.*?END\s*GO", "")
    $texto = [Text.RegularExpressions.Regex]::Replace($texto, '(?im)^\s*USE\s+\[?CADISADB\]?\s*;?\s*$', '')
    # Los datos de demostración se protegen con DB_NAME() = 'CADISADB'; aquí la base es la indicada.
    $texto = [Text.RegularExpressions.Regex]::Replace($texto, "DB_NAME\(\)\s*<>\s*N'CADISADB'", "DB_NAME() <> N'$BaseDatos'")
    $copia = Join-Path $temporal ([IO.Path]::GetFileName($Ruta))
    [IO.File]::WriteAllText($copia, $texto, $utf8)
    Write-Host "== $Etiqueta"
    try { Invoke-Sql @("-i", $copia) | Out-Null }
    catch {
        Write-Host "FALLÓ en $Etiqueta. No se ejecutó nada más." -ForegroundColor Red
        throw
    }
}

function Get-HashIdentityV3([string]$Texto) {
    # Mismo formato que la API (RQNF-002): 0x01 | HMACSHA512 | 100 000 iteraciones | sal de 16 bytes.
    $sal = New-Object byte[] 16
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($sal)
    $pbkdf2 = New-Object Security.Cryptography.Rfc2898DeriveBytes($Texto, $sal, 100000, [Security.Cryptography.HashAlgorithmName]::SHA512)
    $encabezado = [byte[]](0x01, 0, 0, 0, 2, 0, 1, 0x86, 0xA0, 0, 0, 0, 16)
    return [Convert]::ToBase64String($encabezado + $sal + $pbkdf2.GetBytes(32))
}

try {
    Write-Host "Conectando a $Servidor / $BaseDatos..."
    $tieneEsquema = Get-Consulta "SELECT CASE WHEN OBJECT_ID(N'dbo.Usuario', N'U') IS NULL THEN 0 ELSE 1 END;"

    if ($tieneEsquema -eq "0") {
        Invoke-Archivo (Join-Path $PSScriptRoot "1-Esquema\CrearBaseDatos.sql") "1-Esquema\CrearBaseDatos.sql"
    }
    else {
        Write-Host "== El esquema ya existe: solo se aplican las actualizaciones."
    }

    $scripts = @(Get-ChildItem -Path (Join-Path $PSScriptRoot "2-Actualizaciones") -Filter "*.sql" | Sort-Object Name)
    foreach ($script in $scripts) {
        Invoke-Archivo $script.FullName "2-Actualizaciones\$($script.Name)"
    }

    if ($ConDatosDemo) {
        $tieneDemo = Get-Consulta "SELECT COUNT(*) FROM dbo.Cliente WHERE Cedula = '999990001';"
        if ($tieneDemo -eq "0") {
            Invoke-Archivo (Join-Path $PSScriptRoot "Pruebas\Demo_5Clientes_5Tecnicos_5Ordenes.sql") "Pruebas\Demo_5Clientes_5Tecnicos_5Ordenes.sql"
            Invoke-Archivo (Join-Path $PSScriptRoot "Pruebas\Demo_Sprint3_AgendaYFacturacion.sql") "Pruebas\Demo_Sprint3_AgendaYFacturacion.sql"
        }
        else {
            Write-Host "== Los datos de demostración ya estaban cargados."
        }

        # Cuentas de demostración, una por rol. El técnico es Daniela (empleado 2 de los datos demo).
        $tecnico = "T" + [char]0xE9 + "cnico"
        $facturacion = "Facturaci" + [char]0xF3 + "n"
        $cuentas = @(
            @{ correo = "admin.demo@cadisa.test";       nombre = "Sebastián Administrador"; rol = "Administrador"; empleado = "NULL" },
            @{ correo = "operaciones.demo@cadisa.test"; nombre = "Olga Operaciones";        rol = "Operaciones";   empleado = "NULL" },
            @{ correo = "tecnico.demo@cadisa.test";     nombre = "Daniela Técnico";         rol = $tecnico;        empleado = "2" },
            @{ correo = "facturacion.demo@cadisa.test"; nombre = "Fabiola Facturación";     rol = $facturacion;    empleado = "NULL" },
            @{ correo = "gerente.demo@cadisa.test";     nombre = "Gabriel Gerente";         rol = "Gerente";       empleado = "NULL" }
        )
        $sql = "SET NOCOUNT ON;`r`n"
        foreach ($c in $cuentas) {
            $sql += "IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE Correo = '$($c.correo)') " +
                    "INSERT dbo.Usuario (EstadoID, RolID, EmpleadoID, Nombre, Correo, PasswordHash) " +
                    "SELECT e.EstadoID, r.RolID, $($c.empleado), N'$($c.nombre)', '$($c.correo)', '$(Get-HashIdentityV3 $ClaveDemo)' " +
                    "FROM dbo.Roles r CROSS JOIN dbo.Estado e JOIN dbo.CategoriaEstado ce ON ce.CategoriaEstadoID = e.CategoriaEstadoID " +
                    "WHERE r.Descripcion = N'$($c.rol)' AND ce.Nombre = N'Acceso' AND e.NombreEstado = N'Activo';`r`n"
        }
        $archivoCuentas = Join-Path $temporal "cuentas.sql"
        [IO.File]::WriteAllText($archivoCuentas, $sql, $utf8)
        Write-Host "== Cuentas de demostración"
        Invoke-Sql @("-i", $archivoCuentas) | Out-Null
    }

    $resumen = Get-Consulta "SELECT CONCAT(COUNT(*), ' usuarios; ', (SELECT COUNT(*) FROM dbo.Cliente), ' clientes; ', (SELECT COUNT(*) FROM dbo.OrdenCompleta), ' órdenes') FROM dbo.Usuario;"
    Write-Host ""
    Write-Host "Listo: $BaseDatos al día ($resumen)." -ForegroundColor Green
}
finally {
    Remove-Item -Recurse -Force $temporal -ErrorAction SilentlyContinue
}
