using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IRegistrarPagoAD
{
    Task<RegistrarPagoResponse> RegistrarAsync(int facturaId, RegistrarPagoRequest request, int usuarioId, CancellationToken cancellationToken);
}
