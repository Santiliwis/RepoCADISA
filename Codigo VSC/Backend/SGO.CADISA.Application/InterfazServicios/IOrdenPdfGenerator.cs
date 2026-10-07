using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazServicios;

public interface IOrdenPdfGenerator
{
    byte[] Generar(OrdenExportacionDto orden);
}
