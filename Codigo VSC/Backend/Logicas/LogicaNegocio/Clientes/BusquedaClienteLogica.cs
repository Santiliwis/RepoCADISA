using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.Logicas;

public sealed class BusquedaClienteLogica(
    IBusquedaClienteAD busquedaClienteAD)
{
    public async Task<ResultadoBusquedaClientes> BuscarAsync(
        BuscarClientesFiltro filtro,
        CancellationToken cancellationToken = default)
    {
        filtro.Termino =
            (filtro.Termino ?? string.Empty).Trim();

        if (filtro.Pagina <= 0)
        {
            filtro.Pagina = 1;
        }

        if (filtro.TamanoPagina <= 0)
        {
            filtro.TamanoPagina = 10;
        }

        if (filtro.TamanoPagina > 50)
        {
            filtro.TamanoPagina = 50;
        }

        // Sin término se listan todos los clientes (pantalla de listado), con paginación.
        return await busquedaClienteAD.BuscarAsync(
            filtro,
            cancellationToken);
    }
}