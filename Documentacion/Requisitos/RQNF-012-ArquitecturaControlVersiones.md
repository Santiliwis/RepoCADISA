# RQNF-012 — Arquitectura en capas, control de versiones y pruebas automatizadas

## Requerimiento

| Campo | Detalle |
|---|---|
| Código | `RQNF-012` (`SCRUM-56`) |
| Especificación (`AN01`, pág. 8) | El código deberá organizarse en capas, usar control de versiones y contar con pruebas automatizadas de reglas críticas. |
| Tipo | Mantenibilidad |
| Criterio de validación | Revisión arquitectónica y ejecución de la suite en integración continua. |

---

## 1. Organización arquitectónica en capas

La solución **SGO-CADISA** implementa la arquitectura cliente-servidor en capas definida en el documento de arquitectura (`AR01`, págs. 5–7), separando presentación, exposición HTTP, lógica de negocio, acceso a datos y persistencia relacional.

```
┌──────────────────────────────────────────────────────────────────────────┐
│ Capa de Presentación — Codigo VSC/FrontEnd (React 19 + TypeScript + Vite)│
│ Páginas, componentes, cliente HTTP con CSRF y validación previa en UI    │
└────────────────────────────────────┬─────────────────────────────────────┘
                                     │ HTTPS / JSON + Cookie HttpOnly + CSRF
                                     ▼
┌──────────────────────────────────────────────────────────────────────────┐
│ Capa de Exposición HTTP — SGO.CADISA.Api (ASP.NET Core .NET 10)          │
│ Minimal APIs por módulo, CadisaPolicies, Antiforgery, RateLimiter,       │
│ ErrorHandlingMiddleware y composición de dependencias (Program.cs)       │
└──────────────────┬───────────────────────────────────┬───────────────────┘
                   │                                   │
                   ▼                                   ▼
┌────────────────────────────────────┐ ┌───────────────────────────────────┐
│ Capa de Aplicación / Dominio       │ │ Capa de Infraestructura           │
│ SGO.CADISA.Application + Logicas   │◄┤ SGO.CADISA.Infrastructure         │
│ Casos de uso (*Logica), reglas     │ │ CadisaDbContext (EF Core 10),     │
│ puras (Reglas*), objetos/DTOs y    │ │ repositorios (*AD), PDF y SMTP    │
│ contratos de salida (I*AD)         │ └─────────────────┬─────────────────┘
└────────────────────────────────────┘                   │
                                                         │ T-SQL / TLS
                                                         ▼
                                       ┌───────────────────────────────────┐
                                       │ Capa de Datos — Codigo BD         │
                                       │ SQL Server (CADISADB): tablas,    │
                                       │ restricciones, índices y bitácora │
                                       └───────────────────────────────────┘
```

### 1.1 Responsabilidad y fronteras por capa

| Capa | Ubicación en el repositorio | Responsabilidad | Regla de dependencia |
|---|---|---|---|
| **Presentación** | `Codigo VSC/FrontEnd/src/` (`pages/`, `components/`, `api/`, `utils/`, `types/`, `styles/`) | Interfaz web responsiva, navegación protegida por rol (`routes.tsx`), consumo de endpoints REST y retroalimentación al usuario. | Se comunica únicamente con `SGO.CADISA.Api` mediante `fetch` con credenciales `same-origin` y encabezado `X-CSRF-TOKEN`. |
| **Exposición HTTP (`Api`)** | `Codigo VSC/Backend/SGO.CADISA.Api/` | Endpoints agrupados por módulo (`AuthenticationEndpoints`, `UsuarioEndpoints`, `ClientesEndpoints`, `CatalogosEndpoints`, `ServiciosEndpoints`, `OrdenesEndpoints`, `AgendaEndpoints`, `EmpleadosEndpoints`, `FacturacionEndpoints`, `AdministracionEndpoints`, `SystemEndpoints`), autorización (`Authorization/CadisaPolicies.cs`) y middleware de errores (`ErrorHandling/ErrorHandlingMiddleware.cs`). | Referencia a `SGO.CADISA.Application` y `SGO.CADISA.Infrastructure` para componer el contenedor de inyección de dependencias. |
| **Aplicación y Dominio (`Application`)** | `Codigo VSC/Backend/SGO.CADISA.Application/` y `Codigo VSC/Backend/Logicas/` | Reglas de negocio puras (`ReglasFacturacion`, `ReglasEstadoRegistro`, `ReglasImportacionClientes`, `ReglasBitacoraAuditoria`, `DisponibilidadTecnicosCalculator`, `EstadosOrden`, `TransicionesEstadoTecnico`, `ValidadorEvidenciaObservacion`, `ValidacionesCliente`), casos de uso (`*Logica`), objetos de transferencia y contratos (`InterfazAD/I*AD`, `InterfazServicios/*`, `InterfazLN/*`). | **No depende** de `SGO.CADISA.Infrastructure`, `SGO.CADISA.Api`, `Microsoft.EntityFrameworkCore` ni `Microsoft.Data.SqlClient`. |
| **Infraestructura (`Infrastructure`)** | `Codigo VSC/Backend/SGO.CADISA.Infrastructure/` | Persistencia con Entity Framework Core (`Persistence/CadisaDbContext.cs`), implementaciones de acceso a datos (`Persistence/AccesoDatos/*AD.cs`), generadores de PDF (`Servicios/HtmlOrdenPdfGenerator.cs`, `Servicios/HtmlFacturaPdfGenerator.cs`, `Servicios/QuestPdfOrdenGenerator.cs`), correo (`Servicios/SmtpEmailService.cs`) y registro de servicios (`DependencyInjection.cs`). | Referencia a `SGO.CADISA.Application`; **no depende** de `SGO.CADISA.Api`. |
| **Base de datos (`Codigo BD`)** | `Codigo BD/1-Creacion/`, `Codigo BD/2-Actualizaciones/`, `Codigo BD/3-Datos Semilla/` | Definición declarativa del esquema relacional en SQL Server (`CADISADB`), actualizaciones incrementales numeradas (`01` a `19`) y datos semilla de catálogos. | Scripts SQL idempotentes versionados junto con el código fuente. |

---

## 2. Reglas de compilación y calidad estática

El repositorio aplica verificación estática estricta en todas las capas para impedir regresiones estructurales:

1. **Backend (`.NET 10` — `Directory.Build.props`):**
   - `TargetFramework`: `net10.0`
   - `Nullable`: `enable` (referencias nulas explícitas en toda la solución)
   - `TreatWarningsAsErrors`: `true` (cualquier advertencia del compilador o de los analizadores detiene la compilación)
   - `AnalysisLevel`: `latest-recommended`
   - `EnableRequestDelegateGenerator`: `true` en `SGO.CADISA.Api.csproj` para compilar los delegados de Minimal API en tiempo de compilación.
2. **Frontend (`React 19 + TypeScript 5.8` — `Codigo VSC/FrontEnd/package.json` y `tsconfig.json`):**
   - Verificación de tipos con `tsc -b` / `tsc --noEmit` en modo estricto.
   - Análisis estático con `eslint .` (`npm run lint`) sin advertencias ni errores.

---

## 3. Control de versiones y flujo de integración

El código fuente, las pruebas automatizadas, los scripts de base de datos y la documentación técnica se gestionan en el repositorio Git `Santiliwis/RepoCADISA` bajo las siguientes prácticas:

- **Trabajo en ramas aisladas (`Branch-*`):** cada incremento del backlog se desarrolla sobre una rama dedicada y se integra hacia `main` mediante *Pull Requests* con descripción técnica, criterios verificados y evidencia de pruebas.
- **Trazabilidad de esquema SQL:** todo cambio en la base de datos se registra como un script numerado en `Codigo BD/2-Actualizaciones/` (`01_Sprint1Seguridad.sql` hasta `19_RM-10-02_EstadoClientes.sql`) y se documenta en `Codigo BD/README.md`, manteniendo la compatibilidad con el preparador reproducible `Demo-Sprint3/Preparar-BaseDemo.ps1`.
- **Higiene del árbol de versión (`.gitignore`):** se excluyen artefactos de compilación (`bin/`, `obj/`, `dist/`, `node_modules/`), respaldos locales (`.bak`) y secretos de usuario (`UserSecretsId`), conservando únicamente código fuente, pruebas, configuración de integración continua y documentación.

---

## 4. Suite de pruebas automatizadas de reglas críticas

La solución cuenta con tres conjuntos de pruebas automatizadas que se ejecutan sin requerir una instancia externa de SQL Server en integración continua:

### 4.1 Revisión arquitectónica automatizada (`RQNF012_ArquitecturaTests.cs`)

Ubicación: `Codigo VSC/Backend/SGO.CADISA.Api.Tests/RQNF012_ArquitecturaTests.cs`

| Prueba automatizada | Regla arquitectónica verificada |
|---|---|
| `CapaApplicationNoDependeDeInfrastructureNiApiNiProveedoresSql` | `SGO.CADISA.Application` no referencia `SGO.CADISA.Infrastructure`, `SGO.CADISA.Api`, `Microsoft.EntityFrameworkCore` ni `Microsoft.Data.SqlClient`. |
| `CapaInfrastructureDependeDeApplicationPeroNoDeApi` | `SGO.CADISA.Infrastructure` implementa los contratos de `SGO.CADISA.Application` y no referencia `SGO.CADISA.Api`. |
| `CapaApiComponeApplicationEInfrastructure` | `SGO.CADISA.Api` actúa como raíz de composición de `Application` e `Infrastructure`. |
| `ContratoDeAccesoADatosTieneImplementacionRegistrada` | Los 23 contratos `I*AD` de `SGO.CADISA.Application.InterfazAD` tienen implementación concreta en `SGO.CADISA.Infrastructure` registrada en el contenedor de dependencias. |
| `ServicioDeAplicacionResuelveDesdeContenedor` | Los 18 servicios y clases de lógica de negocio (`*Logica`, `ISystemStatusService`, `IAgendaService`, `IOrdenPdfGenerator`, `IFacturaPdfGenerator`, `IEmailService`, etc.) resuelven sin dependencias faltantes. |
| `TodosLosEndpointsRequierenAutorizacionOEstanEnListaPublicaExplicita` | Todo `RouteEndpoint` registrado en `SGO.CADISA.Api` exige una política de autorización (`IAuthorizeData`) salvo la lista blanca explícita de rutas públicas (`/api/auth/csrf`, `/api/auth/login`, `/api/auth/activate`, `/api/auth/forgot-password`, `/api/auth/reset-password`, `/health/live`, `/health/ready`). |

### 4.2 Cobertura de reglas críticas por módulo

| Módulo / Requerimiento | Archivo(s) de prueba | Reglas críticas cubiertas |
|---|---|---|
| **Arquitectura y contratos (`RQNF-012`)** | `RQNF012_ArquitecturaTests.cs`, `SystemStatusServiceTests.cs` | Aislamiento entre capas, inyección de dependencias de los 23 contratos `I*AD`, resolución de servicios y autorización obligatoria por endpoint. |
| **Bitácora y auditoría (`RQNF-013`)** | `RQNF013_BitacoraAuditoriaTests.cs`, `routes.test.tsx` | Clasificación de eventos por categoría y entidad, resolución de actor, truncamiento seguro a 200 caracteres, validación de filtros y consulta en `/estado`. |
| **Seguridad, roles y permisos (`RQNF-014`, `RM-01`)** | `PermissionMatrixTests.cs`, `RQNF015_ValidacionesUsuarioTests.cs`, `PlantillaCorreoTests.cs` | Matriz completa de permisos por rol (`Administrador`, `Operaciones`, `Técnico`, `Facturación`, anónimo) sobre todos los endpoints, política de contraseñas y plantillas de correo. |
| **Validación de entrada (`RQNF-015`, `RM-02`)** | `RQNF015_ValidacionesClienteTests.cs`, `RQNF015_RegistroIntegracionTests.cs` | Validación de cédula física/jurídica, teléfono, correo, dirección, catálogos y bloqueo de persistencia ante datos inválidos. |
| **Manejo de errores (`RQNF-016`)** | `RQNF016_ErrorHandlingTests.cs`, `RQNF016_RegistrosInternosTests.cs`, `RQNF016_VerificacionLogTests.cs` | Respuestas `ProblemDetails` con `trackingId`, ocultamiento de trazas internas e integridad de logs estructurados. |
| **Órdenes, agenda y técnico (`RM-03` a `RM-06`)** | `EstadosOrdenTests.cs`, `DisponibilidadTecnicosCalculatorTests.cs`, `TecnicoEnCampoTests.cs`, `HtmlOrdenPdfGeneratorTests.cs`, `QuestPdfOrdenGeneratorTests.cs`, `agendaUtils.test.ts` | Ciclo de estados de la orden, detección de choques de horario, agenda propia del técnico, validación de firmas binarias de fotografías (`JPG`, `PNG`, `WEBP`) y exportación a PDF. |
| **Servicios, facturación y pagos (`RM-04`, `RM-07`, `RM-08`)** | `ReglasFacturacionTests.cs`, `ServicioYFacturaPdfTests.cs` | Consecutivo de facturas, cálculo de subtotales e IVA, vencimiento en zona horaria de Costa Rica, pagos parciales/totales, bloqueo de sobrepago y generación de PDF de factura. |
| **Administración y mantenimiento (`RM-10-01`, `RM-10-02`)** | `ImportacionClientesTests.cs`, `EstadoRegistroTests.cs`, `routes.test.tsx` | Generación y lectura de plantillas `.xlsx`, prevalidación por fila y campo, reporte de errores descargable, desactivación con motivo y protección de la cuenta propia del administrador. |
| **Navegación y flujos de interfaz** | `Codigo VSC/FrontEnd/src/routes.test.tsx` | Guardas de ruta por rol, formularios de clientes, servicios, órdenes, agenda, facturación, usuarios, importación desde Excel, cambio de estado y bitácora. |

---

## 5. Ejecución en integración continua (`.github/workflows/pruebas.yml`)

El flujo de trabajo `.github/workflows/pruebas.yml` se dispara automáticamente en cada `push` y `pull_request` hacia la rama `main`:

```yaml
name: Pruebas

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  backend:
    name: Backend (.NET 10)
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with:
          dotnet-version: 10.0.x
      - name: Compilar
        run: dotnet build "Codigo VSC/Backend/SGO.CADISA.Api.Tests/SGO.CADISA.Api.Tests.csproj" --configuration Release
      - name: Ejecutar pruebas
        run: dotnet test "Codigo VSC/Backend/SGO.CADISA.Api.Tests/SGO.CADISA.Api.Tests.csproj" --configuration Release --no-build --verbosity normal

  frontend:
    name: Frontend (React + TypeScript)
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: Codigo VSC/FrontEnd
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
          cache-dependency-path: Codigo VSC/FrontEnd/package-lock.json
      - name: Instalar dependencias
        run: npm ci
      - name: Revisar estilo (ESLint)
        run: npm run lint
      - name: Verificar tipos (TypeScript)
        run: npx tsc -b
      - name: Ejecutar pruebas (Vitest)
        run: npx vitest run
      - name: Compilar para producción
        run: npm run build
```

---

## 6. Comandos para reproducir la validación localmente

```powershell
# 1. Compilar y ejecutar las suites de pruebas del backend (.NET 10)
dotnet build "Codigo VSC/Backend/SGO.CADISA.Api.Tests/SGO.CADISA.Api.Tests.csproj" -c Release
dotnet build "Pruebas/SGO.CADISA.Application.Tests/SGO.CADISA.Application.Tests.csproj" -c Release
dotnet vstest "Codigo VSC/Backend/SGO.CADISA.Api.Tests/bin/Release/net10.0/SGO.CADISA.Api.Tests.dll" "Pruebas/SGO.CADISA.Application.Tests/bin/Release/net10.0/SGO.CADISA.Application.Tests.dll"

# 2. Ejecutar análisis estático, verificación de tipos, pruebas y compilación del frontend
npm --prefix "Codigo VSC/FrontEnd" run lint
npx --prefix "Codigo VSC/FrontEnd" tsc --noEmit
npx --prefix "Codigo VSC/FrontEnd" vitest run
npm --prefix "Codigo VSC/FrontEnd" run build
```
