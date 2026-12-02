# RQNF-017 — Expiración de sesión e invalidación de tokens de recuperación

> **Equivalencia:** este requisito es el **RQNF-004** del documento de requerimientos (`G03_SC603_L_Requerimientos`). Se implementó con el código RQNF-017, que se conserva en los nombres de las pruebas (`RQNF017_*`) y del reporte `Reporte-RQNF-017-Validacion.md`. Para la trazabilidad, RQNF-004 y RQNF-017 son el mismo requisito.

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
- Se valida la expiración de sesión a los 15 minutos
- Se valida que tokens no se puedan reutilizar
- Se valida que tokens caducados se rechacen

## Auditoria (RQNF-013)

Eventos que el código registra en `BitacoraSeguridad` para este requisito:

| Evento | Cuándo | Detalles |
|---|---|---|
| `SolicitudResetContrasena` | Se solicita un enlace de recuperación | UsuarioID |
| `ResetContrasenaFracaso` | El token no existe, ya se usó o venció | UsuarioID, si el token existe |
| `ResetContrasenaExitoso` | La contraseña se restableció con un token válido | UsuarioID |

La expiración de la sesión por inactividad no genera un evento: la cookie vencida deja de ser válida y la API responde `401`, y en la interfaz se vuelve a iniciar sesión. El cierre voluntario sí queda como `CierreSesion`.
