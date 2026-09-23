using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IPersonaAD
{
    Task<string> AgregarPersonaAsync(
        Persona persona,
        CancellationToken cancellationToken = default);

    Task<Persona?> ObtenerPorCedulaAsync(
        string cedula,
        CancellationToken cancellationToken = default);

    Task<bool> EditarPersonaAsync(
        Persona persona,
        CancellationToken cancellationToken = default);
}