namespace SGO.CADISA.Application.Personas;

public interface IUsuarioAD
{
    Task<int> AgregarUsuarioAsync(
        Usuario usuario,
        CancellationToken cancellationToken = default);
}