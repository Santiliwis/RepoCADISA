using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IGenerarFacturaAD
{
    Task<GenerarFacturaResponse> GenerarAsync(int ordenCompletaId, int usuarioId, CancellationToken cancellationToken);
}
