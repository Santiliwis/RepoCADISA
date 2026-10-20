using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.Ordenes;

public sealed class ExportarOrdenServicioLogica(
    IExportarOrdenServicioAD exportarOrdenAD)
{
    public Task<OrdenExportacionDto?> ObtenerAsync(
        int ordenId, CancellationToken cancellationToken = default)
        => exportarOrdenAD.ObtenerOrdenParaExportarAsync(
            ordenId, cancellationToken);
}
