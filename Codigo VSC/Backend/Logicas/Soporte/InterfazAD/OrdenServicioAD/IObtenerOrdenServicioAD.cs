using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IObtenerOrdenServicioAD
{
    Task<ObtenerOrdenServicioResponse> ListAsync(
        ObtenerOrdenServicioRequest request,
        int? empleadoId,
        CancellationToken cancellationToken = default);

    Task<DetalleSeguimientoOrdenServicioResponse?> ObtenerDetalleAsync(
        int ordenCompletaId,
        int? empleadoId,
        CancellationToken cancellationToken = default);

    Task<OrdenServicioDetalleResponse?> BuscarPorNumeroAsync(
        string numeroOrden,
        CancellationToken cancellationToken = default);

    Task<int?> ObtenerEmpleadoIdAsync(
        int usuarioId,
        CancellationToken cancellationToken = default);

    // 🔥 NUEVO: RM-05-01 - Método para asignar / reasignar técnico
    Task<AsignarTecnicoResponse> AsignarTecnicoAsync(
        int ordenCompletaId,
        AsignarTecnicoRequest request,
        int? usuarioId,
        CancellationToken cancellationToken = default);
}
