using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IActualizarClienteAD
{
    Task<ClienteBusquedaResultado?> ObtenerPorIdAsync(
        int clienteId,
        CancellationToken cancellationToken = default);

    Task<bool> ExisteIdentificacionEnOtroClienteAsync(
        int clienteId,
        string identificacion,
        CancellationToken cancellationToken = default);

    Task<List<CambioCliente>?> ActualizarAsync(
        int clienteId,
        ActualizarClienteRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default);
}