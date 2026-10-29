# Configura el envío real de correos (recuperar contraseña y activar cuenta) en esta computadora.
# Los datos quedan en los user-secrets locales de la API; nunca en el repositorio.
# Uso:  .\Herramientas\configurar-correo.ps1          (pide el correo y la contraseña de aplicación)
#       .\Herramientas\configurar-correo.ps1 -Quitar  (vuelve al modo simulado)
param(
    [switch]$Quitar
)

$ErrorActionPreference = "Stop"
$raiz = Split-Path $PSScriptRoot -Parent
$proyecto = Join-Path $raiz "Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"

function Set-Secreto([string]$clave, [string]$valor) {
    dotnet user-secrets set $clave $valor --project $proyecto | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "No se pudo guardar $clave." }
}

if ($Quitar) {
    foreach ($clave in "Smtp:Host", "Smtp:Port", "Smtp:User", "Smtp:Password", "Smtp:From", "Smtp:EnableSsl") {
        dotnet user-secrets remove $clave --project $proyecto | Out-Null
    }
    Write-Host "Correo en modo simulado: los enlaces se verán en la consola de la API."
    exit 0
}

Write-Host "Se necesita una cuenta de Gmail con verificación en dos pasos y una contraseña de aplicación"
Write-Host "(https://myaccount.google.com/apppasswords). No use la contraseña normal de Gmail."
Write-Host ""

$correoEquipo = "admin.cadisa@gmail.com"
$correo = (Read-Host "Correo que enviará los mensajes (Enter = $correoEquipo)").Trim()
if (-not $correo) { $correo = $correoEquipo }
if ($correo -notmatch '^[^\s@]+@[^\s@]+\.[^\s@]{2,}$') { throw "Correo no válido." }

$seguro = Read-Host "Contraseña de aplicación (16 letras)" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($seguro)
try {
    $clave = ([Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)) -replace '\s', ''
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
}
if ($clave.Length -ne 16) { throw "La contraseña de aplicación debe tener 16 letras (sin contar espacios)." }

Set-Secreto "Smtp:Host" "smtp.gmail.com"
Set-Secreto "Smtp:Port" "587"
Set-Secreto "Smtp:EnableSsl" "true"
Set-Secreto "Smtp:User" $correo
Set-Secreto "Smtp:From" $correo
Set-Secreto "Smtp:Password" $clave
$clave = $null

Write-Host ""
Write-Host "Listo. Reinicie la API (cierre la ventana de la API y vuelva a abrir iniciar-desarrollo.cmd)."
Write-Host "Al arrancar ya no debe aparecer el aviso 'SMTP no configurado'."
