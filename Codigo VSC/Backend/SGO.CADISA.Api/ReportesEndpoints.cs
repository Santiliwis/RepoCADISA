
using System.Globalization;
using System.Security.Claims;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class ReportesEndpoints
{
    public static IEndpointRouteBuilder MapReportesEndpoints(
        this IEndpointRouteBuilder app)
    {
        var grupo = app.MapGroup("/api/reportes")
            .RequireAuthorization(CadisaPolicies.ReportsManagement);

        grupo.MapGet("/{tipo}", async (
            string tipo,
            DateOnly desde,
            DateOnly hasta,
            IReportesAD ad,
            CancellationToken ct) =>
        {
            if (!TryParseTipo(tipo, out var tipoReporte))
                return Results.BadRequest(new
                {
                    mensaje = "Tipo inválido. Use 'operativo' o 'financiero'."
                });

            if (desde > hasta)
                return Results.BadRequest(new
                {
                    mensaje = "La fecha de inicio no puede ser mayor que la fecha de fin."
                });

            if (hasta.DayNumber - desde.DayNumber > 366)
                return Results.BadRequest(new
                {
                    mensaje = "El rango máximo permitido es de un año."
                });

            var reporte = await ad.GenerarAsync(
                new ReporteFiltro
                {
                    FechaInicio = desde,
                    FechaFin = hasta,
                    Tipo = tipoReporte
                }, ct);

            return Results.Ok(reporte);
        });

        grupo.MapGet("/{tipo}/desglose/{codigoIndicador}", async (
            string tipo,
            string codigoIndicador,
            DateOnly desde,
            DateOnly hasta,
            IReportesAD ad,
            CancellationToken ct) =>
        {
            if (!TryParseTipo(tipo, out var tipoReporte))
                return Results.BadRequest(new
                {
                    mensaje = "Tipo inválido."
                });

            if (desde > hasta)
                return Results.BadRequest(new
                {
                    mensaje = "Rango de fechas inválido."
                });

            var desglose = await ad.ObtenerDesgloseAsync(
                codigoIndicador,
                desde,
                hasta,
                tipoReporte,
                ct);

            return desglose is null
                ? Results.NotFound(new
                {
                    mensaje = "Indicador no reconocido para el tipo de reporte."
                })
                : Results.Ok(desglose);
        });

        // RM-09-02: Exportación de reportes.
        // Los datos se vuelven a consultar en el servidor.
        grupo.MapGet("/{tipo}/exportar/{formato}", async (
            string tipo,
            string formato,
            DateOnly desde,
            DateOnly hasta,
            HttpContext http,
            IReportesAD ad,
            IReporteExportador exportador,
            CancellationToken ct) =>
        {
            if (!TryParseTipo(tipo, out var tipoReporte))
                return Results.BadRequest(new
                {
                    mensaje = "Tipo inválido. Use 'operativo' o 'financiero'."
                });

            if (desde > hasta)
                return Results.BadRequest(new
                {
                    mensaje = "La fecha de inicio no puede ser mayor que la fecha de fin."
                });

            if (hasta.DayNumber - desde.DayNumber > 366)
                return Results.BadRequest(new
                {
                    mensaje = "El rango máximo permitido es de un año."
                });

            if (formato is not ("pdf" or "excel"))
                return Results.BadRequest(new
                {
                    mensaje = "Formato inválido. Use 'pdf' o 'excel'."
                });

            var reporte = await ad.GenerarAsync(
                new ReporteFiltro
                {
                    FechaInicio = desde,
                    FechaFin = hasta,
                    Tipo = tipoReporte
                }, ct);

            var detalles = new List<DetalleExportacionReporte>();

            foreach (var indicador in reporte.Indicadores)
            {
                if (indicador.CantidadRegistros == 0)
                    continue;

                var detalle = await ad.ObtenerDesgloseAsync(
                    indicador.Codigo,
                    desde,
                    hasta,
                    tipoReporte,
                    ct);

                if (detalle is not null)
                {
                    detalles.Add(
                        new DetalleExportacionReporte(
                            indicador,
                            detalle));
                }
            }

            var datos = new DatosExportacionReporte(
                reporte,
                detalles);

            var actorId = int.TryParse(
                http.User.FindFirstValue(ClaimTypes.NameIdentifier),
                CultureInfo.InvariantCulture,
                out var uid) ? uid : (int?)null;

            await ad.RegistrarExportacionAsync(actorId, tipoReporte, formato, desde, hasta, ct);

            var nombre =
                $"cadisa-reporte-{tipo}-{desde:yyyyMMdd}-{hasta:yyyyMMdd}";

            return formato == "pdf"
                ? Results.File(
                    exportador.GenerarPdf(datos),
                    "application/pdf",
                    $"{nombre}.pdf")
                : Results.File(
                    exportador.GenerarExcel(datos),
                    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                    $"{nombre}.xlsx");
        });

        return app;
    }

    private static bool TryParseTipo(
        string tipo,
        out TipoReporte value)
    {
        switch (tipo.Trim().ToLowerInvariant())
        {
            case "operativo":
                value = TipoReporte.Operativo;
                return true;

            case "financiero":
                value = TipoReporte.Financiero;
                return true;

            default:
                value = default;
                return false;
        }
    }
}
