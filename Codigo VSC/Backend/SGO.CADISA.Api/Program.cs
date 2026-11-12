
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Security.Claims;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.EntityFrameworkCore;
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

// SPRINT 3 - TAREA 2
// Registrar la lógica de cambio de estado del técnico.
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
            .AllowAnyMethod());
});

var app = builder.Build();

app.UseExceptionHandler();
app.UseMiddleware<ErrorHandlingMiddleware>();
app.UseHttpsRedirection();
app.UseCors("Frontend");
app.UseRateLimiter();
app.UseAuthentication();

app.Use(async (context, next) =>
{
    await next();

    if (context.Response.StatusCode ==
            StatusCodes.Status403Forbidden
        && context.Request.Path.StartsWithSegments(
            "/api/ordenes", out var rest)
        && rest.Value?.EndsWith(
            "/exportar",
            StringComparison.OrdinalIgnoreCase) == true)
    {
        try
        {
            using var scope =
                context.RequestServices.CreateScope();

            var db = scope.ServiceProvider
                .GetRequiredService<CadisaDbContext>();

            int? userId = int.TryParse(
                context.User.FindFirstValue(
                    ClaimTypes.NameIdentifier),
                out var id)
                    ? id
                    : null;

            db.SecurityAudits.Add(new SecurityAudit
            {
                UserId = userId,

                AttemptedEmail =
                    context.User.FindFirstValue(
                        ClaimTypes.Email),

                Event = userId is null
                    ? "ExportacionDenegadaNoAutenticado"
                    : "ExportacionDenegadaPermiso",

                Detail =
                    $"Ruta={context.Request.Path.Value};" +
                    $"IP={context.Connection.RemoteIpAddress}"
            });

            await db.SaveChangesAsync(
                context.RequestAborted);
        }
        catch
        {
            // No alterar la respuesta 403
            // por fallos de auditoría.
        }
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

await AuthenticationEndpoints.BootstrapAdminAsync(
    app.Services,
    app.Configuration,
    app.Environment);

SmtpEmailService.AdvertirSiNoConfigurado(
    app.Configuration,
    app.Logger);

app.Run();

public partial class Program;
