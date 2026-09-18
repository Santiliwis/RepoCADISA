using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IEstadoAD
{
    Task<int> AgregarEstadoAsync(
        Estado estado,
        CancellationToken cancellationToken = default);

    Task<Estado?> ObtenerEstadoPorIdAsync(
        int estadoId,
        CancellationToken cancellationToken = default);

    Task<bool> EditarEstadoAsync(
        Estado estado,
        CancellationToken cancellationToken = default);
}