
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.Ordenes;

public sealed class MostrarOrdenServicioLogica(
    IObtenerOrdenServicioAD obtenerOrdenServicioAD)
{
    public Task<ObtenerOrdenServicioResponse> ListAsync(
        ObtenerOrdenServicioRequest request,
        int? empleadoId,
        CancellationToken cancellationToken = default)
    {
        return obtenerOrdenServicioAD.ListAsync(
            request,
            empleadoId,
            cancellationToken);
    }

    public Task<MiAgendaTecnicoResponse> ObtenerMiAgendaAsync(
        int empleadoId,
        int pagina,
        int tamanoPagina,
        CancellationToken cancellationToken = default) =>
        obtenerOrdenServicioAD.ObtenerMiAgendaAsync(
            empleadoId,
            pagina,
            tamanoPagina,
            cancellationToken);

    public Task<DetalleSeguimientoOrdenServicioResponse?> ObtenerDetalleAsync(
        int ordenCompletaId,
        int? empleadoId,
        CancellationToken cancellationToken = default) =>
        obtenerOrdenServicioAD.ObtenerDetalleAsync(
            ordenCompletaId,
            empleadoId,
            cancellationToken);

    public Task<OrdenServicioDetalleResponse?> BuscarPorNumeroAsync(
        string numeroOrden,
        CancellationToken cancellationToken = default) =>
        obtenerOrdenServicioAD.BuscarPorNumeroAsync(
            numeroOrden,
            cancellationToken);

    public Task<int?> ObtenerEmpleadoIdAsync(
        int usuarioId,
        CancellationToken cancellationToken = default) =>
        obtenerOrdenServicioAD.ObtenerEmpleadoIdAsync(
            usuarioId,
            cancellationToken);

    public Task<AsignarTecnicoResponse> AsignarTecnicoAsync(
        int ordenCompletaId,
        AsignarTecnicoRequest request,
        int? usuarioId,
        CancellationToken cancellationToken = default) =>
        obtenerOrdenServicioAD.AsignarTecnicoAsync(
            ordenCompletaId,
            request,
            usuarioId,
            cancellationToken);
}
