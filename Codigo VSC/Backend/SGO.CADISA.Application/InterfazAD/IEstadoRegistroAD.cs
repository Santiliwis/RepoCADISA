using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IEstadoRegistroAD
{
    Task<CambioEstadoRegistroResponse> CambiarAsync(
        TipoRegistro tipo,
        int id,
        CambiarEstadoRegistroRequest request,
        int actorUsuarioId,
        CancellationToken cancellationToken);
}
