using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IRegistroServicioAD
{
    Task<bool> ExisteCodigoAsync(
        string codigo,
        CancellationToken cancellationToken = default);

    // Códigos numéricos registrados, para calcular el siguiente.
    Task<List<string>> ObtenerCodigosAsync(
        CancellationToken cancellationToken = default);

    Task<bool> ExisteCategoriaAsync(
        int categoriaServicioId,
        CancellationToken cancellationToken = default);

    Task<int?> ObtenerEstadoActivoServicioAsync(
        CancellationToken cancellationToken = default);

    Task<List<CategoriaServicio>> ObtenerCategoriasAsync(
        CancellationToken cancellationToken = default);

    Task<int> RegistrarAsync(
        Servicio servicio,
        CancellationToken cancellationToken = default);
    Task<List<Servicio>> ObtenerServiciosActivosAsync(
CancellationToken cancellationToken = default);

    Task<List<ServicioListado>> ObtenerServiciosAsync(
        CancellationToken cancellationToken = default);
}