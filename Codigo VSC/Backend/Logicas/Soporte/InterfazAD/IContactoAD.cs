using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface ICorreoAD
{
    Task<int> AgregarCorreoAsync(
        Correo correo,
        CancellationToken cancellationToken = default);
        Task<bool> EditarCorreoAsync(
        Correo correo,
        CancellationToken cancellationToken = default);
}

public interface ITelefonoAD
{
    Task<string> AgregarTelefonoAsync(
        Telefono telefono,
        CancellationToken cancellationToken = default);

    Task<Telefono?> ObtenerTelefonoPorNumeroAsync(
        string numero,
        CancellationToken cancellationToken = default);

    Task<bool> EditarTelefonoAsync(
        Telefono telefono,
        CancellationToken cancellationToken = default);
}