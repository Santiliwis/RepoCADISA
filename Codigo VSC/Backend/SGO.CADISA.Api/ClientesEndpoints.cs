using System.Security.Claims;
using Microsoft.AspNetCore.Antiforgery;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.LogicaNegocio.Clientes;
using SGO.CADISA.Application.Logicas;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

public static class ClientesEndpoints
{
    public static IEndpointRouteBuilder MapClientesEndpoints(
        this IEndpointRouteBuilder app)
    {
        // REGISTRAR CLIENTE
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
                // Devuelve errores por campo cuando existen
                if (resultado.Errores.Count > 0)
                {
                    return Results.BadRequest(new
                    {
                        mensaje = resultado.Mensaje,
                        errores = resultado.Errores
                    });
                }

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
        }).RequireAuthorization(CadisaPolicies.AdministratorOnly);

        // BUSCAR CLIENTES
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
        }).RequireAuthorization(CadisaPolicies.ClientManagement);

        // OBTENER EXPEDIENTE
        app.MapGet("/api/clientes/{clienteId:int}", async (
            int clienteId,
            ActualizarClienteLogica actualizarClienteLogica,
            CancellationToken cancellationToken) =>
        {
            var cliente =
                await actualizarClienteLogica.ObtenerPorIdAsync(
                    clienteId,
                    cancellationToken);

            if (cliente is null)
            {
                return Results.NotFound(new
                {
                    mensaje = "El expediente del cliente no existe."
                });
            }

            return Results.Ok(cliente);
        }).RequireAuthorization(CadisaPolicies.ClientManagement);

        // ACTUALIZAR CLIENTE
        app.MapPut("/api/clientes/{clienteId:int}", async (
            int clienteId,
            ActualizarClienteRequest request,
            ActualizarClienteLogica actualizarClienteLogica,
            HttpContext http,
            IAntiforgery antiforgery,
            CancellationToken cancellationToken) =>
        {
            try
            {
                await antiforgery.ValidateRequestAsync(http);
            }
            catch (AntiforgeryValidationException)
            {
                return Results.BadRequest(new
                {
                    mensaje = "La solicitud no es válida."
                });
            }

            var usuarioIdTexto =
                http.User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (!int.TryParse(usuarioIdTexto, out var usuarioId))
            {
                return Results.Unauthorized();
            }

            var resultado =
                await actualizarClienteLogica.ActualizarAsync(
                    clienteId,
                    request,
                    usuarioId,
                    cancellationToken);

            if (resultado.NoEncontrado)
            {
                return Results.NotFound(new { mensaje = resultado.Mensaje });
            }

            if (resultado.Errores.Count > 0)
            {
                return Results.BadRequest(new
                {
                    mensaje = resultado.Mensaje,
                    errores = resultado.Errores
                });
            }

            if (!resultado.EsExitoso)
            {
                return Results.BadRequest(new { mensaje = resultado.Mensaje });
            }

            return Results.Ok(new
            {
                mensaje = resultado.Mensaje,
                cambios = resultado.Cambios
            });
        }).RequireAuthorization(CadisaPolicies.AdministratorOnly);

        return app;
    }
}
