namespace SGO.CADISA.Application.InterfazLN;

public interface IUsuarioLN
{
    Task<bool> ComprobarContraseñaAsync(
        int usuarioId,
        string contraseñaIngresada,
        CancellationToken cancellationToken = default);
}