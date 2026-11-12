using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Mvc;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.Servicios;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Api;

public static class ServiciosEndpoints
{
    public static IEndpointRouteBuilder MapServiciosEndpoints(
        this IEndpointRouteBuilder app)
    {
        // OBTENER CATEGORÍAS
        app.MapGet("/api/servicios/categorias",
            async (
                [FromServices] IRegistroServicioAD registroServicioAD,
                CancellationToken cancellationToken) =>
            {
                var categorias =
                    await registroServicioAD.ObtenerCategoriasAsync(
                        cancellationToken);

                return Results.Ok(categorias);
            })
            .RequireAuthorization(
                CadisaPolicies.ServiceManagement);

        // LISTAR TODOS LOS SERVICIOS (activos e inactivos)
        app.MapGet("/api/servicios",
            async (
                [FromServices] IRegistroServicioAD registroServicioAD,
                CancellationToken cancellationToken) =>
                Results.Ok(await registroServicioAD.ObtenerServiciosAsync(cancellationToken)))
            .RequireAuthorization(
                CadisaPolicies.ServiceManagement);

        // OBTENER SERVICIOS ACTIVOS
        app.MapGet("/api/servicios/activos",
            async (
                [FromServices] IRegistroServicioAD registroServicioAD,
                CancellationToken cancellationToken) =>
            {
                var servicios =
                    await registroServicioAD
                        .ObtenerServiciosActivosAsync(
                            cancellationToken);

                return Results.Ok(
                    servicios.Select(
                        servicio => new
                        {
                            servicioId =
                                servicio.ServicioID,

                            codigo =
                                servicio.Codigo,

                            nombre =
                                servicio.Nombre,

                            unidadCobro =
                                servicio.UnidadCobro,

                            precioBase =
                                servicio.PrecioBase,

                            impuesto =
                                servicio.Impuesto,

                            tiempoEstimado =
                                servicio.TiempoEstimado
                        }));
            })
            .RequireAuthorization(
                CadisaPolicies.ServiceManagement);


        // REGISTRAR SERVICIO
        app.MapPost("/api/servicios",
            async (
                RegistrarServicioRequest request,
                [FromServices] RegistroServicioLogica registroServicioLogica,
                [FromServices] CadisaDbContext db,
                HttpContext http,
                [FromServices] IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(http))
                {
                    return Results.BadRequest(
                        new
                        {
                            mensaje = "La solicitud no es válida."
                        });
                }

                var resultado =
                    await registroServicioLogica.RegistrarAsync(
                        request,
                        cancellationToken);

                if (resultado.EsConflicto)
                {
                    return Results.Conflict(
                        new
                        {
                            mensaje = resultado.Mensaje,
                            errores = resultado.Errores
                        });
                }

                if (!resultado.EsExitoso)
                {
                    return Results.BadRequest(
                        new
                        {
                            mensaje = resultado.Mensaje,
                            errores = resultado.Errores
                        });
                }

                var actorId = int.TryParse(
                    http.User.FindFirstValue(ClaimTypes.NameIdentifier),
                    NumberStyles.None,
                    CultureInfo.InvariantCulture,
                    out var uid) ? uid : (int?)null;

                db.SecurityAudits.Add(new SecurityAudit
                {
                    ActorUserId = actorId,
                    Event = "ServicioRegistrado",
                    Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                        string.Create(
                            CultureInfo.InvariantCulture,
                            $"Entidad=Servicio;ServicioID={resultado.ServicioId};Codigo={resultado.Codigo};PrecioBase={request.PrecioBase:F2};Impuesto={request.Impuesto:F2}")),
                    AtUtc = DateTime.UtcNow
                });
                await db.SaveChangesAsync(cancellationToken);

                return Results.Created(
                    $"/api/servicios/{resultado.ServicioId}",
                    new
                    {
                        servicioId = resultado.ServicioId,
                        codigo = resultado.Codigo,
                        mensaje = resultado.Mensaje
                    });
            })
            .RequireAuthorization(
                CadisaPolicies.ServiceManagement);


        // OBTENER SERVICIO POR ID
        app.MapGet("/api/servicios/{servicioId:int}",
            async (
                int servicioId,
                [FromServices] ActualizarServicioLogica actualizarServicioLogica,
                [FromServices] IEstadoAD estadoAD,
                CancellationToken cancellationToken) =>
            {
                var servicio =
                    await actualizarServicioLogica.ObtenerPorIdAsync(
                        servicioId,
                        cancellationToken);

                if (servicio is null)
                {
                    return Results.NotFound(
                        new
                        {
                            mensaje = "El servicio no existe."
                        });
                }

                var estado =
                    await estadoAD.ObtenerEstadoPorIdAsync(
                        servicio.EstadoID,
                        cancellationToken);

                return Results.Ok(
                    new
                    {
                        servicioId = servicio.ServicioID,
                        codigo = servicio.Codigo,
                        nombre = servicio.Nombre,
                        descripcion = servicio.Descripcion,
                        categoriaServicioID =
                            servicio.CategoriaServicioID,
                        unidadCobro = servicio.UnidadCobro,
                        precioBase = servicio.PrecioBase,
                        impuesto = servicio.Impuesto,
                        estado =
                            estado?.NombreEstado
                            ?? string.Empty
                    });
            })
            .RequireAuthorization(
                CadisaPolicies.AdministratorOnly);


        // OBTENER SERVICIO POR CÓDIGO
        app.MapGet("/api/servicios/codigo/{codigo}",
            async (
                string codigo,
                [FromServices] ActualizarServicioLogica actualizarServicioLogica,
                [FromServices] IEstadoAD estadoAD,
                CancellationToken cancellationToken) =>
            {
                var servicio =
                    await actualizarServicioLogica.ObtenerPorCodigoAsync(
                        codigo,
                        cancellationToken);

                if (servicio is null)
                {
                    return Results.NotFound(
                        new
                        {
                            mensaje = "El servicio no existe."
                        });
                }

                var estado =
                    await estadoAD.ObtenerEstadoPorIdAsync(
                        servicio.EstadoID,
                        cancellationToken);

                return Results.Ok(
                    new
                    {
                        servicioId = servicio.ServicioID,
                        codigo = servicio.Codigo,
                        nombre = servicio.Nombre,
                        descripcion = servicio.Descripcion,
                        categoriaServicioID =
                            servicio.CategoriaServicioID,
                        unidadCobro = servicio.UnidadCobro,
                        precioBase = servicio.PrecioBase,
                        impuesto = servicio.Impuesto,
                        estado =
                            estado?.NombreEstado
                            ?? string.Empty
                    });
            })
            .RequireAuthorization(
                CadisaPolicies.AdministratorOnly);


        // ACTUALIZAR SERVICIO
        app.MapPut("/api/servicios/{servicioId:int}",
            async (
                int servicioId,
                ActualizarServicioRequest request,
                [FromServices] ActualizarServicioLogica actualizarServicioLogica,
                HttpContext http,
                [FromServices] IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(http))
                {
                    return Results.BadRequest(
                        new
                        {
                            mensaje = "La solicitud no es válida."
                        });
                }

                var usuarioIdTexto =
                    http.User.FindFirstValue(
                        ClaimTypes.NameIdentifier);

                if (!int.TryParse(
                    usuarioIdTexto,
                    out var usuarioId))
                {
                    return Results.Unauthorized();
                }

                var resultado =
                    await actualizarServicioLogica.ActualizarAsync(
                        servicioId,
                        request,
                        usuarioId,
                        cancellationToken);

                if (resultado.NoEncontrado)
                {
                    return Results.NotFound(
                        new
                        {
                            mensaje = resultado.Mensaje
                        });
                }

                if (resultado.Errores.Count > 0)
                {
                    return Results.BadRequest(
                        new
                        {
                            mensaje = resultado.Mensaje,
                            errores = resultado.Errores
                        });
                }

                if (!resultado.Actualizado)
                {
                    return Results.BadRequest(
                        new
                        {
                            mensaje = resultado.Mensaje
                        });
                }

                return Results.Ok(
                    new
                    {
                        mensaje = resultado.Mensaje,
                        cambios = resultado.Cambios
                    });
            })
            .RequireAuthorization(
                CadisaPolicies.AdministratorOnly);


        return app;
    }
}