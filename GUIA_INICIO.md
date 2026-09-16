# Guía de inicio de SGO-CADISA

Esta guía explica cómo preparar el proyecto una sola vez y cómo iniciarlo después.

## Requisitos

- Windows PowerShell.
- Git.
- .NET SDK 10.0.401.
- Node.js 22.13 o posterior.
- SQL Server y la herramienta `sqlcmd` de ODBC 18.

## 1. Obtener el proyecto

Si el repositorio ya existe, abrir PowerShell y entrar en su carpeta:

```powershell
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA"
```

Si se trata de una computadora nueva, clonar el repositorio en una carpeta con permisos de escritura:

```powershell
New-Item -ItemType Directory -Path "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo" -Force
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo"
git clone --branch Branch-Sebastian https://github.com/Santiliwis/RepoCADISA.git RepoCADISA
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA"
```

No ejecutar estos comandos desde `C:\Windows\System32`. Cada integrante debe cambiar `Branch-Sebastian` por su rama personal cuando corresponda.

## 2. Configuración inicial — solo una vez

### Crear la base de datos

Comprobar si `CADISADB` ya existe:

```powershell
& "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE" -S ".\SQLEXPRESS" -E -C -b -Q "SELECT DB_ID(N'CADISADB') AS DatabaseId;"
```

Si el resultado es `NULL`, crearla ejecutando el script una sola vez:

```powershell
& "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE" -S ".\SQLEXPRESS" -E -C -b -i "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\Codigo BD\Tablas"
```

Para una instancia predeterminada de SQL Server Developer, cambiar `-S ".\SQLEXPRESS"` por `-S "localhost"`.

### Restaurar dependencias

```powershell
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA"
dotnet restore "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\SGO-CADISA.slnx"
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\Codigo VSC\FrontEnd"
npm.cmd ci
```

### Guardar la conexión local

Para la instancia `SQLEXPRESS`:

```powershell
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA"
dotnet user-secrets set "ConnectionStrings:CadisaDb" "Server=.\SQLEXPRESS;Database=CADISADB;Integrated Security=True;Encrypt=True;TrustServerCertificate=True" --project "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"
dotnet dev-certs https --trust
```

Para SQL Server Developer predeterminado, usar `Server=localhost` en la cadena de conexión. La conexión se guarda localmente y no se agrega al repositorio.

## 3. Inicio diario

Después de la configuración inicial, abrir este archivo desde el Explorador de archivos:

```text
C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\iniciar-desarrollo.cmd
```

Se abrirán la API, el frontend y el navegador. La aplicación quedará disponible en:

- Frontend: `http://localhost:5173`
- API: `https://localhost:7043`

Si se modifican `package.json` o `package-lock.json`, ejecutar nuevamente `npm.cmd ci` desde `Codigo VSC\FrontEnd`.

## 4. Inicio manual desde Visual Studio

También es posible abrir `SGO-CADISA.slnx` en Visual Studio y ejecutar la API con `Ctrl+F5`. Luego, en la terminal integrada, ejecutar:

```powershell
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\Codigo VSC\FrontEnd"
npm.cmd run dev
```

La API y el frontend son procesos separados, por lo que ambos deben permanecer ejecutándose.

## 5. Detener el proyecto

En cada ventana de la API y del frontend presionar `Ctrl+C`.

## 6. Comprobación rápida

Cada integrante debe poder mostrar estos cuatro resultados en su propia computadora.

Base de datos con las 35 tablas:

```powershell
& "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE" -S ".\SQLEXPRESS" -E -C -b -d CADISADB -Q "SELECT COUNT(*) AS Tablas FROM sys.tables; SELECT COUNT(*) AS ClavesForaneas FROM sys.foreign_keys;"
```

Resultado esperado: 35 tablas y 57 claves foráneas.

Compilación y pruebas del backend:

```powershell
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA"
dotnet build "SGO-CADISA.slnx" --configuration Release
dotnet test "SGO-CADISA.slnx" --configuration Release --no-build
```

Resultado esperado: 0 errores y 2 pruebas aprobadas.

Pruebas y compilación del frontend:

```powershell
Set-Location -LiteralPath "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\Codigo VSC\FrontEnd"
npm.cmd test
npm.cmd run build
```

Resultado esperado: 11 pruebas aprobadas y compilación correcta.

Aplicación en ejecución: iniciar `iniciar-desarrollo.cmd`, abrir `http://localhost:5173` y confirmar que el tablero muestra la base de datos como disponible y que la navegación de los diez módulos responde.
