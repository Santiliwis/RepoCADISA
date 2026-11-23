
namespace SGO.CADISA.Application.Objetos;

public sealed record DetalleExportacionReporte(
    IndicadorReporte Indicador,
    DesgloseResponse Desglose);

public sealed record DatosExportacionReporte(
    ReporteResponse Reporte,
    IReadOnlyList<DetalleExportacionReporte> Detalles);
