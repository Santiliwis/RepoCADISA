using SGO.CADISA.Application.Logicas;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class ClientesEndpoints
{
    public static IEndpointRouteBuilder MapClientesEndpoints(
        this IEndpointRouteBuilder app)
    {
        app.MapPost("/api/clientes", async (
            RegistrarClienteRequest request,
            RegistroClienteLogica registroClienteLogica,
            CancellationToken cancellationToken) =>
        {
            var resultado =
                await registroClienteLogica.RegistrarAsync(
                    request,
                    cancellationToken);

            if (resultado.EsConflicto)
            {
                return Results.Conflict(new
                {
                    mensaje = resultado.Mensaje
                });
            }

            if (!resultado.EsExitoso)
            {
                return Results.BadRequest(new
                {
                    mensaje = resultado.Mensaje
                });
            }

            var clienteId = resultado.ClienteId!.Value;

            return Results.Created(
                $"/api/clientes/{clienteId}",
                new
                {
                    clienteId,
                    mensaje = resultado.Mensaje
                });
        });

        return app;
    }
}