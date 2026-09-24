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

        if (string.IsNullOrWhiteSpace(filtro.Termino))
        {
            return new ResultadoBusquedaClientes
            {
                Clientes = [],
                Pagina = filtro.Pagina,
                TamanoPagina = filtro.TamanoPagina,
                TotalRegistros = 0,
                TotalPaginas = 0,
                CoincidenciaExacta = false
            };
        }

        return await busquedaClienteAD.BuscarAsync(
            filtro,
            cancellationToken);
    }
}