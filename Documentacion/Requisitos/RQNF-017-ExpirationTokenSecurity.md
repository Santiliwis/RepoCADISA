# RQNF-017 — Expiración de sesión e invalidación de tokens de recuperación

## Descripción

La sesión deberá expirar después de **15 minutos de inactividad**. Los tokens de recuperación de contraseña serán de **un solo uso** y tendrán **vencimiento** (30 minutos después de su creación).

## Tipo de requerimiento

Seguridad

## Criterio de validación

Pruebas temporizadas de expiración de sesión y reutilización de token. Las pruebas deben validar:

1. **Expiración de sesión**: Una sesión inactiva se cierra después de 15 minutos.
2. **Un solo uso de tokens**: Un token de recuperación solo se puede usar una vez.
3. **Vencimiento de tokens**: Un token caducado no se puede usar.
4. **Rechazo de reutilización**: Si se intenta reutilizar un token ya usado, el servidor lo rechaza.

## Implementación

### 1. Expiración de sesión (15 minutos de inactividad)

**Ubicación**: `SGO.CADISA.Api/Program.cs`

La cookie de sesión se configura con:
```csharp
options.ExpireTimeSpan = TimeSpan.FromMinutes(15);
options.SlidingExpiration = true;
```

- `ExpireTimeSpan`: Define que la sesión expira 15 minutos después de su creación o renovación.
- `SlidingExpiration = true`: Renueva automáticamente la expiración en cada solicitud válida (inactividad).

**Validación en OnValidatePrincipal**: Se verifica que el usuario siga siendo activo antes de renovar la sesión.

### 2. Tokens de recuperación de un solo uso y con vencimiento

**Ubicación**: `SGO.CADISA.Infrastructure/Persistence/SecurityEntities.cs`

Entidad `PasswordReset`:
```csharp
public sealed class PasswordReset
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public required string TokenHash { get; set; }
    public DateTime ExpiresAtUtc { get; set; }
    public DateTime? UsedAtUtc { get; set; }  // null = no usado; not null = ya usado
}
```

**Validación en AuthenticationEndpoints.cs**:
- Se crea con `ExpiresAtUtc = now.AddMinutes(30)`.
- Antes de usar, se valida: `reset.UsedAtUtc is not null` (ya usado) → rechazar.
- Antes de usar, se valida: `reset.ExpiresAtUtc <= now` (expirado) → rechazar.
- Después de usar, se marca: `setProperty(r => r.UsedAtUtc, now)`.

### 3. Invalidación de tokens anteriores

Cuando se solicita un reset de contraseña (forgot-password):
```csharp
await db.PasswordResets
    .Where(r => r.UserId == user.Id && r.UsedAtUtc == null)
    .ExecuteUpdateAsync(setters => setters.SetProperty(r => r.UsedAtUtc, now), cancellationToken);
```

Esto marca todos los tokens anteriores no utilizados como usados (inválidos).

## Archivos de prueba

- `SGO.CADISA.Api.Tests/RQNF017_SessionExpirationTests.cs` — Pruebas temporizadas de expiración de sesión
- `SGO.CADISA.Api.Tests/RQNF017_TokenSecurityTests.cs` — Pruebas de tokens de un solo uso y vencimiento

## Cómo reproducir

```bash
dotnet test --filter "RQNF017"
```

Resultado esperado:
- Todas las pruebas pasan
- Se validar expiración de sesión a los 15 minutos
- Se valida que tokens no se puedan reutilizar
- Se valida que tokens caducados se rechacen

## Auditoria (RQNF-013)

Eventos registrados en `BitacoraSeguridad`:

| Evento | Cuando | Detalles |
|---|---|---|
| `SesionExpirada` | Sesión inactiva por más de 15 minutos | IP de origen |
| `TokenRecuperacionYaUtilizado` | Se intenta reutilizar un token de reset | UsuarioID (si aplica) |
| `TokenRecuperacionVencido` | Se intenta usar un token expirado | UsuarioID (si aplica) |

