using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IExportarOrdenServicioAD
{
    Task<OrdenExportacionDto?> ObtenerOrdenParaExportarAsync(
        int ordenId, CancellationToken cancellationToken = default);
}
