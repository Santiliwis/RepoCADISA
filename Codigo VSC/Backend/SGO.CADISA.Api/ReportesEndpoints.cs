using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class ReportesEndpoints
{
    public static IEndpointRouteBuilder MapReportesEndpoints(this IEndpointRouteBuilder app)
    {
        var grupo = app.MapGroup("/api/reportes")
            .RequireAuthorization(CadisaPolicies.ReportsManagement);

        grupo.MapGet("/{tipo}", async (
            string tipo, DateOnly desde, DateOnly hasta,
            IReportesAD ad, CancellationToken ct) =>
        {
            if (!TryParseTipo(tipo, out var tipoReporte))
                return Results.BadRequest(new { mensaje = "Tipo inválido. Use 'operativo' o 'financiero'." });
            if (desde > hasta)
                return Results.BadRequest(new { mensaje = "La fecha de inicio no puede ser mayor que la fecha de fin." });
            if (hasta.DayNumber - desde.DayNumber > 366)
                return Results.BadRequest(new { mensaje = "El rango máximo permitido es de un año." });

            var reporte = await ad.GenerarAsync(new ReporteFiltro
            {
                FechaInicio = desde,
                FechaFin = hasta,
                Tipo = tipoReporte
            }, ct);
            return Results.Ok(reporte);
        });

        grupo.MapGet("/{tipo}/desglose/{codigoIndicador}", async (
            string tipo, string codigoIndicador, DateOnly desde, DateOnly hasta,
            IReportesAD ad, CancellationToken ct) =>
        {
            if (!TryParseTipo(tipo, out var tipoReporte))
                return Results.BadRequest(new { mensaje = "Tipo inválido." });
            if (desde > hasta)
                return Results.BadRequest(new { mensaje = "Rango de fechas inválido." });

            var desglose = await ad.ObtenerDesgloseAsync(codigoIndicador, desde, hasta, tipoReporte, ct);
            return desglose is null
                ? Results.NotFound(new { mensaje = "Indicador no reconocido para el tipo de reporte." })
                : Results.Ok(desglose);
        });

        return app;
    }

    private static bool TryParseTipo(string tipo, out TipoReporte value)
    {
        switch (tipo.Trim().ToLowerInvariant())
        {
            case "operativo": value = TipoReporte.Operativo; return true;
            case "financiero": value = TipoReporte.Financiero; return true;
            default: value = default; return false;
        }
    }
}
