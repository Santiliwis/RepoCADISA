<#
.SYNOPSIS
  Respaldo completo diario de CADISADB, con verificación y política de retención.

.DESCRIPTION
  1. BACKUP DATABASE ... WITH CHECKSUM (comprimido si la edición lo permite).
  2. RESTORE VERIFYONLY sobre el archivo generado.
  3. Si aún no hay copia del mes en Mensuales, guarda una allí.
  4. Aplica la retención: borra de Diarios lo anterior a -DiasDiarios y de Mensuales lo anterior
     a -MesesMensuales. La retención solo corre si el respaldo de hoy quedó verificado.
  5. Agrega una línea a respaldos.csv con el resultado.

  El archivo lo escribe la cuenta del servicio de SQL Server: esa cuenta necesita permiso de
  escritura en -Destino. Quien ejecute el script necesita BACKUP DATABASE (db_backupoperator).
#>
param(
    [string]$Servidor = "localhost",
    [string]$BaseDatos = "CADISADB",
    [string]$Destino = "C:\Respaldos\CADISADB",
    [int]$DiasDiarios = 30,
    [int]$MesesMensuales = 12
)

$ErrorActionPreference = "Stop"
$diarios = Join-Path $Destino "Diarios"
$mensuales = Join-Path $Destino "Mensuales"
$bitacora = Join-Path $Destino "respaldos.csv"
New-Item -ItemType Directory -Force -Path $diarios, $mensuales | Out-Null

function Invoke-Sql([string]$consulta) {
    $conexion = New-Object System.Data.SqlClient.SqlConnection(
        "Server=$Servidor;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True")
    try {
        $conexion.Open()
        $comando = $conexion.CreateCommand()
        $comando.CommandText = $consulta
        $comando.CommandTimeout = 0
        [void]$comando.ExecuteNonQuery()
    }
    finally { $conexion.Dispose() }
}

function Write-Bitacora([string]$resultado, [string]$archivo, [double]$mb, [string]$detalle) {
    [pscustomobject]@{
        FechaUtc  = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss")
        Resultado = $resultado
        Archivo   = $archivo
        TamanoMB  = $mb
        Detalle   = $detalle
    } | Export-Csv -Path $bitacora -Append -NoTypeInformation -Encoding UTF8
}

$archivo = Join-Path $diarios ("{0}_{1:yyyyMMdd_HHmmss}.bak" -f $BaseDatos, (Get-Date))
$ruta = $archivo.Replace("'", "''")
$nombre = $BaseDatos.Replace("]", "]]")

try {
    try {
        Invoke-Sql "BACKUP DATABASE [$nombre] TO DISK = N'$ruta' WITH CHECKSUM, COMPRESSION, INIT"
    }
    catch {
        # Las ediciones sin compresión rechazan COMPRESSION: se reintenta sin ella.
        if ($_.Exception.Message -notmatch "COMPRESSION") { throw }
        Invoke-Sql "BACKUP DATABASE [$nombre] TO DISK = N'$ruta' WITH CHECKSUM, INIT"
    }

    Invoke-Sql "RESTORE VERIFYONLY FROM DISK = N'$ruta' WITH CHECKSUM"
    $mb = [math]::Round((Get-Item $archivo).Length / 1MB, 2)

    $mes = Get-Date -Format "yyyyMM"
    if (-not (Get-ChildItem $mensuales -Filter "${BaseDatos}_${mes}*.bak" -ErrorAction SilentlyContinue)) {
        Copy-Item $archivo (Join-Path $mensuales (Split-Path $archivo -Leaf))
    }

    $limiteDiarios = (Get-Date).AddDays(-$DiasDiarios)
    $limiteMensuales = (Get-Date).AddMonths(-$MesesMensuales)
    $borrados = @(
        Get-ChildItem $diarios -Filter "*.bak" | Where-Object LastWriteTime -lt $limiteDiarios
        Get-ChildItem $mensuales -Filter "*.bak" | Where-Object LastWriteTime -lt $limiteMensuales
    )
    $borrados | Remove-Item -Force

    Write-Bitacora "Correcto" $archivo $mb "Verificado; retención: $($borrados.Count) archivo(s) vencido(s) eliminado(s)"
    Write-Host "Respaldo correcto: $archivo ($mb MB)"
}
catch {
    $mensaje = $_.Exception.Message
    if (Test-Path $archivo) { Remove-Item $archivo -Force -ErrorAction SilentlyContinue }
    Write-Bitacora "Fallo" $archivo 0 ($mensaje -replace "\s+", " ")
    Write-Host "Respaldo fallido: $mensaje"
    exit 1
}
