# RQNF-003 — Matriz de permisos

Leyenda: ✅ autorizado · ❌ rechazo esperado (401 anónimo / 403 autenticado).

## Matriz ejecutable

| Operación                              | Administrador | Operaciones | Técnico | Gerente | Facturación | Anónimo |
|----------------------------------------|:-------------:|:-----------:|:-------:|:-------:|:-----------:|:-------:|
| GET  /api/auth/me                      | ✅            | ✅          | ✅      | ✅      | ✅          | ❌      |
| POST /api/auth/logout                  | ✅            | ✅          | ✅      | ✅      | ✅          | ❌      |
| GET  /api/usuarios/obtener-usuario     | ✅ (self)     | ✅ (self)   | ✅ (self) | ✅ (self) | ✅ (self) | ❌    |
| PUT  /api/usuarios/cambiar-contraseña  | ✅ (self)     | ✅ (self)   | ✅ (self) | ✅ (self) | ✅ (self) | ❌    |
| GET  /api/users                        | ✅            | ❌          | ❌      | ❌      | ❌          | ❌      |
| POST /api/users                        | ✅            | ❌          | ❌      | ❌      | ❌          | ❌      |
| PUT  /api/users/{id}/role              | ✅            | ❌          | ❌      | ❌      | ❌          | ❌      |
| POST /api/users/{id}/activation        | ✅            | ❌          | ❌      | ❌      | ❌          | ❌      |
| POST /api/clientes                     | ✅            | ❌          | ❌      | ❌      | ❌          | ❌      |
| PUT  /api/clientes/{id}                | ✅            | ❌          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/clientes/buscar              | ✅            | ✅          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/clientes/{id}                | ✅            | ✅          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/catalogos/provincias         | ✅            | ✅          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/catalogos/cantones           | ✅            | ✅          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/catalogos/distritos          | ✅            | ✅          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/catalogos/tipos-pago         | ✅            | ✅          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/system/status                | ✅            | ❌          | ❌      | ❌      | ❌          | ❌      |
| GET  /api/facturacion/facturas         | ✅            | ❌          | ❌      | ❌      | ✅          | ❌      |
| GET  /api/facturacion/facturas/{id}    | ✅            | ❌          | ❌      | ❌      | ✅          | ❌      |
| GET  /api/facturacion/estado-cuenta/{id} | ✅          | ❌          | ❌      | ❌      | ✅          | ❌      |
| GET  /api/facturacion/ordenes-por-facturar | ✅        | ❌          | ❌      | ❌      | ✅          | ❌      |
| POST /api/facturacion/ordenes/{id}/factura | ✅        | ❌          | ❌      | ❌      | ✅          | ❌      |
| POST /api/facturacion/facturas/{id}/pagos | ✅         | ❌          | ❌      | ❌      | ✅          | ❌      |

Las rutas de órdenes, servicios, agenda y empleados están en `PermissionMatrixTests.cs`, que es la fuente actualizada de esta matriz.

## Roles sin operaciones asignadas (por diseño actual)

El rol Gerente existe en el sistema (CadisaRoles) pero no tiene operaciones
asignadas porque sus módulos aún no están implementados. La política por
defecto es denegar. Técnico (Sprint 2 y 3) y Facturación (Sprint 3) ya tienen
sus operaciones.

## Políticas declaradas

- Cadisa.AdministratorOnly → Administrador.
- Cadisa.ClientManagement  → Administrador, Operaciones.
- Cadisa.ServiceManagement → Administrador, Operaciones.
- Cadisa.OrderRead         → Administrador, Operaciones, Técnico.
- Cadisa.OrderManagement   → Administrador, Operaciones.
- Cadisa.TechnicianOnly    → Técnico.
- Cadisa.BillingManagement → Administrador, Facturación (RM-07 y RM-08). Ninguna ruta de facturación queda dentro de `/api/ordenes`, que admite al Técnico; una prueba lo comprueba.
- La política de respaldo exige un usuario autenticado en todo endpoint sin excepción explícita.

## Endpoints públicos

Estas rutas son excepciones intencionales y no forman parte del conjunto protegido:

- `GET /api/auth/csrf`, `POST /api/auth/login` y `POST /api/auth/activate`.
- `GET /health/live` y `GET /health/ready`.
- `GET /openapi/v1.json`, solo en Development.

Las pruebas verifican que los endpoints públicos no respondan `401` o `403` por falta de autenticación.

## Evidencia de ejecución

Comando desde `Codigo VSC/Backend`: `dotnet test ".\SGO.CADISA.Api.Tests\SGO.CADISA.Api.Tests.csproj" --configuration Release --filter "FullyQualifiedName~PermissionMatrixTests"`

Resultado esperado (11 de noviembre de 2026): 122 pruebas aprobadas.

Las pruebas están en `SGO.CADISA.Api.Tests/PermissionMatrixTests.cs`. Cada fila
protegida se valida en 3 direcciones: (1) roles no autorizados deben recibir
401/403, (2) roles autorizados NO deben recibir 401/403, (3) anónimos deben
recibir 401/403.

## Cómo reproducir esta evidencia

1. Abrir la solución SGO.CADISA.slnx en Visual Studio.
2. Abrir la terminal integrada (View > Terminal).
3. Ejecutar el comando de la sección anterior desde `Codigo VSC/Backend`.
4. Resultado esperado: 122 pruebas correctas y 0 errores.
