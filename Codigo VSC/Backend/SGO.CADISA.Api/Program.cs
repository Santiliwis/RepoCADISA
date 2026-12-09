using System.Text.Json;
using System.Text.Json.Serialization;
using System.Security.Claims;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SGO.CADISA.Api;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Api.ErrorHandling;
using SGO.CADISA.Application.InterfazLN;
using SGO.CADISA.Application.LogicaNegocio.UserModule;
using SGO.CADISA.Application.SystemStatus;
using SGO.CADISA.Infrastructure;
using SGO.CADISA.Application.Logicas;
using SGO.CADISA.Infrastructure.Persistence;
using SGO.CADISA.Infrastructure.Servicios;
using SGO.CADISA.Application.LogicaNegocio.Clientes;
using SGO.CADISA.Application.LogicaNegocio.Servicios;
using SGO.CADISA.Application.LogicaNegocio.Ordenes;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddScoped<RegistroClienteLogica>();
builder.Services.AddScoped<BusquedaClienteLogica>();
builder.Services.AddScoped<ActualizarClienteLogica>();
builder.Services.AddScoped<RegistroServicioLogica>();
builder.Services.AddScoped<ActualizarServicioLogica>();
builder.Services.AddScoped<CrearOrdenServicioLogica>();
builder.Services.AddScoped<ExportarOrdenServicioLogica>();
builder.Services.AddScoped<MostrarOrdenServicioLogica>();
builder.Services.AddScoped<ModificarOrdenServicioLogica>();

builder.Services.AddScoped<CambiarEstadoOrdenTecnicoLogica>();

builder.Logging.ClearProviders();
builder.Logging.AddConsole();

builder.Services.AddProblemDetails(options =>
{
    options.CustomizeProblemDetails = context =>
    {
        if (context.HttpContext.Items.TryGetValue(
            "TrackingId", out var trackingId))
        {
            context.ProblemDetails.Extensions["trackingId"] =
                trackingId;
        }
    };
});

builder.Services.AddOpenApi();

builder.Services.ConfigureHttpJsonOptions(options =>
    options.SerializerOptions.Converters.Add(
        new JsonStringEnumConverter(JsonNamingPolicy.CamelCase)));

builder.Services.AddScoped<
    ISystemStatusService,
    SystemStatusService>();

builder.Services.AddScoped<IUsuarioLN, ComprobarUsuario>();
builder.Services.AddScoped<CambiarContraseña>();

builder.Services.AddInfrastructure(builder.Configuration);

// Persistencia de claves de Data Protection en Azure App Service Linux (/home)
// o mediante DataProtection:KeysPath, con respaldo seguro si la ruta no es escribible.
var rutaClaves = builder.Configuration["DataProtection:KeysPath"];
if (string.IsNullOrWhiteSpace(rutaClaves)
    && !string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("WEBSITE_SITE_NAME"))
    && Directory.Exists("/home"))
{
    rutaClaves = "/home/sgo-cadisa-keys";
}

if (!string.IsNullOrWhiteSpace(rutaClaves))
{
    try
    {
        Directory.CreateDirectory(rutaClaves);
        builder.Services.AddDataProtection()
            .SetApplicationName("SGO-CADISA")
            .PersistKeysToFileSystem(new DirectoryInfo(rutaClaves));
    }
    catch (UnauthorizedAccessException)
    {
        // En contenedores de prueba donde /home pertenece a root, usar el almacenamiento por defecto.
    }
    catch (IOException)
    {
        // Respaldo seguro si la carpeta de claves no está disponible al arrancar.
    }
}

// Reenvío de encabezados detrás del proxy inverso de Azure App Service
// para que HTTPS, cookies seguras, bitácora y rate limiting usen la IP y protocolo reales.
builder.Services.Configure<ForwardedHeadersOptions>(options =>
{
    options.ForwardedHeaders =
        ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
    options.ForwardLimit = 2;

    if (Environment.GetEnvironmentVariable("DOTNET_RUNNING_IN_CONTAINER") == "true")
    {
        options.KnownIPNetworks.Clear();
        options.KnownProxies.Clear();
    }
});

builder.Services.AddAntiforgery(options =>
{
    options.HeaderName = "X-CSRF-TOKEN";
    options.Cookie.Name = "cadisa-csrf";
    options.Cookie.SameSite = SameSiteMode.Strict;

    options.Cookie.SecurePolicy =
        builder.Environment.IsDevelopment()
            ? CookieSecurePolicy.None
            : CookieSecurePolicy.Always;
});

builder.Services.AddAuthentication(
    CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.Cookie.Name = "cadisa-session";
        options.Cookie.HttpOnly = true;
        options.Cookie.SameSite = SameSiteMode.Strict;

        options.Cookie.SecurePolicy =
            builder.Environment.IsDevelopment()
                ? CookieSecurePolicy.None
                : CookieSecurePolicy.Always;

        options.ExpireTimeSpan = TimeSpan.FromMinutes(15);
        options.SlidingExpiration = true;

        options.Events.OnRedirectToLogin = context =>
        {
            context.Response.StatusCode =
                StatusCodes.Status401Unauthorized;

            return Task.CompletedTask;
        };

        options.Events.OnRedirectToAccessDenied = context =>
        {
            context.Response.StatusCode =
                StatusCodes.Status403Forbidden;

            return Task.CompletedTask;
        };

        options.Events.OnValidatePrincipal = async context =>
        {
            var idText = context.Principal?
                .FindFirstValue(ClaimTypes.NameIdentifier);

            var db = context.HttpContext.RequestServices
                .GetRequiredService<CadisaDbContext>();

            if (!int.TryParse(idText, out var id))
            {
                context.RejectPrincipal();
                return;
            }

            var user = await db.Users
                .AsNoTracking()
                .Include(u => u.Role)
                .FirstOrDefaultAsync(
                    u => u.Id == id,
                    context.HttpContext.RequestAborted);

            if (user is null ||
                !await AuthenticationEndpoints.IsActiveAsync(
                    db,
                    user,
                    context.HttpContext.RequestAborted))
            {
                context.RejectPrincipal();

                await context.HttpContext.SignOutAsync(
                    CookieAuthenticationDefaults
                        .AuthenticationScheme);

                return;
            }

            context.ReplacePrincipal(
                AuthenticationEndpoints.CreatePrincipal(user));

            context.Properties.IssuedUtc =
                DateTimeOffset.UtcNow;

            context.Properties.ExpiresUtc =
                DateTimeOffset.UtcNow.AddMinutes(15);

            context.ShouldRenew = true;
        };
    });

builder.Services.AddCadisaAuthorization();

builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode =
        StatusCodes.Status429TooManyRequests;

    options.AddPolicy("login", context =>
        RateLimitPartition.GetFixedWindowLimiter(
            context.Connection.RemoteIpAddress?
                .ToString() ?? "unknown",
            _ => new FixedWindowRateLimiterOptions
            {
                PermitLimit = 5,
                Window = TimeSpan.FromMinutes(1),
                QueueLimit = 0
            }));

    options.AddPolicy("password-reset", context =>
        RateLimitPartition.GetFixedWindowLimiter(
            context.Connection.RemoteIpAddress?
                .ToString() ?? "unknown",
            _ => new FixedWindowRateLimiterOptions
            {
                PermitLimit = 5,
                Window = TimeSpan.FromMinutes(1),
                QueueLimit = 0
            }));
});

builder.Services.AddHealthChecks()
    .AddCheck<CadisaDatabaseHealthCheck>(
        "database",
        tags: ["ready"]);

var frontendOrigin =
    builder.Configuration["Frontend:Origin"]
    ?? "http://localhost:5173";

builder.Services.AddCors(options =>
{
    options.AddPolicy("Frontend", policy =>
        policy.WithOrigins(frontendOrigin)
            .AllowAnyHeader()
            .AllowAnyMethod()
            .AllowCredentials()); // <-- LÍNEA AGREGADA AQUÍ
});

var app = builder.Build();

// RM-09-02: delegado de logging reutilizable (CA1848).
var registrarErrorAuditoria = LoggerMessage.Define<string>(
    LogLevel.Warning,
    new EventId(902, "ErrorAuditoriaExportacion"),
    "No se pudo auditar la exportación denegada en {Ruta}");

app.UseForwardedHeaders();
app.UseExceptionHandler();
app.UseMiddleware<ErrorHandlingMiddleware>();

if (!app.Environment.IsDevelopment())
{
    app.UseHsts();
}

// Cabeceras defensivas HTTP en todas las respuestas.
app.Use(async (context, next) =>
{
    context.Response.Headers["X-Content-Type-Options"] = "nosniff";
    context.Response.Headers["X-Frame-Options"] = "DENY";
    context.Response.Headers["Referrer-Policy"] = "strict-origin-when-cross-origin";
    context.Response.Headers["Permissions-Policy"] = "camera=(), microphone=(), geolocation=()";

    if (!app.Environment.IsDevelopment())
    {
        context.Response.Headers["Content-Security-Policy"] =
            "default-src 'self'; " +
            "script-src 'self'; " +
            "style-src 'self' 'unsafe-inline'; " +
            "img-src 'self' data: blob:; " +
            "font-src 'self' data:; " +
            "connect-src 'self'; " +
            "frame-ancestors 'none'; " +
            "base-uri 'self'; " +
            "form-action 'self'";
    }

    await next();
});

app.UseHttpsRedirection();

// Despliegue: la API sirve también el frontend compilado (wwwroot), así la interfaz y /api
// comparten origen y la cookie de sesión y el token CSRF funcionan sin CORS. En desarrollo
// no hay wwwroot y el frontend sigue en Vite.
var sirveFrontend = File.Exists(Path.Combine(app.Environment.WebRootPath ?? string.Empty, "index.html"));
if (sirveFrontend)
{
    app.UseDefaultFiles();
    app.UseStaticFiles();
}

app.UseCors("Frontend");
app.UseRateLimiter();
app.UseAuthentication();

app.Use(async (context, next) =>
{
    await next();

    var estado = context.Response.StatusCode;

    // Mantiene la auditoría previa para exportaciones de órdenes.
    var esOrdenDenegada =
        estado == StatusCodes.Status403Forbidden
        && context.Request.Path.StartsWithSegments(
            "/api/ordenes", out var restoOrden)
        && restoOrden.Value?.EndsWith(
            "/exportar", StringComparison.OrdinalIgnoreCase) == true;

    // RM-09-02: reconoce solo las rutas de exportación de reportes.
    var perteneceAReportes = context.Request.Path.StartsWithSegments(
        "/api/reportes", out var restoReporte);

    var segmentosReporte = perteneceAReportes
        ? restoReporte.Value?.Split(
            '/', StringSplitOptions.RemoveEmptyEntries)
        : null;

    var esRutaExportacionReporte =
        segmentosReporte is { Length: 3 }
        && (string.Equals(segmentosReporte[0], "operativo",
                StringComparison.OrdinalIgnoreCase)
            || string.Equals(segmentosReporte[0], "financiero",
                StringComparison.OrdinalIgnoreCase))
        && string.Equals(segmentosReporte[1], "exportar",
            StringComparison.OrdinalIgnoreCase)
        && (string.Equals(segmentosReporte[2], "pdf",
                StringComparison.OrdinalIgnoreCase)
            || string.Equals(segmentosReporte[2], "excel",
                StringComparison.OrdinalIgnoreCase));

    var esReporteDenegado =
        esRutaExportacionReporte
        && (estado == StatusCodes.Status401Unauthorized
            || estado == StatusCodes.Status403Forbidden);

    if (!esOrdenDenegada && !esReporteDenegado)
    {
        return;
    }

    try
    {
        using var scope = context.RequestServices.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<CadisaDbContext>();

        int? usuarioId = int.TryParse(
            context.User.FindFirstValue(ClaimTypes.NameIdentifier),
            out var id) ? id : null;

        var evento = esReporteDenegado
            ? (usuarioId.HasValue
                ? "ReporteExportacionDenegadaPermiso"
                : "ReporteExportacionDenegadaNoAutenticado")
            : (usuarioId.HasValue
                ? "ExportacionDenegadaPermiso"
                : "ExportacionDenegadaNoAutenticado");

        var detalle = esReporteDenegado
            ? $"Entidad=Reporte;Tipo={segmentosReporte![0]};" +
              $"Formato={segmentosReporte[2]};" +
              $"Ruta={context.Request.Path.Value};" +
              $"IP={context.Connection.RemoteIpAddress}"
            : $"Ruta={context.Request.Path.Value};" +
              $"IP={context.Connection.RemoteIpAddress}";

        db.SecurityAudits.Add(new SecurityAudit
        {
            UserId = usuarioId,
            ActorUserId = usuarioId,
            AttemptedEmail = context.User.FindFirstValue(ClaimTypes.Email),
            Event = evento,
            Detail = SGO.CADISA.Application.Objetos
                .ReglasBitacoraAuditoria.NormalizarDetalle(detalle),
            AtUtc = DateTime.UtcNow
        });

        await db.SaveChangesAsync(context.RequestAborted);
    }
    catch (Exception ex)
    {
        registrarErrorAuditoria(
            app.Logger,
            context.Request.Path.Value ?? string.Empty,
            ex);
    }
});

app.UseAuthorization();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi().AllowAnonymous();
}

app.MapHealthChecks(
    "/health/live",
    new HealthCheckOptions
    {
        Predicate = _ => false
    }).AllowAnonymous();

app.MapHealthChecks(
    "/health/ready",
    new HealthCheckOptions
    {
        Predicate = registration =>
            registration.Tags.Contains("ready")
    }).AllowAnonymous();

app.MapSystemEndpoints();
app.MapClientesEndpoints();
app.MapCatalogosEndpoints();
app.MapUsuarioEndpoints();
app.MapAuthenticationEndpoints();
app.MapServiciosEndpoints();
app.MapOrdenesEndpoints();

app.MapAgendaEndpoints();
app.MapEmpleadosEndpoints();
app.MapFacturacionEndpoints();
app.MapAdministracionEndpoints();

app.MapReportesEndpoints();

if (sirveFrontend)
{
    // Rutas de la interfaz (por ejemplo /ordenes al recargar): devuelven index.html. Las rutas
    // /api y /health que no existen siguen respondiendo 404 y no la página.
    app.MapFallbackToFile("{*ruta:regex(^(?!api/|health/).*$):nonfile}", "index.html")
        .AllowAnonymous();
}

await AuthenticationEndpoints.BootstrapAdminAsync(
    app.Services,
    app.Configuration,
    app.Environment);

SmtpEmailService.AdvertirSiNoConfigurado(
    app.Configuration,
    app.Logger);

app.Run();

public partial class Program;
