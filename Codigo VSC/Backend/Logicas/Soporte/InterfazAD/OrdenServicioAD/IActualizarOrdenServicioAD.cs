using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IActualizarOrdenServicioAD
{
    Task<ResultadoActualizarOrdenServicio> ActualizarAsync(
        int ordenCompletaId,
        ActualizarOrdenServicioRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default);
}
