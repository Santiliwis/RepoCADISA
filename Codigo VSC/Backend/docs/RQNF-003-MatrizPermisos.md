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

## Evidencia de ejecución

Comando: dotnet test

Resultado:
  Resumen de pruebas: total: 51; con errores: 0; correcto: 51; omitido: 0.

Las pruebas están en SGO.CADISA.Api.Tests/PermissionMatrixTests.cs. Cada
fila se valida en 3 direcciones: (1) roles no autorizados deben recibir
401/403, (2) roles autorizados NO deben recibir 401/403, (3) anónimos
deben recibir 401/403.

## Cómo reproducir esta evidencia

1. Abrir la solución SGO.CADISA.slnx en Visual Studio.
2. Abrir la terminal integrada (View > Terminal).
3. Ejecutar: dotnet test
4. Resultado esperado: Resumen de pruebas: total: 51; con errores: 0; correcto: 51
