<#
.SYNOPSIS
    Deja la base de datos al día: ejecuta en orden los scripts de 2-Actualizaciones.

.DESCRIPTION
    Ejecuta cada archivo de "2-Actualizaciones" por orden de nombre (01_, 02_, ...), con
    sqlcmd -f 65001 (para que las tildes queden bien) y -b (se detiene en el primer error).
    Todos los scripts se pueden repetir: correrlo otra vez sobre una base al día no cambia nada.

    Los scripts traen "USE CADISADB;". Con -BaseDatos distinto de CADISADB, el script quita esa
    línea en una copia temporal para trabajar sobre la base indicada (por ejemplo, una copia
    desechable para probar). Los archivos del repositorio no se modifican.

    Funciona en Windows PowerShell 5.1.

.EXAMPLE
    .\Codigo BD\Actualizar-BaseDatos.ps1

.EXAMPLE
    .\Codigo BD\Actualizar-BaseDatos.ps1 -Servidor localhost -BaseDatos CADISADB_PRUEBA
#>
param(
    [string]$Servidor = ".\SQLEXPRESS",
    [string]$BaseDatos = "CADISADB"
)

$ErrorActionPreference = "Stop"
$carpeta = Join-Path $PSScriptRoot "2-Actualizaciones"
$scripts = @(Get-ChildItem -Path $carpeta -Filter "*.sql" | Sort-Object Name)
if ($scripts.Count -eq 0) { throw "No hay scripts en $carpeta." }

$existe = sqlcmd -S $Servidor -E -C -h -1 -W -Q "SET NOCOUNT ON; SELECT DB_ID(N'$BaseDatos');"
if ($LASTEXITCODE -ne 0) { throw "No se pudo conectar a $Servidor." }
if (($existe | Select-Object -First 1).Trim() -eq "NULL") {
    throw "La base $BaseDatos no existe. Créela primero con 1-Esquema\CrearBaseDatos.sql (ver GUIA_INICIO.md)."
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
$temporal = Join-Path ([IO.Path]::GetTempPath()) ("cadisa-bd-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $temporal | Out-Null

$correctos = 0
try {
    foreach ($script in $scripts) {
        Write-Host "== $($script.Name)"
        $ruta = $script.FullName
        if ($BaseDatos -ne "CADISADB") {
            $texto = [IO.File]::ReadAllText($ruta)
            $texto = [Text.RegularExpressions.Regex]::Replace($texto, '(?im)^\s*USE\s+\[?CADISADB\]?\s*;?\s*$', '')
            $ruta = Join-Path $temporal $script.Name
            [IO.File]::WriteAllText($ruta, $texto, $utf8)
        }
        sqlcmd -S $Servidor -E -C -I -b -f 65001 -d $BaseDatos -i $ruta | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host ""
            Write-Host "FALLÓ en $($script.Name). Los scripts siguientes no se ejecutaron." -ForegroundColor Red
            Write-Host "Vuelva a ejecutarlo para ver el error completo:"
            Write-Host "  sqlcmd -S `"$Servidor`" -E -C -I -b -f 65001 -d $BaseDatos -i `"$($script.FullName)`""
            exit 1
        }
        $correctos++
    }
}
finally {
    Remove-Item -Recurse -Force $temporal -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Listo: $correctos de $($scripts.Count) scripts aplicados en $BaseDatos." -ForegroundColor Green
