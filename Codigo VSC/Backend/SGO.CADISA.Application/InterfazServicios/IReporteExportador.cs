
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazServicios;

public interface IReporteExportador
{
    byte[] GenerarPdf(DatosExportacionReporte datos);

    byte[] GenerarExcel(DatosExportacionReporte datos);
}
