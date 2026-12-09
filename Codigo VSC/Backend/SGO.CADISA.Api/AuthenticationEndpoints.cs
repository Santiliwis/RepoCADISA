using System.Globalization;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Application.LogicaNegocio.Clientes.Validaciones;
using SGO.CADISA.Infrastructure.Persistence;
using SGO.CADISA.Infrastructure.Servicios;

namespace SGO.CADISA.Api;

public static class AuthenticationEndpoints
{
    private static readonly string[] AllowedRoles = CadisaRoles.All;

    private static readonly Action<ILogger, Exception?> LogFalloEnvioRecuperacion =
        LoggerMessage.Define(
            LogLevel.Error,
            new EventId(1, nameof(AuthenticationEndpoints)),
            "No se pudo enviar el correo de recuperación de contraseña.");

    private static readonly Action<ILogger, Exception?> LogFalloEnvioActivacion =
        LoggerMessage.Define(
            LogLevel.Error,
            new EventId(2, nameof(AuthenticationEndpoints)),
            "No se pudo enviar el correo de activación de cuenta.");

    public static IEndpointRouteBuilder MapAuthenticationEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var auth = endpoints.MapGroup("/api/auth").WithTags("Acceso");
        auth.MapGet("/csrf", (HttpContext http, IAntiforgery antiforgery) =>
            Results.Ok(new { token = antiforgery.GetAndStoreTokens(http).RequestToken }))
            .AllowAnonymous();
        auth.MapPost("/login", LoginAsync).RequireRateLimiting("login").AllowAnonymous();
        auth.MapPost("/activate", ActivateAsync).AllowAnonymous();
        auth.MapPost("/forgot-password", ForgotPasswordAsync).RequireRateLimiting("password-reset").AllowAnonymous();
        auth.MapPost("/reset-password", ResetPasswordAsync).RequireRateLimiting("password-reset").AllowAnonymous();
        auth.MapPost("/logout", LogoutAsync).RequireAuthorization();
        auth.MapGet("/me", (ClaimsPrincipal principal) => Results.Ok(ToSession(principal)))
            .RequireAuthorization();

        var users = endpoints.MapGroup("/api/users").WithTags("Usuarios")
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);
        users.MapGet("", ListUsersAsync);
        users.MapGet("/{id:int}", GetUserDetailAsync);
        users.MapPost("", CreateUserAsync);
        users.MapPut("/{id:int}", UpdateUserAsync);
        users.MapPut("/{id:int}/role", AssignRoleAsync);
        users.MapPost("/{id:int}/activation", RenewActivationAsync);
        return endpoints;
    }

    public static ClaimsPrincipal CreatePrincipal(SecurityUser user)
    {
        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, user.Id.ToString(CultureInfo.InvariantCulture)),
            new Claim(ClaimTypes.Name, user.Name),
            new Claim(ClaimTypes.Email, user.Email),
            new Claim(ClaimTypes.Role, user.Role.Name)
        };
        return new ClaimsPrincipal(new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme));
    }

    private static object ToSession(ClaimsPrincipal principal) => new
    {
        id = int.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!, CultureInfo.InvariantCulture),
        name = principal.Identity?.Name,
        email = principal.FindFirstValue(ClaimTypes.Email),
        role = principal.FindFirstValue(ClaimTypes.Role)
    };

    private static async Task<IResult> LoginAsync(
        LoginRequest request, HttpContext http, IAntiforgery antiforgery,
        CadisaDbContext db, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http))
        {
            return Results.BadRequest();
        }

        var emailIngresado = request.Email?.Trim();
        if (string.IsNullOrWhiteSpace(emailIngresado) || string.IsNullOrEmpty(request.Password))
        {
            return Results.BadRequest(new { message = "Ingrese correo y contraseña." });
        }

        var normalizedEmail = emailIngresado.ToUpperInvariant();
        var user = await db.Users.Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.NormalizedEmail == normalizedEmail, cancellationToken);
        var validPassword = user is not null && user.PasswordHash is not null &&
            new PasswordHasher<SecurityUser>().VerifyHashedPassword(user, user.PasswordHash, request.Password)
                != PasswordVerificationResult.Failed;
        var active = await IsActiveAsync(db, user, cancellationToken);
        db.SecurityAudits.Add(new SecurityAudit
        {
            UserId = user?.Id,
            AttemptedEmail = emailIngresado,
            Event = validPassword && active ? "InicioSesion" : "AccesoRechazado",
            Detail = DetalleAcceso(http, validPassword && active ? null
                : user is null ? "Usuario no existe"
                : !validPassword ? "Contraseña incorrecta"
                : "Cuenta no activa")
        });
        await db.SaveChangesAsync(cancellationToken);
        if (!validPassword || user is null)
        {
            return Results.Unauthorized();
        }

        if (!active)
        {
            return Results.Problem("Cuenta inactiva. Contacte al administrador.", statusCode: 403);
        }

        await http.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, CreatePrincipal(user),
            new AuthenticationProperties { IsPersistent = false, ExpiresUtc = DateTimeOffset.UtcNow.AddMinutes(15) });
        return Results.Ok(ToSession(CreatePrincipal(user)));
    }

    // RQNF-013: valores relevantes de un acceso (IP de origen y motivo de rechazo, si aplica).
    private static string DetalleAcceso(HttpContext http, string? motivo)
    {
        var detalle = $"IP={http.Connection.RemoteIpAddress?.ToString() ?? "desconocida"}";
        return motivo is null ? detalle : $"{detalle};Motivo={motivo}";
    }

    private static async Task<IResult> LogoutAsync(
        HttpContext http, IAntiforgery antiforgery, CadisaDbContext db, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http))
        {
            return Results.BadRequest();
        }

        // RQNF-013: el cierre de sesión también queda en la bitácora de accesos.
        if (int.TryParse(http.User.FindFirstValue(ClaimTypes.NameIdentifier), out var usuarioId))
        {
            db.SecurityAudits.Add(new SecurityAudit { UserId = usuarioId, ActorUserId = usuarioId, Event = "CierreSesion", Detail = DetalleAcceso(http, null) });
            await db.SaveChangesAsync(cancellationToken);
        }

        await http.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return Results.NoContent();
    }

    private static async Task<IResult> ActivateAsync(
        ActivateRequest request, HttpContext http, IAntiforgery antiforgery,
        CadisaDbContext db, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http))
        {
            return Results.BadRequest();
        }

        var errores = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (!ValidacionesUsuario.EsTokenValido(request.Token))
        {
            errores["token"] = "El código de activación no es válido.";
        }

        if (!ValidacionesUsuario.EsPasswordValido(request.Password))
        {
            errores["password"] = $"La contraseña debe tener al menos {ValidacionesUsuario.LongitudMinPassword} caracteres, con mayúscula, minúscula y número.";
        }

        if (errores.Count > 0)
        {
            return Results.BadRequest(new
            {
                mensaje = "Revise los datos indicados antes de continuar.",
                errores
            });
        }

        var hash = HashToken(request.Token!);
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var activation = await db.Activations.FirstOrDefaultAsync(a => a.TokenHash == hash,
            cancellationToken);
        if (activation is null || activation.UsedAtUtc is not null || activation.ExpiresAtUtc <= DateTime.UtcNow)
        {
            return Results.BadRequest(new { mensaje = "El enlace de activación no es válido o venció." });
        }

        var updated = await db.Activations.Where(a => a.Id == activation.Id && a.UsedAtUtc == null)
            .ExecuteUpdateAsync(setters => setters.SetProperty(a => a.UsedAtUtc, DateTime.UtcNow),
                cancellationToken);
        if (updated != 1)
        {
            return Results.Conflict();
        }

        var user = await db.Users.FindAsync([activation.UserId], cancellationToken);
        var activeId = await StateIdAsync(db, "Activo", cancellationToken);
        if (user is null || activeId is null)
        {
            return Results.Problem(statusCode: 500);
        }

        user.PasswordHash = new PasswordHasher<SecurityUser>().HashPassword(user, request.Password!);
        user.StateId = activeId.Value;
        db.SecurityAudits.Add(new SecurityAudit { UserId = user.Id, Event = "CuentaActivada" });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return Results.NoContent();
    }

    private static async Task<IResult> ForgotPasswordAsync(
        ForgotPasswordRequest request, HttpContext http, IAntiforgery antiforgery,
        CadisaDbContext db, IEmailService emailService, IConfiguration configuration,
        ILogger<Program> logger, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http))
        {
            return Results.BadRequest();
        }

        var emailIngresado = request.Email?.Trim();
        if (!ValidacionesUsuario.EsCorreoValido(emailIngresado))
        {
            return Results.BadRequest(new
            {
                mensaje = "Revise los datos indicados antes de continuar.",
                errores = new Dictionary<string, string> { ["correo"] = "Ingrese un correo válido, por ejemplo nombre@dominio.com." }
            });
        }

        const string mensajeGenerico = "Si el correo está registrado, recibirá instrucciones para restablecer su contraseña.";
        var normalizedEmail = emailIngresado!.ToUpperInvariant();
        var user = await db.Users.FirstOrDefaultAsync(u => u.NormalizedEmail == normalizedEmail, cancellationToken);
        var active = await IsActiveAsync(db, user, cancellationToken);

        if (user is not null && active)
        {
            var now = DateTime.UtcNow;
            var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
            await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
            await db.PasswordResets.Where(r => r.UserId == user.Id && r.UsedAtUtc == null)
                .ExecuteUpdateAsync(setters => setters.SetProperty(r => r.UsedAtUtc, now), cancellationToken);
            db.PasswordResets.Add(new PasswordReset
            {
                UserId = user.Id,
                TokenHash = HashToken(token),
                ExpiresAtUtc = now.AddMinutes(30)
            });
            db.SecurityAudits.Add(new SecurityAudit { UserId = user.Id, Event = "SolicitudResetContrasena" });
            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);

            var frontendOrigin = configuration["Frontend:Origin"] ?? "http://localhost:5173";
            var enlace = $"{frontendOrigin}/restablecer-contrasena?token={token}";
            try
            {
                await emailService.EnviarAsync(user.Email, "Recuperación de contraseña - CADISA",
                    PlantillaCorreo.Crear(
                        titulo: "Restablezca su contraseña",
                        nombre: user.Name,
                        mensaje: "Recibimos una solicitud para restablecer la contraseña de su cuenta en el Sistema de Gestión Operativa de CADISA. Para crear una nueva, presione el botón.",
                        textoBoton: "Crear nueva contraseña",
                        enlace: enlace,
                        codigo: token,
                        vigencia: "El enlace y el código vencen en 30 minutos y solo se pueden usar una vez.",
                        notaFinal: "Si usted no solicitó este cambio, ignore este correo: su contraseña actual sigue siendo válida."),
                    cancellationToken);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                // No se debe filtrar al cliente si el envío falla; el token ya quedó guardado y sigue siendo válido.
                LogFalloEnvioRecuperacion(logger, ex);
            }
        }
        else
        {
            db.SecurityAudits.Add(new SecurityAudit { AttemptedEmail = emailIngresado, Event = "SolicitudResetContrasenaRechazada" });
            await db.SaveChangesAsync(cancellationToken);
        }

        return Results.Ok(new { mensaje = mensajeGenerico });
    }

    private static async Task<IResult> ResetPasswordAsync(
        ResetPasswordRequest request, HttpContext http, IAntiforgery antiforgery,
        CadisaDbContext db, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http))
        {
            return Results.BadRequest();
        }

        var errores = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (!ValidacionesUsuario.EsTokenValido(request.Token))
        {
            errores["token"] = "El enlace de recuperación no es válido.";
        }

        if (!ValidacionesUsuario.EsPasswordValido(request.Password))
        {
            errores["password"] = $"La contraseña debe tener al menos {ValidacionesUsuario.LongitudMinPassword} caracteres, con mayúscula, minúscula y número.";
        }

        if (errores.Count > 0)
        {
            return Results.BadRequest(new
            {
                mensaje = "Revise los datos indicados antes de continuar.",
                errores
            });
        }

        var hash = HashToken(request.Token!);
        var now = DateTime.UtcNow;
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var reset = await db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash, cancellationToken);
        if (reset is null || reset.UsedAtUtc is not null || reset.ExpiresAtUtc <= now)
        {
            db.SecurityAudits.Add(new SecurityAudit { UserId = reset?.UserId, Event = "ResetContrasenaFracaso" });
            await db.SaveChangesAsync(cancellationToken);
            return Results.BadRequest(new { mensaje = "El enlace de recuperación no es válido o venció. Solicite uno nuevo." });
        }

        var updated = await db.PasswordResets.Where(r => r.Id == reset.Id && r.UsedAtUtc == null)
            .ExecuteUpdateAsync(setters => setters.SetProperty(r => r.UsedAtUtc, now), cancellationToken);
        if (updated != 1)
        {
            return Results.Conflict();
        }

        await db.PasswordResets.Where(r => r.UserId == reset.UserId && r.Id != reset.Id && r.UsedAtUtc == null)
            .ExecuteUpdateAsync(setters => setters.SetProperty(r => r.UsedAtUtc, now), cancellationToken);

        var user = await db.Users.FindAsync([reset.UserId], cancellationToken);
        if (user is null)
        {
            return Results.Problem(statusCode: 500);
        }

        user.PasswordHash = new PasswordHasher<SecurityUser>().HashPassword(user, request.Password!);
        db.SecurityAudits.Add(new SecurityAudit { UserId = user.Id, Event = "ResetContrasenaExitoso" });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return Results.NoContent();
    }

    private static async Task<IResult> ListUsersAsync(CadisaDbContext db, CancellationToken cancellationToken)
    {
        var users = await db.Users.AsNoTracking().Include(u => u.Role).Include(u => u.State)
            .OrderBy(u => u.Name)
            .Select(u => new UserSummary(u.Id, u.Name, u.Email, u.Role.Name, u.State.NombreEstado))
            .ToListAsync(cancellationToken);
        return Results.Ok(users);
    }

    private static async Task<Persona?> BuscarPersonaDeUsuarioAsync(
        CadisaDbContext db, SecurityUser user, bool soloLectura, CancellationToken ct)
    {
        if (user.EmployeeId.HasValue)
        {
            var cedulaEmpleado = await db.Empleados.AsNoTracking()
                .Where(e => e.EmpleadoId == user.EmployeeId.Value)
                .Select(e => e.Cedula)
                .FirstOrDefaultAsync(ct);

            if (!string.IsNullOrWhiteSpace(cedulaEmpleado))
            {
                var consulta = soloLectura ? db.Personas.AsNoTracking() : db.Personas.AsQueryable();
                return await consulta.FirstOrDefaultAsync(p => p.Cedula == cedulaEmpleado, ct);
            }
        }

        var cedulasPorCorreo = await (
                from p in db.Personas.AsNoTracking()
                join c in db.Correos.AsNoTracking() on p.CorreoID equals (int?)c.CorreoId
                where c.Email == user.Email
                select p.Cedula)
            .Take(2)
            .ToListAsync(ct);

        if (cedulasPorCorreo.Count == 1)
        {
            var consulta = soloLectura ? db.Personas.AsNoTracking() : db.Personas.AsQueryable();
            return await consulta.FirstOrDefaultAsync(p => p.Cedula == cedulasPorCorreo[0], ct);
        }

        return null;
    }

    private static (string Nombre, string Apellido1, string Apellido2) SepararNombreCompleto(string fullName)
    {
        var partes = fullName.Split(' ', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        return partes.Length switch
        {
            0 => (string.Empty, string.Empty, string.Empty),
            1 => (partes[0], string.Empty, string.Empty),
            2 => (partes[0], partes[1], string.Empty),
            _ => (string.Join(' ', partes[..^2]), partes[^2], partes[^1])
        };
    }

    private static async Task<IResult> GetUserDetailAsync(
        int id, CadisaDbContext db, CancellationToken cancellationToken)
    {
        var user = await db.Users.AsNoTracking().Include(u => u.Role).Include(u => u.State)
            .FirstOrDefaultAsync(u => u.Id == id, cancellationToken);
        if (user is null) return Results.NotFound();

        var persona = await BuscarPersonaDeUsuarioAsync(db, user, soloLectura: true, cancellationToken);
        var (nombre, apellido1, apellido2) = persona is not null
            ? (persona.Nombre, persona.Apellido1, persona.Apellido2)
            : SepararNombreCompleto(user.Name);

        return Results.Ok(new UserDetail(
            user.Id,
            user.Name,
            user.Email,
            user.Role.Name,
            user.State.NombreEstado,
            persona?.Cedula ?? string.Empty,
            nombre,
            apellido1,
            apellido2,
            persona is not null));
    }

    private static async Task<IResult> UpdateUserAsync(
        int id, UpdateUserRequest request, HttpContext http, IAntiforgery antiforgery,
        CadisaDbContext db, ClaimsPrincipal principal, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http)) return Results.BadRequest();

        var cedula = request.Cedula?.Trim() ?? string.Empty;
        var nombre = request.Nombre?.Trim() ?? string.Empty;
        var apellido1 = request.Apellido1?.Trim() ?? string.Empty;
        var apellido2 = request.Apellido2?.Trim() ?? string.Empty;
        var email = request.Email?.Trim() ?? string.Empty;
        var fullName = string.Join(' ', new[] { nombre, apellido1, apellido2 }.Where(p => !string.IsNullOrWhiteSpace(p)));

        var errores = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (cedula.Length > 30) errores["cedula"] = "La cédula no puede superar 30 caracteres.";
        if (string.IsNullOrWhiteSpace(nombre) || nombre.Length > 100) errores["nombre"] = "Ingrese un nombre válido.";
        if (string.IsNullOrWhiteSpace(apellido1) || apellido1.Length > 100) errores["apellido1"] = "Ingrese el primer apellido.";
        if (apellido2.Length > 100) errores["apellido2"] = "El segundo apellido no puede superar 100 caracteres.";
        if (!ValidacionesUsuario.EsNombreValido(fullName)) errores["nombre"] = "El nombre completo excede la longitud permitida.";
        if (!ValidacionesUsuario.EsCorreoValido(email)) errores["email"] = "Ingrese un correo válido.";
        if (!ValidacionesUsuario.EsRolValido(request.Role, AllowedRoles)) errores["role"] = "Seleccione un rol válido.";
        if (errores.Count > 0) return Results.BadRequest(new { mensaje = "Revise los datos.", errores });

        var user = await db.Users.Include(u => u.Role).Include(u => u.State)
            .FirstOrDefaultAsync(u => u.Id == id, cancellationToken);
        if (user is null) return Results.NotFound();

        var normalizedEmail = email.ToUpperInvariant();
        if (await db.Users.AnyAsync(u => u.Id != id && u.NormalizedEmail == normalizedEmail, cancellationToken))
            return Results.Conflict(new { mensaje = "Ese correo ya está registrado en otra cuenta." });

        var role = await db.Roles.FirstOrDefaultAsync(r => r.Name == request.Role, cancellationToken);
        if (role is null) return Results.BadRequest(new { mensaje = "Rol inválido." });

        var activeId = await StateIdAsync(db, "Activo", cancellationToken);
        if (user.RoleId != role.Id &&
            user.Role.Name == CadisaRoles.Administrador &&
            role.Name != CadisaRoles.Administrador &&
            !await db.Users.AnyAsync(u => u.Id != id && u.Role.Name == CadisaRoles.Administrador &&
                u.StateId == activeId, cancellationToken))
        {
            return Results.Conflict(new { mensaje = "Debe quedar al menos un administrador activo." });
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        try
        {
            var persona = await BuscarPersonaDeUsuarioAsync(db, user, soloLectura: false, cancellationToken);
            if (persona is not null)
            {
                persona.Nombre = nombre;
                persona.Apellido1 = apellido1;
                persona.Apellido2 = apellido2;

                var correo = await db.Correos.FirstOrDefaultAsync(c => c.Email == email, cancellationToken);
                if (correo is null)
                {
                    correo = new Correo { Email = email, TipoCorreo = "Personal" };
                    db.Correos.Add(correo);
                    await db.SaveChangesAsync(cancellationToken);
                }
                persona.CorreoID = correo.CorreoId;
            }
            else if (!string.IsNullOrWhiteSpace(cedula))
            {
                persona = await AsegurarPersonaAsync(db, cedula, nombre, apellido1, apellido2, email, cancellationToken);
            }

            if (role.Name == CadisaRoles.Tecnico && user.EmployeeId is null)
            {
                if (persona is null)
                    throw new InvalidOperationException("Ingrese la cédula para vincular al usuario como técnico.");

                var estadoEmpleado = await ObtenerEstadoEmpleadoActivoAsync(db, cancellationToken)
                    ?? throw new InvalidOperationException("Falta configurar un estado Activo único de empleados.");
                var employeeId = await AsegurarEmpleadoAsync(db, persona.Cedula, estadoEmpleado, cancellationToken);
                if (await db.Users.AnyAsync(u => u.Id != id && u.EmployeeId == employeeId, cancellationToken))
                    throw new InvalidOperationException("El empleado ya está vinculado a otro usuario.");
                user.EmployeeId = employeeId;
            }

            user.Name = fullName;
            user.Email = email;
            user.RoleId = role.Id;

            db.SecurityAudits.Add(new SecurityAudit
            {
                UserId = user.Id,
                ActorUserId = int.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!, CultureInfo.InvariantCulture),
                Event = "UsuarioActualizado",
                Detail = $"Entidad=Usuario;Correo={email};Rol={role.Name}"
            });

            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }
        catch (InvalidOperationException ex)
        {
            return Results.Conflict(new { mensaje = ex.Message });
        }
        catch (DbUpdateException)
        {
            return Results.Conflict(new { mensaje = "No se pudo actualizar el usuario; verifique los datos y relaciones." });
        }

        return Results.Ok(new UserSummary(user.Id, user.Name, user.Email, role.Name, user.State.NombreEstado));
    }

    // Reutiliza las entidades Persona, Correo y Empleado existentes.
    // Todos los cambios del alta se realizan en una única transacción.
    private static async Task<int?> ObtenerEstadoEmpleadoActivoAsync(
        CadisaDbContext db, CancellationToken ct)
    {
        return await (from e in db.Estados.AsNoTracking()
                      join c in db.StateCategories.AsNoTracking()
                          on e.CategoriaEstadoID equals c.Id
                      where c.Name == "Empleados" &&
                            e.NombreEstado == "Activo"
                      select (int?)e.EstadoID).SingleOrDefaultAsync(ct);
    }

    private static async Task<Persona> AsegurarPersonaAsync(
        CadisaDbContext db, string cedula, string nombre, string apellido1,
        string apellido2, string email, CancellationToken ct)
    {
        var persona = await db.Personas.FirstOrDefaultAsync(p => p.Cedula == cedula, ct);
        if (persona is not null)
        {
            if (!string.Equals(persona.Nombre.Trim(), nombre, StringComparison.OrdinalIgnoreCase) ||
                !string.Equals(persona.Apellido1.Trim(), apellido1, StringComparison.OrdinalIgnoreCase) ||
                !string.Equals(persona.Apellido2.Trim(), apellido2, StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException("La cédula ya pertenece a una persona con otro nombre.");
            return persona;
        }

        var correo = await db.Correos.FirstOrDefaultAsync(c => c.Email == email, ct);
        if (correo is null)
        {
            correo = new Correo { Email = email, TipoCorreo = "Personal" };
            db.Correos.Add(correo);
            await db.SaveChangesAsync(ct);
        }

        persona = new Persona
        {
            Cedula = cedula,
            Nombre = nombre,
            Apellido1 = apellido1,
            Apellido2 = apellido2,
            CorreoID = correo.CorreoId
            // EstadoID no proviene del formulario; permanece a cargo de las reglas de BD.
        };
        db.Personas.Add(persona);
        await db.SaveChangesAsync(ct);
        return persona;
    }

    private static async Task<int> AsegurarEmpleadoAsync(
        CadisaDbContext db, string cedula, int estadoActivoId, CancellationToken ct)
    {
        var empleado = await db.Empleados.FirstOrDefaultAsync(e => e.Cedula == cedula, ct);
        if (empleado is not null) return empleado.EmpleadoId;

        empleado = new Empleado { Cedula = cedula, EstadoId = estadoActivoId };
        db.Empleados.Add(empleado);
        await db.SaveChangesAsync(ct);
        return empleado.EmpleadoId;
    }

    private static async Task<IResult> CreateUserAsync(
        CreateUserRequest request, HttpContext http, IAntiforgery antiforgery,
        CadisaDbContext db, ClaimsPrincipal principal, IEmailService emailService,
        IConfiguration configuration, ILogger<Program> logger, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http)) return Results.BadRequest();

        var cedula = request.Cedula?.Trim() ?? string.Empty;
        var nombre = request.Nombre?.Trim() ?? string.Empty;
        var apellido1 = request.Apellido1?.Trim() ?? string.Empty;
        var apellido2 = request.Apellido2?.Trim() ?? string.Empty;
        var email = request.Email?.Trim() ?? string.Empty;
        var fullName = $"{nombre} {apellido1} {apellido2}".Trim();
        var errores = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (string.IsNullOrWhiteSpace(cedula) || cedula.Length > 30) errores["cedula"] = "Ingrese una cédula válida (máximo 30 caracteres).";
        if (string.IsNullOrWhiteSpace(nombre) || nombre.Length > 100) errores["nombre"] = "Ingrese un nombre válido.";
        if (string.IsNullOrWhiteSpace(apellido1) || apellido1.Length > 100) errores["apellido1"] = "Ingrese el primer apellido.";
        if (string.IsNullOrWhiteSpace(apellido2) || apellido2.Length > 100) errores["apellido2"] = "Ingrese el segundo apellido.";
        if (!ValidacionesUsuario.EsNombreValido(fullName)) errores["nombre"] = "El nombre completo excede la longitud permitida.";
        if (!ValidacionesUsuario.EsCorreoValido(email)) errores["email"] = "Ingrese un correo válido.";
        if (!ValidacionesUsuario.EsRolValido(request.Role, AllowedRoles)) errores["role"] = "Seleccione un rol válido.";
        if (errores.Count > 0) return Results.BadRequest(new { mensaje = "Revise los datos.", errores });

        var normalizedEmail = email.ToUpperInvariant();
        if (await db.Users.AnyAsync(u => u.NormalizedEmail == normalizedEmail, cancellationToken))
            return Results.Conflict(new { mensaje = "Ese correo ya está registrado." });

        var role = await db.Roles.FirstOrDefaultAsync(r => r.Name == request.Role, cancellationToken);
        var pendingId = await StateIdAsync(db, "Pendiente", cancellationToken);
        if (role is null || pendingId is null) return Results.Problem(statusCode: 500);

        int? estadoEmpleado = null;
        if (role.Name == CadisaRoles.Tecnico)
        {
            estadoEmpleado = await ObtenerEstadoEmpleadoActivoAsync(db, cancellationToken);
            if (estadoEmpleado is null)
                return Results.Conflict(new { mensaje = "No se encontró un estado Activo único para empleados en el catálogo." });
        }

        var user = new SecurityUser { Name = fullName, Email = email, RoleId = role.Id, StateId = pendingId.Value };
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        try
        {
            await AsegurarPersonaAsync(db, cedula, nombre, apellido1, apellido2, email, cancellationToken);
            if (estadoEmpleado is not null)
            {
                var employeeId = await AsegurarEmpleadoAsync(db, cedula, estadoEmpleado.Value, cancellationToken);
                if (await db.Users.AnyAsync(u => u.EmployeeId == employeeId, cancellationToken))
                    throw new InvalidOperationException("El empleado ya está asociado a otra cuenta.");
                user.EmployeeId = employeeId;
            }
            db.Users.Add(user);
            await db.SaveChangesAsync(cancellationToken);
            db.Activations.Add(new UserActivation
            {
                UserId = user.Id,
                TokenHash = HashToken(token),
                ExpiresAtUtc = DateTime.UtcNow.AddHours(24)
            });
            db.SecurityAudits.Add(new SecurityAudit
            {
                UserId = user.Id,
                ActorUserId = int.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!, CultureInfo.InvariantCulture),
                Event = "CuentaCreada",
                Detail = $"Entidad=Usuario;Correo={email};Rol={role.Name}"
            });
            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }
        catch (InvalidOperationException ex)
        {
            return Results.Conflict(new { mensaje = ex.Message });
        }
        catch (DbUpdateException)
        {
            return Results.Conflict(new { mensaje = "No se pudo registrar la cuenta; verifique los datos y relaciones." });
        }

        try
        {
            await EnviarCorreoActivacionAsync(user, token, emailService, configuration, cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            LogFalloEnvioActivacion(logger, ex);
        }

        return Results.Created($"/api/users/{user.Id}",
            new { user.Id, user.Name, user.Email, role = role.Name, activationToken = token });
    }

    private static async Task<IResult> AssignRoleAsync(
        int id, AssignRoleRequest request, HttpContext http, IAntiforgery antiforgery,
        CadisaDbContext db, ClaimsPrincipal principal, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http)) return Results.BadRequest();
        if (!ValidacionesUsuario.EsRolValido(request.Role, AllowedRoles))
            return Results.BadRequest(new
            {
                mensaje = "Rol inválido.",
                errores = new Dictionary<string, string> { ["rol"] = "Seleccione un rol válido." }
            });

        var user = await db.Users.Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == id, cancellationToken);
        if (user is null) return Results.NotFound();
        var activeId = await StateIdAsync(db, "Activo", cancellationToken);
        if (user.StateId != activeId)
            return Results.Conflict(new { mensaje = "La cuenta debe estar activa para cambiar su rol." });

        var role = await db.Roles.FirstOrDefaultAsync(r => r.Name == request.Role, cancellationToken);
        if (role is null) return Results.BadRequest();
        if (user.RoleId == role.Id) return Results.NoContent();

        if (user.Role.Name == CadisaRoles.Administrador && role.Name != CadisaRoles.Administrador &&
            !await db.Users.AnyAsync(u => u.Id != id && u.Role.Name == CadisaRoles.Administrador &&
                u.StateId == activeId, cancellationToken))
            return Results.Conflict(new { mensaje = "Debe quedar al menos un administrador activo." });

        int? employeeId = null;
        if (role.Name == CadisaRoles.Tecnico && user.EmployeeId is null)
        {
            var candidatos = await (from p in db.Personas.AsNoTracking()
                                    join c in db.Correos.AsNoTracking() on p.CorreoID equals (int?)c.CorreoId
                                    where c.Email == user.Email
                                    select p.Cedula).Take(2).ToListAsync(cancellationToken);
            if (candidatos.Count != 1)
                return Results.Conflict(new { mensaje = "No se encontró una única persona con ese correo. Complete primero los datos personales." });
            var estadoEmpleado = await ObtenerEstadoEmpleadoActivoAsync(db, cancellationToken);
            if (estadoEmpleado is null)
                return Results.Conflict(new { mensaje = "Falta configurar un estado Activo único de empleados." });

            await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
            employeeId = await AsegurarEmpleadoAsync(db, candidatos[0], estadoEmpleado.Value, cancellationToken);
            if (await db.Users.AnyAsync(u => u.Id != id && u.EmployeeId == employeeId, cancellationToken))
                return Results.Conflict(new { mensaje = "El empleado ya está vinculado a otro usuario." });
            user.EmployeeId = employeeId;
            var previousRole = user.Role.Name;
            user.RoleId = role.Id;
            db.SecurityAudits.Add(new SecurityAudit
            {
                UserId = user.Id,
                ActorUserId = int.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!, CultureInfo.InvariantCulture),
                Event = "RolCambiado",
                Detail = $"{previousRole} → {role.Name}"
            });
            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            return Results.NoContent();
        }

        var oldRole = user.Role.Name;
        user.RoleId = role.Id;
        db.SecurityAudits.Add(new SecurityAudit
        {
            UserId = user.Id,
            ActorUserId = int.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!, CultureInfo.InvariantCulture),
            Event = "RolCambiado",
            Detail = $"{oldRole} → {role.Name}"
        });
        await db.SaveChangesAsync(cancellationToken);
        return Results.NoContent();
    }

    private static async Task<IResult> RenewActivationAsync(
        int id, HttpContext http, IAntiforgery antiforgery, CadisaDbContext db,
        ClaimsPrincipal principal, IEmailService emailService, IConfiguration configuration,
        ILogger<Program> logger, CancellationToken cancellationToken)
    {
        if (!await antiforgery.IsRequestValidAsync(http))
        {
            return Results.BadRequest();
        }
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == id, cancellationToken);
        if (user is null)
        {
            return Results.NotFound();
        }
        var pendingId = await StateIdAsync(db, "Pendiente", cancellationToken);
        if (user.StateId != pendingId)
        {
            return Results.Conflict(new { mensaje = "Solo las cuentas pendientes necesitan un código nuevo." });
        }

        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.Activations.Where(a => a.UserId == id && a.UsedAtUtc == null)
            .ExecuteUpdateAsync(setters => setters.SetProperty(a => a.UsedAtUtc, now), cancellationToken);
        db.Activations.Add(new UserActivation
        {
            UserId = id,
            TokenHash = HashToken(token),
            ExpiresAtUtc = now.AddHours(24)
        });
        db.SecurityAudits.Add(new SecurityAudit
        {
            UserId = id,
            ActorUserId = int.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!, CultureInfo.InvariantCulture),
            Event = "ActivacionRenovada",
            Detail = $"Entidad=Usuario;UsuarioID={id}"
        });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        try
        {
            await EnviarCorreoActivacionAsync(user, token, emailService, configuration, cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            LogFalloEnvioActivacion(logger, ex);
        }

        return Results.Ok(new { activationToken = token });
    }

    private static Task EnviarCorreoActivacionAsync(
        SecurityUser user, string token, IEmailService emailService,
        IConfiguration configuration, CancellationToken cancellationToken)
    {
        var frontendOrigin = configuration["Frontend:Origin"] ?? "http://localhost:5173";
        var enlace = $"{frontendOrigin}/activar-cuenta?token={token}";
        var cuerpo = PlantillaCorreo.Crear(
            titulo: "Active su cuenta",
            nombre: user.Name,
            mensaje: "Se creó una cuenta para usted en el Sistema de Gestión Operativa de CADISA. Para elegir su contraseña y empezar a usarla, presione el botón.",
            textoBoton: "Activar mi cuenta",
            enlace: enlace,
            codigo: token,
            vigencia: "El enlace y el código vencen en 24 horas.",
            notaFinal: "Si usted no esperaba este correo, puede ignorarlo.");
        return emailService.EnviarAsync(user.Email, "Activación de cuenta - CADISA", cuerpo, cancellationToken);
    }

    public static async Task<bool> IsActiveAsync(CadisaDbContext db, SecurityUser? user,
        CancellationToken cancellationToken) =>
        user is not null && user.StateId == await StateIdAsync(db, "Activo", cancellationToken);

    private static async Task<int?> StateIdAsync(CadisaDbContext db, string name,
        CancellationToken cancellationToken) =>
        await (from state in db.Estados
               join category in db.StateCategories on state.CategoriaEstadoID equals category.Id
               where category.Name == "Acceso" && state.NombreEstado == name
               select (int?)state.EstadoID).FirstOrDefaultAsync(cancellationToken);

    private static string HashToken(string token) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));

    public static async Task BootstrapAdminAsync(IServiceProvider services, IConfiguration configuration,
        IWebHostEnvironment environment)
    {
        if (!environment.IsDevelopment())
        {
            return;
        }

        var email = configuration["BootstrapAdmin:Email"]?.Trim();
        var password = configuration["BootstrapAdmin:Password"];
        if (string.IsNullOrWhiteSpace(email) && string.IsNullOrWhiteSpace(password))
        {
            return;
        }

        if (!ValidacionesUsuario.EsCorreoValido(email) ||
            !ValidacionesUsuario.EsPasswordValido(password))
        {
            throw new InvalidOperationException($"Configure BootstrapAdmin:Email y una contraseña de {ValidacionesUsuario.LongitudMinPassword}+ caracteres con mayúscula, minúscula y número.");
        }

        using var scope = services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<CadisaDbContext>();
        if (await db.Users.AnyAsync())
        {
            return;
        }

        var role = await db.Roles.FirstOrDefaultAsync(r => r.Name == "Administrador")
            ?? throw new InvalidOperationException("Ejecute el script SQL de seguridad antes de iniciar la API.");
        var activeId = await StateIdAsync(db, "Activo", CancellationToken.None)
            ?? throw new InvalidOperationException("Falta el estado Activo de acceso en la base de datos.");
        var user = new SecurityUser
        {
            Name = "Administrador inicial",
            Email = email!,
            RoleId = role.Id,
            StateId = activeId
        };
        user.PasswordHash = new PasswordHasher<SecurityUser>().HashPassword(user, password!);
        db.Users.Add(user);
        await db.SaveChangesAsync();
    }
}

public sealed record LoginRequest(string? Email, string? Password);
public sealed record ActivateRequest(string? Token, string? Password);
public sealed record ForgotPasswordRequest(string? Email);
public sealed record ResetPasswordRequest(string? Token, string? Password);
public sealed record CreateUserRequest(string? Cedula, string? Nombre, string? Apellido1, string? Apellido2, string? Email, string? Role);
public sealed record UpdateUserRequest(string? Cedula, string? Nombre, string? Apellido1, string? Apellido2, string? Email, string? Role);
public sealed record AssignRoleRequest(string? Role);
public sealed record UserSummary(int Id, string Name, string Email, string Role, string Status);
public sealed record UserDetail(int Id, string Name, string Email, string Role, string Status, string Cedula, string Nombre, string Apellido1, string Apellido2, bool TienePersona);


