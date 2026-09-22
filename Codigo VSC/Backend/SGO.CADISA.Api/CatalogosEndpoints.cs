using SGO.CADISA.Application.InterfazAD;

namespace SGO.CADISA.Api;

public static class CatalogosEndpoints
{
    public static IEndpointRouteBuilder MapCatalogosEndpoints(
        this IEndpointRouteBuilder app)
    {
        app.MapGet("/api/catalogos/provincias", async (
            IClienteCatalogosAD catalogosAD,
            CancellationToken cancellationToken) =>
        {
            var provincias =
                await catalogosAD.ObtenerProvinciasAsync(
                    cancellationToken);

            return Results.Ok(provincias);
        });

        app.MapGet("/api/catalogos/cantones", async (
            int provinciaId,
            IClienteCatalogosAD catalogosAD,
            CancellationToken cancellationToken) =>
        {
            var cantones =
                await catalogosAD.ObtenerCantonesPorProvinciaAsync(
                    provinciaId,
                    cancellationToken);

            return Results.Ok(cantones);
        });

        app.MapGet("/api/catalogos/distritos", async (
            int cantonId,
            IClienteCatalogosAD catalogosAD,
            CancellationToken cancellationToken) =>
        {
            var distritos =
                await catalogosAD.ObtenerDistritosPorCantonAsync(
                    cantonId,
                    cancellationToken);

            return Results.Ok(distritos);
        });

        app.MapGet("/api/catalogos/tipos-pago", async (
            IClienteCatalogosAD catalogosAD,
            CancellationToken cancellationToken) =>
        {
            var tiposPago =
                await catalogosAD.ObtenerTiposPagoAsync(
                    cancellationToken);

            return Results.Ok(tiposPago);
        });

        return app;
    }
}