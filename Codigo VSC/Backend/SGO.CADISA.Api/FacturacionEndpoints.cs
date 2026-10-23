using Microsoft.AspNetCore.Mvc;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;

namespace SGO.CADISA.Api;

public static class FacturacionEndpoints
{
    public static IEndpointRouteBuilder MapFacturacionEndpoints(this IEndpointRouteBuilder app)
    {
        // 🔒 RESTRICCIÓN: Solo Administradores (Criterio 3: Acceso restringido)
        var grupo = app.MapGroup("/api/facturacion")
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);

        // Consultar facturas por estado
        grupo.MapGet("/facturas", async (
            [FromQuery] string? estado,
            [FromServices] IConsultarFacturacionAD ad,
            CancellationToken cancellationToken) =>
        {
            var facturas = await ad.ObtenerPorEstadoAsync(estado, cancellationToken);
            return Results.Ok(facturas);
        });

        // Estado de cuenta por cliente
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

        return app;
    }
}
