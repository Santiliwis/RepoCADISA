using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Antiforgery;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.LogicaNegocio.Clientes;
using SGO.CADISA.Application.Logicas;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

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
            CadisaDbContext db,
            HttpContext http,
            IAntiforgery antiforgery,
            CancellationToken cancellationToken) =>
        {
            if (!await antiforgery.IsRequestValidAsync(http)) return Results.BadRequest();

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
            var actorId = int.TryParse(
                http.User.FindFirstValue(ClaimTypes.NameIdentifier),
                NumberStyles.None,
                CultureInfo.InvariantCulture,
                out var uid) ? uid : (int?)null;

            db.SecurityAudits.Add(new SecurityAudit
            {
                ActorUserId = actorId,
                Event = "ClienteRegistrado",
                Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                    $"Entidad=Cliente;ClienteID={clienteId};Tipo={request.TipoClienteID};Identificacion={request.Cedula?.Trim()}"),
                AtUtc = DateTime.UtcNow
            });
            await db.SaveChangesAsync(cancellationToken);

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
            int? tipo,
            string? estado,
            BusquedaClienteLogica busquedaClienteLogica,
            CancellationToken cancellationToken) =>
        {
            var filtro = new BuscarClientesFiltro
            {
                Termino = termino ?? string.Empty,
                Pagina = pagina ?? 1,
                TamanoPagina = tamanoPagina ?? 10,
                TipoClienteId = tipo is 1 or 2 ? tipo : null,
                Estado = estado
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
            if (!await antiforgery.IsRequestValidAsync(http))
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
