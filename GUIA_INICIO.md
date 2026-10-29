# Guía de inicio de SGO-CADISA

Esta guía explica cómo preparar el proyecto una sola vez y cómo iniciarlo después.

## Requisitos

- Windows PowerShell.
- Git.
- .NET SDK 10.0.401.
- Node.js 22.13 o posterior.
- SQL Server y `sqlcmd` disponible en PowerShell.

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

### Crear o actualizar la base de datos

Los scripts están en `Codigo BD`, ordenados por carpeta. El detalle de cada uno está en [Codigo BD/README.md](Codigo%20BD/README.md).

Todos los comandos que ejecutan un `.sql` llevan `-f 65001`. Sin esa opción, `sqlcmd` lee los scripts (guardados en UTF-8) como ANSI y guarda mal las tildes: `San SebastiÃ¡n` en vez de `San Sebastián`. SSMS no tiene este problema.

1. Comprobar si `CADISADB` ya existe:

```powershell
sqlcmd -S ".\SQLEXPRESS" -E -C -b -Q "SELECT DB_ID(N'CADISADB') AS DatabaseId;"
```

2. Si el resultado es `NULL`, crear la base y sus tablas. Este paso se hace una sola vez:

```powershell
sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -i ".\Codigo BD\1-Esquema\CrearBaseDatos.sql"
```

3. Ponerla al día. Este paso también sirve después de cada `git pull`, porque los scripts se pueden repetir sin duplicar datos. Ejecuta en orden los scripts de `2-Actualizaciones` y se detiene en el primero que falle:

```powershell
powershell -ExecutionPolicy Bypass -File ".\Codigo BD\Actualizar-BaseDatos.ps1"
```

Para una instancia predeterminada de SQL Server Developer, agregar `-Servidor localhost`.

Si los scripts se ejecutaron antes sin `-f 65001` y aparecen textos como `EscazÃº`, repararlos una vez. El script solo cambia las filas dañadas y se puede repetir:

```powershell
sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i ".\Codigo BD\3-Opcionales\RepararTildes.sql"
```

Opcional, para desarrollo local: cargar 5 clientes, 5 técnicos, 5 servicios y 5 órdenes ficticias. Se ejecuta una sola vez; si los datos demo ya existen, se detiene sin insertar nada:

```powershell
sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i ".\Codigo BD\Pruebas\Demo_5Clientes_5Tecnicos_5Ordenes.sql"
```

Todos los comandos de esta guía se ejecutan desde la raíz del repositorio (`RepoCADISA`).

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

### Crear el primer administrador

Solo en desarrollo y cuando todavía no existen usuarios, configurar temporalmente el correo y una contraseña propia de al menos 12 caracteres con mayúscula, minúscula y número. Sustituir los dos valores de ejemplo antes de ejecutar:

```powershell
dotnet user-secrets set "BootstrapAdmin:Email" "admin@su-dominio.example" --project "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"
dotnet user-secrets set "BootstrapAdmin:Password" "Cambie_Esta_Clave123" --project "C:\Dev\_Universidad\_ProyectoCadisa\_desarrollo\RepoCADISA\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"
```

Iniciar la API una vez. Después de verificar que el primer administrador puede entrar, quitar esos dos valores locales con `dotnet user-secrets remove` para cada clave. Los administradores posteriores se crean desde **Usuarios**; el código de activación se entrega por un canal privado y vence en 24 horas. Si vence, **Nuevo código** invalida el anterior. Nunca se publica ni se guarda en el repositorio.

### Correo para recuperar contraseña y activar cuentas

Mientras no se configure, la API **no envía correos**: al arrancar muestra el aviso `SMTP no configurado` y, cuando alguien pide recuperar la contraseña, el enlace aparece solo en la consola de la API. Por eso "no llega nada" al correo.

El equipo envía los correos desde `admin.cadisa@gmail.com` (cuenta con verificación en dos pasos y una contraseña de aplicación de 16 letras; Google no permite usar la contraseña normal para SMTP). La contraseña de aplicación se comparte solo por mensaje privado. Como cada integrante corre su propia API, cada computadora lo configura una vez:

1. Pedir la contraseña de aplicación a Sebastián por privado.
2. Desde la raíz del repositorio ejecutar el script; en el correo basta con presionar Enter y luego pegar las 16 letras:

```powershell
powershell -ExecutionPolicy Bypass -File .\Herramientas\configurar-correo.ps1
```

3. Reiniciar la API. El aviso `SMTP no configurado` ya no debe aparecer.

Los datos quedan en los user-secrets de esa computadora y nunca en el repositorio. Para volver al modo simulado: `powershell -ExecutionPolicy Bypass -File .\Herramientas\configurar-correo.ps1 -Quitar`.

El correo solo se envía si la cuenta está **Activa**; para correos no registrados o cuentas pendientes la pantalla muestra el mismo mensaje genérico a propósito, para no revelar qué correos existen.

### PDF de órdenes

El PDF se arma con la plantilla HTML `Codigo VSC/Backend/SGO.CADISA.Infrastructure/Recursos/PlantillaOrden.html`; para cambiar el diseño se edita ese archivo (HTML y CSS). La API lo convierte a PDF con Microsoft Edge, que viene con Windows, o con Chrome, sin abrir ventanas. No hay que instalar nada.

Si el navegador está en otra ruta, se indica una vez:

```powershell
dotnet user-secrets set "Pdf:Navegador" "C:\ruta\al\navegador\msedge.exe" --project ".\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"
```

Si no encuentra ningún navegador, la API genera el PDF con el diseño de respaldo (QuestPDF) y lo avisa en la consola.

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

Base de datos con todos los scripts de la sección 2 aplicados:

```powershell
sqlcmd -S ".\SQLEXPRESS" -E -C -b -d CADISADB -Q "SELECT COUNT(*) AS Tablas FROM sys.tables; SELECT COUNT(*) AS ClavesForaneas FROM sys.foreign_keys;"
```

Resultado esperado: 41 tablas. Con los datos demo cargados, 77 claves foráneas.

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

Resultado esperado: 6 pruebas de rutas aprobadas y compilación correcta.

Aplicación en ejecución: iniciar `iniciar-desarrollo.cmd`, abrir `http://localhost:5173` y confirmar que aparece **Iniciar sesión**. Con la cuenta de administrador, **Usuarios** permite crear una cuenta y asignar un rol. **Clientes** permite registrar y buscar después de cargar su script SQL. **Estado del sistema** muestra la disponibilidad de API y base de datos.
