namespace SGO.CADISA.Application.Personas;

public interface IPersonaAD
{
    Task<string> AgregarPersonaAsync(
        Persona persona,
        CancellationToken cancellationToken = default);
}