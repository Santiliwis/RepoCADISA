using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IReportesAD
{
    Task<ReporteResponse> GenerarAsync(ReporteFiltro filtro, CancellationToken ct);
    Task<DesgloseResponse?> ObtenerDesgloseAsync(
        string codigoIndicador, DateOnly desde, DateOnly hasta, TipoReporte tipo, CancellationToken ct);
}
