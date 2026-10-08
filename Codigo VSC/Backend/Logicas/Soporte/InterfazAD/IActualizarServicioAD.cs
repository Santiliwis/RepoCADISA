using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IActualizarServicioAD
{
    Task<Servicio?> ObtenerPorIdAsync(
        int servicioId,
        CancellationToken cancellationToken = default);

    Task<Servicio?> ObtenerPorCodigoAsync(
        string codigo,
        CancellationToken cancellationToken = default);

    Task<bool> ExisteCategoriaAsync(
        int categoriaServicioId,
        CancellationToken cancellationToken = default);

    Task<int?> ObtenerEstadoServicioAsync(
        string nombreEstado,
        CancellationToken cancellationToken = default);

    Task<List<CambioServicio>?> ActualizarAsync(
        int servicioId,
        ActualizarServicioRequest request,
        int estadoId,
        int usuarioId,
        CancellationToken cancellationToken = default);
}