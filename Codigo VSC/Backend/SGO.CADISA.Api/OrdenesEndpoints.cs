using SGO.CADISA.Application.LogicaNegocio.Ordenes;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class OrdenesEndpoints
{
    public static void MapOrdenesEndpoints(
        this WebApplication app)
    {
        var grupo = app.MapGroup("/api/ordenes");

        grupo.MapPost(
            "/",
            async (
                CrearOrdenServicioRequest request,
                CrearOrdenServicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                var resultado =
                    await logica.CrearAsync(
                        request,
                        cancellationToken);

                if (!resultado.Exitoso)
                {
                    return Results.BadRequest(resultado);
                }

                return Results.Created(
                    $"/api/ordenes/{resultado.OrdenCompletaID}",
                    resultado);
            });
    }
}