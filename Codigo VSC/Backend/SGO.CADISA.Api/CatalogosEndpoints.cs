using SGO.CADISA.Application.InterfazAD;

namespace SGO.CADISA.Api;

public static class CatalogosEndpoints
{
    public static IEndpointRouteBuilder MapCatalogosEndpoints(
        this IEndpointRouteBuilder app)
    {
        var catalogos = app.MapGroup("/api/catalogos")
            .RequireAuthorization(policy => policy.RequireRole("Administrador", "Operaciones"));

        catalogos.MapGet("/provincias", async (
            IClienteCatalogosAD catalogosAD,
            CancellationToken cancellationToken) =>
        {
            var provincias =
                await catalogosAD.ObtenerProvinciasAsync(
                    cancellationToken);

            return Results.Ok(provincias);
        });

        catalogos.MapGet("/cantones", async (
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

        catalogos.MapGet("/distritos", async (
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

        catalogos.MapGet("/tipos-pago", async (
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
