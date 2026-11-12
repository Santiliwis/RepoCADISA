using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Mvc;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

// RM-07-01, RM-08-01 y RM-08-02. Solo el Administrador y el rol Facturación
// consultan o modifican datos financieros (RM-08-02, escenario 3).
public static class FacturacionEndpoints
{
    private static readonly string[] EstadosFactura =
    [
        ReglasFacturacion.EstadoPendiente,
        ReglasFacturacion.EstadoAbonada,
        ReglasFacturacion.EstadoPagada,
        ReglasFacturacion.EstadoAnulada,
    ];

    public static IEndpointRouteBuilder MapFacturacionEndpoints(this IEndpointRouteBuilder app)
    {
        var grupo = app.MapGroup("/api/facturacion")
            .RequireAuthorization(CadisaPolicies.BillingManagement);

        grupo.MapGet("/facturas", async (
            [FromQuery] string? estado,
            [FromServices] IConsultarFacturacionAD ad,
            CancellationToken cancellationToken) =>
        {
            if (!string.IsNullOrWhiteSpace(estado) && !EstadosFactura.Contains(estado))
            {
                return Results.BadRequest(new
                {
                    mensaje = $"Estado no válido. Use: {string.Join(", ", EstadosFactura)}."
                });
            }

            return Results.Ok(await ad.ObtenerPorEstadoAsync(estado, cancellationToken));
        });

        grupo.MapGet("/facturas/{facturaId:int}", async (
            int facturaId,
            [FromServices] IConsultarFacturacionAD ad,
            CancellationToken cancellationToken) =>
        {
            var factura = await ad.ObtenerFacturaAsync(facturaId, cancellationToken);
            return factura is null
                ? Results.NotFound(new { mensaje = "La factura no existe." })
                : Results.Ok(factura);
        });

        grupo.MapGet("/facturas/{facturaId:int}/pdf", async (
            int facturaId,
            [FromServices] IConsultarFacturacionAD ad,
            [FromServices] IFacturaPdfGenerator pdf,
            CancellationToken cancellationToken) =>
        {
            var factura = await ad.ObtenerFacturaAsync(facturaId, cancellationToken);
            if (factura is null)
                return Results.NotFound(new { mensaje = "La factura no existe." });

            try
            {
                return Results.File(
                    pdf.Generar(factura),
                    contentType: "application/pdf",
                    fileDownloadName: $"factura-{factura.NumeroFactura}.pdf");
            }
            catch (Exception ex) when (ex is InvalidOperationException or IOException or TimeoutException
                or System.ComponentModel.Win32Exception)
            {
                return Results.Problem(
                    statusCode: StatusCodes.Status503ServiceUnavailable,
                    title: "No se pudo generar el PDF. Use Imprimir o intente de nuevo.");
            }
        });

        grupo.MapGet("/estado-cuenta/{clienteId:int}", async (
            int clienteId,
            [FromServices] IConsultarFacturacionAD ad,
            CancellationToken cancellationToken) =>
        {
            var estado = await ad.ObtenerEstadoCuentaAsync(clienteId, cancellationToken);
            return estado is null
                ? Results.NotFound(new { mensaje = "El cliente no existe." })
                : Results.Ok(estado);
        });

        grupo.MapGet("/ordenes-por-facturar", async (
            [FromServices] IConsultarFacturacionAD ad,
            CancellationToken cancellationToken) =>
            Results.Ok(await ad.ObtenerOrdenesPorFacturarAsync(cancellationToken)));

        grupo.MapPost("/ordenes/{ordenCompletaId:int}/factura", async (
            int ordenCompletaId,
            ClaimsPrincipal principal,
            [FromServices] IGenerarFacturaAD ad,
            HttpContext httpContext,
            IAntiforgery antiforgery,
            CancellationToken cancellationToken) =>
        {
            if (!await antiforgery.IsRequestValidAsync(httpContext))
                return Results.BadRequest(new { mensaje = "El token de seguridad no es válido." });

            if (!ObtenerUsuarioId(principal, out var usuarioId))
                return Results.Forbid();

            var res = await ad.GenerarAsync(ordenCompletaId, usuarioId, cancellationToken);

            if (res.Exitoso)
            {
                return Results.Created(
                    $"/api/facturacion/facturas/{res.FacturaID}",
                    new
                    {
                        facturaId = res.FacturaID,
                        numeroFactura = res.NumeroFactura,
                        mensaje = "Factura generada exitosamente."
                    });
            }

            // RM-07-01, escenario 2: rechaza la duplicidad y ofrece el documento existente.
            if (res.EsDuplicado)
            {
                return Results.Conflict(new
                {
                    mensaje = res.Mensaje,
                    facturaId = res.FacturaExistenteID,
                    numeroFactura = res.NumeroFactura,
                    urlConsulta = $"/api/facturacion/facturas/{res.FacturaExistenteID}"
                });
            }

            return Results.BadRequest(new { mensaje = res.Mensaje });
        });

        grupo.MapPost("/facturas/{facturaId:int}/pagos", async (
            int facturaId,
            RegistrarPagoRequest request,
            ClaimsPrincipal principal,
            [FromServices] IRegistrarPagoAD ad,
            HttpContext httpContext,
            IAntiforgery antiforgery,
            CancellationToken cancellationToken) =>
        {
            if (!await antiforgery.IsRequestValidAsync(httpContext))
                return Results.BadRequest(new { mensaje = "El token de seguridad no es válido." });

            if (!ObtenerUsuarioId(principal, out var usuarioId))
                return Results.Forbid();

            var res = await ad.RegistrarAsync(facturaId, request, usuarioId, cancellationToken);

            return res.Exitoso
                ? Results.Ok(res)
                : Results.BadRequest(new { mensaje = res.Mensaje });
        });

        return app;
    }

    private static bool ObtenerUsuarioId(ClaimsPrincipal principal, out int usuarioId) =>
        int.TryParse(
            principal.FindFirstValue(ClaimTypes.NameIdentifier),
            NumberStyles.None,
            CultureInfo.InvariantCulture,
            out usuarioId);
}
