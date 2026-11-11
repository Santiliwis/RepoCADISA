using System.Text.Json;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Api.ErrorHandling;

public sealed class ErrorHandlingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<ErrorHandlingMiddleware> _logger;

    public ErrorHandlingMiddleware(
        RequestDelegate next,
        ILogger<ErrorHandlingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var trackingId = Guid.NewGuid().ToString("N")[..12].ToUpperInvariant();
        context.Items["TrackingId"] = trackingId;
        context.Response.Headers["X-Tracking-Id"] = trackingId;

        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
#pragma warning disable CA1848
            _logger.LogError(
                ex,
                "Error no controlado. TrackingId={TrackingId} Path={Path} Method={Method}",
                trackingId,
                context.Request.Path,
                context.Request.Method);
#pragma warning restore CA1848

            if (context.Response.HasStarted)
            {
                throw;
            }

            // Falta ejecutar los scripts de la base: se dice qué hacer, sin nombrar tablas.
            var esquemaDesactualizado = EsquemaBaseDatos.EstaDesactualizada(ex);

            context.Response.Clear();
            context.Response.StatusCode = esquemaDesactualizado
                ? StatusCodes.Status503ServiceUnavailable
                : StatusCodes.Status500InternalServerError;
            context.Response.ContentType = "application/json; charset=utf-8";

            // Importante: re-agregar el tracking id después del Clear()
            context.Response.Headers["X-Tracking-Id"] = trackingId;

            var body = new
            {
                mensaje = esquemaDesactualizado
                    ? EsquemaBaseDatos.MensajeDesactualizada
                    : "Ocurrió un error inesperado. Si el problema persiste, reporte el código de seguimiento al administrador.",
                trackingId
            };

            await context.Response.WriteAsync(
                JsonSerializer.Serialize(body),
                context.RequestAborted);
        }
    }
}
