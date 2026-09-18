using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IPersonaAD
{
    Task<string> AgregarPersonaAsync(
        Persona persona,
        CancellationToken cancellationToken = default);
}