using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.InterfazAD;

public interface IClienteCatalogosAD
{
    Task<List<Provincia>> ObtenerProvinciasAsync(
        CancellationToken cancellationToken = default);

    Task<List<Canton>> ObtenerCantonesPorProvinciaAsync(
        int provinciaId,
        CancellationToken cancellationToken = default);

    Task<List<Distrito>> ObtenerDistritosPorCantonAsync(
        int cantonId,
        CancellationToken cancellationToken = default);

    Task<List<TipoPago>> ObtenerTiposPagoAsync(
        CancellationToken cancellationToken = default);
}