using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazServicios;

public interface IFacturaPdfGenerator
{
    byte[] Generar(FacturaDetalleDto factura);
}
