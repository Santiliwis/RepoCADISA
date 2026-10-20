using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface ICrearOrdenServicioAD
{
    Task<ResultadoCrearOrdenServicio> CrearAsync(
        CrearOrdenServicioRequest request,
        CancellationToken cancellationToken = default);

}