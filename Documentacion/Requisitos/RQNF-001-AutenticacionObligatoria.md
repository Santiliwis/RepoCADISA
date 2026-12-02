# RQNF-001 — Autenticación obligatoria

Requisito: el sistema deberá exigir autenticación con correo y contraseña antes de acceder a funciones protegidas.
Tipo: seguridad.
Criterio: prueba de acceso anónimo a cada ruta protegida: 100 % rechazadas.

## 1. Cómo se cumple

| Capa | Mecanismo | Ubicación |
|---|---|---|
| API: política por defecto | `SetFallbackPolicy(RequireAuthenticatedUser())`: toda ruta sin una excepción explícita exige un usuario autenticado, aunque no declare política propia. | `SGO.CADISA.Api/Authorization/CadisaPolicies.cs` |
| API: políticas por módulo | Cada grupo de rutas declara su política (`AdministratorOnly`, `ClientManagement`, `OrderRead`, `BillingManagement`, `ReportsManagement`, etc.). La matriz por rol está en RQNF-003. | `*Endpoints.cs`, `RQNF-003-MatrizPermisos.md` |
| API: respuesta a anónimos | La cookie de sesión responde `401` en lugar de redirigir (`OnRedirectToLogin`) y `403` cuando el rol no alcanza (`OnRedirectToAccessDenied`). | `SGO.CADISA.Api/Program.cs` |
| Inicio de sesión | `POST /api/auth/login` exige correo **y** contraseña (`400` si falta alguno), verifica el hash (RQNF-002), rechaza cuentas inactivas (`403`) y registra `InicioSesion` / `AccesoRechazado` en la bitácora (RQNF-013). Tiene token CSRF y límite de intentos (`login`). | `SGO.CADISA.Api/AuthenticationEndpoints.cs` |
| Interfaz | Las rutas protegidas cargan la sesión con `requireSession()` y redirigen a `/iniciar-sesion` si no existe. Es una ayuda de navegación: la protección real está en la API. | `FrontEnd/src/routes.tsx` |

## 2. Rutas públicas (excepciones intencionales)

Solo estas rutas admiten anónimos, porque se usan antes de tener sesión o para monitoreo:

| Ruta | Motivo |
|---|---|
| `GET /api/auth/csrf` | Obtener el token CSRF antes de iniciar sesión. |
| `POST /api/auth/login` | Iniciar sesión. |
| `POST /api/auth/activate` | Activar la cuenta con el enlace del correo (RM-01-02). |
| `POST /api/auth/forgot-password` y `POST /api/auth/reset-password` | Recuperar la contraseña (RM-01-04), con token de un solo uso (RQNF-004). |
| `GET /health/live` y `GET /health/ready` | Monitoreo de disponibilidad (RQNF-009). No devuelven datos del negocio. |
| `GET /openapi/v1.json` | Solo en ambiente `Development`; no se registra en otros ambientes. |

La lista vive en `RQNF012ArquitecturaTests.EndpointsPublicosPermitidos`. Agregar una ruta pública exige cambiar esa lista, lo que queda visible en la revisión del PR.

## 3. Pruebas automatizadas

| Suite | Prueba | Qué verifica |
|---|---|---|
| `RQNF001_AutenticacionObligatoriaTests.cs` | `TodaRutaProtegidaRechazaSolicitudesAnonimas` | Recorre **todas** las rutas registradas en la API (no una lista escrita a mano), quita las públicas y envía cada una sin sesión: todas deben responder `401`. Una ruta nueva queda cubierta sin tocar la prueba. |
| `RQNF001_AutenticacionObligatoriaTests.cs` | `LaPruebaCubreLasRutasDeTodosLosModulos` | El recorrido incluye rutas de usuarios, clientes, servicios, órdenes, agenda, empleados, facturación, reportes y administración. |
| `RQNF012_ArquitecturaTests.cs` | `TodosLosEndpointsRequierenAutorizacionOEstanEnListaPublicaExplicita` | Cada ruta no pública declara una política y ninguna tiene `AllowAnonymous`. |
| `PermissionMatrixTests.cs` | `SolicitudesAnonimasRecibenRechazo` y `EndpointsPublicosNoRequierenAutenticacion` | Matriz por rol de RQNF-003: anónimos rechazados y rutas públicas accesibles. |
| `FrontEnd/src/routes.test.tsx` | Pruebas de inicio de sesión | Pantalla de inicio de sesión y menú de sesión. |

## 4. Evidencia de ejecución

1 de diciembre de 2026, sobre `main` (`2458ff6`) más estas pruebas:

- La API registra 66 rutas; 7 son públicas y las **59 solicitudes anónimas restantes respondieron `401`** (100 % rechazadas).
- `dotnet test` con filtro `RQNF001|RQNF002|RQNF012`: **56 de 56 aprobadas**.

## 5. Cómo reproducir

Desde `Codigo VSC/Backend`:

    dotnet test .\SGO.CADISA.Api.Tests\SGO.CADISA.Api.Tests.csproj --configuration Release --filter "FullyQualifiedName~RQNF001"

Resultado esperado: 2 pruebas correctas y 0 errores. Si alguna ruta deja de exigir sesión, el mensaje de error lista el método, la ruta y el código que respondió.
