using Microsoft.AspNetCore.Antiforgery;
using SGO.CADISA.Application.Logicas;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class ClientesEndpoints
{
    public static IEndpointRouteBuilder MapClientesEndpoints(
        this IEndpointRouteBuilder app)
    {

        //REGISTRAR CLIENTE
        app.MapPost("/api/clientes", async (
            RegistrarClienteRequest request,
            RegistroClienteLogica registroClienteLogica,
            HttpContext http,
            IAntiforgery antiforgery,
            CancellationToken cancellationToken) =>
        {
            try { await antiforgery.ValidateRequestAsync(http); }
            catch (AntiforgeryValidationException) { return Results.BadRequest(); }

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
        }).RequireAuthorization(policy => policy.RequireRole("Administrador"));

        //BUSCAR CLIENTES
        app.MapGet("/api/clientes/buscar", async (
            string? termino,
            int? pagina,
            int? tamanoPagina,
            BusquedaClienteLogica busquedaClienteLogica,
            CancellationToken cancellationToken) =>
        {
            var filtro = new BuscarClientesFiltro
            {
                Termino = termino ?? string.Empty,
                Pagina = pagina ?? 1,
                TamanoPagina = tamanoPagina ?? 10
            };

            var resultado =
                await busquedaClienteLogica.BuscarAsync(
                    filtro,
                    cancellationToken);

            return Results.Ok(resultado);
        }).RequireAuthorization(policy => policy.RequireRole("Administrador", "Operaciones"));

        //BUSCAR CLIENTES
        app.MapGet("/api/clientes/buscar", async (
            string? termino,
            int? pagina,
            int? tamanoPagina,
            BusquedaClienteLogica busquedaClienteLogica,
            CancellationToken cancellationToken) =>
        {
            var filtro = new BuscarClientesFiltro
            {
                Termino = termino ?? string.Empty,
                Pagina = pagina ?? 1,
                TamanoPagina = tamanoPagina ?? 10
            };

            var resultado =
                await busquedaClienteLogica.BuscarAsync(
                    filtro,
                    cancellationToken);

            return Results.Ok(resultado);
        });

        return app;
    }
}
