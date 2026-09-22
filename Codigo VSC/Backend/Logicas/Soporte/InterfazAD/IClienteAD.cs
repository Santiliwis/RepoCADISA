using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IClienteAD
{
    Task<int> AgregarClienteAsync(
        Cliente cliente,
        CancellationToken cancellationToken = default);

    Task<Cliente?> ObtenerClientePorCedulaAsync(
        string cedula,
        CancellationToken cancellationToken = default);

    Task<Cliente?> ObtenerClientePorIdAsync(
        int clienteId,
        CancellationToken cancellationToken = default);
}