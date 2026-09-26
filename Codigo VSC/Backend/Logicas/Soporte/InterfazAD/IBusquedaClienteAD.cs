using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IBusquedaClienteAD
{
    Task<ResultadoBusquedaClientes> BuscarAsync(
        BuscarClientesFiltro filtro,
        CancellationToken cancellationToken = default);
}