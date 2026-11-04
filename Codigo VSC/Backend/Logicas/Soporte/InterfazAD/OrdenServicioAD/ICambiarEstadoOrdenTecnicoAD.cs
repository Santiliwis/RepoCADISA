
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface ICambiarEstadoOrdenTecnicoAD
{
    Task<CambiarEstadoOrdenTecnicoResponse> CambiarAsync(
        int ordenCompletaId,
        int usuarioId,
        CambiarEstadoOrdenTecnicoRequest request,
        CancellationToken cancellationToken = default);
}
