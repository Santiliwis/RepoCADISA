using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IUsuarioAD
{
    Task<int> AgregarUsuarioAsync(
        Usuario usuario,
        CancellationToken cancellationToken = default);
    Task<bool> ActualizarContraseñaAsync(
        Usuario usuario,
        CancellationToken cancellationToken = default);
    Task<bool> ActualizarUsuarioAsync(
        Usuario usuario,
        CancellationToken cancellationToken = default);
    Task<Usuario?> ObtenerUsuarioPorIdAsync(
        int usuarioId,
        CancellationToken cancellationToken = default);

    Task<string?> ObtenerPasswordHashAsync(
        int usuarioId,
        CancellationToken cancellationToken = default);
}