using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IRegistroClienteAD
{
    Task<bool> ExisteClientePorIdentificacionAsync(
        string identificacion,
        int tipoClienteId,
        CancellationToken cancellationToken = default);

    Task<int> RegistrarPersonaFisicaAsync(
        Persona persona,
        Telefono telefono,
        Correo correo,
        Direccion direccion,
        Cliente cliente,
        CancellationToken cancellationToken = default);

    Task<int> RegistrarPersonaJuridicaAsync(
        Empresa empresa,
        Telefono telefono,
        Correo correo,
        Direccion direccion,
        Cliente cliente,
        CancellationToken cancellationToken = default);

    // Estado «Activo» de la categoría Cliente (no el 1, que es «Pendiente» de Acceso).
    Task<int?> ObtenerEstadoActivoClienteAsync(
        CancellationToken cancellationToken = default);

    Task<bool> ExisteDistritoAsync(
        int distritoId,
        CancellationToken cancellationToken = default);

    Task<bool> ExisteTipoPagoAsync(
        int tipoPagoId,
        CancellationToken cancellationToken = default);
}
