using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IConsultarFacturacionAD
{
    Task<List<FacturaResumenDto>> ObtenerPorEstadoAsync(string? estado, CancellationToken cancellationToken);
    Task<EstadoCuentaResponse?> ObtenerEstadoCuentaAsync(int clienteId, CancellationToken cancellationToken);
    Task<FacturaDetalleDto?> ObtenerFacturaAsync(int facturaId, CancellationToken cancellationToken);
    Task<List<OrdenPorFacturarDto>> ObtenerOrdenesPorFacturarAsync(CancellationToken cancellationToken);
}
