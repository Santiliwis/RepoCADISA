using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IObservacionOrdenAD
{
    // Registrar observación y fotografías.
    Task<ObservacionOrdenResponse?> RegistrarAsync(
        int ordenCompletaId,
        int usuarioId,
        string texto,
        DateOnly fechaObservacion,
        IReadOnlyList<FotoObservacionOrden> fotografias,
        CancellationToken cancellationToken = default);

    // Consultar historial de observaciones.
    Task<IReadOnlyList<ObservacionOrdenResponse>?> ListarAsync(
        int ordenCompletaId,
        int usuarioId,
        CancellationToken cancellationToken = default);

    // Obtener una fotografía autorizada.
    Task<FotoObservacionOrden?> ObtenerFotoAsync(
        int ordenCompletaId,
        int fotoId,
        int usuarioId,
        CancellationToken cancellationToken = default);
}
