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

## Roles sin operaciones asignadas (por diseño actual)

Los roles Técnico, Gerente y Facturación existen en el sistema (CadisaRoles)
pero no tienen operaciones asignadas porque los módulos que las consumirán
aún no están implementados. La política por defecto es denegar.

## Políticas declaradas

- Cadisa.AdministratorOnly → Administrador.
- Cadisa.ClientManagement  → Administrador, Operaciones.
- La política de respaldo exige un usuario autenticado en todo endpoint sin excepción explícita.

## Endpoints públicos

Estas rutas son excepciones intencionales y no forman parte del conjunto protegido:

- `GET /api/auth/csrf`, `POST /api/auth/login` y `POST /api/auth/activate`.
- `GET /health/live` y `GET /health/ready`.
- `GET /openapi/v1.json`, solo en Development.

Las pruebas verifican que los endpoints públicos no respondan `401` o `403` por falta de autenticación.

## Evidencia de ejecución

Comando desde `Codigo VSC/Backend`: `dotnet test ".\SGO.CADISA.Api.Tests\SGO.CADISA.Api.Tests.csproj" --configuration Release --filter "FullyQualifiedName~PermissionMatrixTests"`

Resultado esperado: 56 pruebas aprobadas: 51 casos de matriz protegida y 5 casos de endpoints públicos.

Las pruebas están en `SGO.CADISA.Api.Tests/PermissionMatrixTests.cs`. Cada fila
protegida se valida en 3 direcciones: (1) roles no autorizados deben recibir
401/403, (2) roles autorizados NO deben recibir 401/403, (3) anónimos deben
recibir 401/403.

## Cómo reproducir esta evidencia

1. Abrir la solución SGO.CADISA.slnx en Visual Studio.
2. Abrir la terminal integrada (View > Terminal).
3. Ejecutar el comando de la sección anterior desde `Codigo VSC/Backend`.
4. Resultado esperado: 56 pruebas correctas y 0 errores.
