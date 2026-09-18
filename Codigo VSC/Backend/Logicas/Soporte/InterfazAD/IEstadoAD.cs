namespace SGO.CADISA.Application.Personas;

public interface IEstadoAD
{
    Task<int> AgregarEstadoAsync(
        Estado estado,
        CancellationToken cancellationToken = default);
}