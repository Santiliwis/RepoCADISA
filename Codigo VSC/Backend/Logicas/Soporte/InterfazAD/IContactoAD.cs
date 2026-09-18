namespace SGO.CADISA.Application.Personas;

public interface ICorreoAD
{
    Task<int> AgregarCorreoAsync(
        Correo correo,
        CancellationToken cancellationToken = default);
}

public interface ITelefonoAD
{
    Task<string> AgregarTelefonoAsync(
        Telefono telefono,
        CancellationToken cancellationToken = default);
}