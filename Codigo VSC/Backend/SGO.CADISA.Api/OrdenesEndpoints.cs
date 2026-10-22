using System.Globalization;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazServicios;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Mvc;
using SGO.CADISA.Application.LogicaNegocio.Ordenes;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Api;

public static class OrdenesEndpoints
{
    private const int TamanoPaginaMaximo = 100;

    public static void MapOrdenesEndpoints(this WebApplication app)
    {
        // Dos grupos separados: RequireAuthorization devuelve el mismo grupo, así que
        // aplicarlo dos veces sobre uno exigiría ambas políticas y bloquearía al Técnico.
        var lectura = app.MapGroup("/api/ordenes")
            .RequireAuthorization(CadisaPolicies.OrderRead);
        var gestion = app.MapGroup("/api/ordenes")
            .RequireAuthorization(CadisaPolicies.OrderManagement);

        lectura.MapGet(
            "/",
            async Task<IResult> (
                [AsParameters] ObtenerOrdenServicioRequest request,
                ClaimsPrincipal principal,
                MostrarOrdenservicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                if (!PaginaValida(request))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = $"La página debe ser positiva y el tamaño debe estar entre 1 y {TamanoPaginaMaximo}."
                    });
                }

                var tecnico = await ResolverTecnicoAsync(
                    principal,
                    logica,
                    cancellationToken);
                if (tecnico.Prohibido)
                {
                    return Results.Forbid();
                }

                var resultado = await logica.ListAsync(
                    request,
                    tecnico.EmpleadoId,
                    cancellationToken);
                return Results.Ok(resultado);
            });

        lectura.MapGet(
            "/{ordenCompletaId:int}/detalle",
            async Task<IResult> (
                int ordenCompletaId,
                ClaimsPrincipal principal,
                MostrarOrdenservicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                var tecnico = await ResolverTecnicoAsync(
                    principal,
                    logica,
                    cancellationToken);
                if (tecnico.Prohibido)
                {
                    return Results.Forbid();
                }

                var detalle = await logica.ObtenerDetalleAsync(
                    ordenCompletaId,
                    tecnico.EmpleadoId,
                    cancellationToken);
                return detalle is null
                    ? Results.NotFound(new { mensaje = "No se encontró la orden de servicio." })
                    : Results.Ok(detalle);
            });

        // Estados reales de la categoría «Ordenes» para el filtro del listado (RM-04-05).
        lectura.MapGet(
            "/estados",
            async Task<IResult> (
                CadisaDbContext db,
                CancellationToken cancellationToken) =>
            {
                var estados = await (
                    from estado in db.Estados.AsNoTracking()
                    join categoria in db.StateCategories.AsNoTracking()
                        on estado.CategoriaEstadoID equals categoria.Id
                    where categoria.Name == "Ordenes"
                    orderby estado.EstadoID
                    select estado.NombreEstado
                ).ToListAsync(cancellationToken);

                return Results.Ok(estados);
            });

        gestion.MapGet(
            "/buscar",
            async Task<IResult> (
                string? numeroOrden,
                MostrarOrdenservicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                if (string.IsNullOrWhiteSpace(numeroOrden))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "Indique el número de orden que desea buscar."
                    });
                }

                var orden = await logica.BuscarPorNumeroAsync(
                    numeroOrden.Trim(),
                    cancellationToken);
                return orden is null
                    ? Results.NotFound(new { mensaje = "No se encontró la orden de servicio." })
                    : Results.Ok(orden);
            });

        // 🔥 RM-05-01: Obtener técnicos desde la tabla Usuario
        gestion.MapGet(
            "/tecnicos-disponibles",
            async Task<IResult> (
                CadisaDbContext db,
                CancellationToken cancellationToken) =>
            {
                var tecnicos = await (
                    from usuario in db.Users.AsNoTracking()
                    join rol in db.Roles.AsNoTracking()
                        on usuario.RoleId equals rol.Id
                    where usuario.EmployeeId != null
                    orderby usuario.Name
                    select new
                    {
                        empleadoId = usuario.EmployeeId!.Value,
                        nombre = usuario.Name
                    }
                ).ToListAsync(cancellationToken);

                return Results.Ok(tecnicos);
            });

        gestion.MapPost(
            "/",
            async Task<IResult> (
                CrearOrdenServicioRequest request,
                CrearOrdenServicioLogica logica,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad de la solicitud no es válido."
                    });
                }

                var resultado = await logica.CrearAsync(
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

        gestion.MapPut(
            "/{ordenCompletaId:int}",
            async Task<IResult> (
                int ordenCompletaId,
                ActualizarOrdenServicioRequest request,
                ClaimsPrincipal principal,
                ModificarOrdenServicioLogica logica,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad de la solicitud no es válido."
                    });
                }

                if (!int.TryParse(
                    principal.FindFirstValue(ClaimTypes.NameIdentifier),
                    NumberStyles.None,
                    CultureInfo.InvariantCulture,
                    out var usuarioId))
                {
                    return Results.Forbid();
                }

                var resultado = await logica.ActualizarAsync(
                    ordenCompletaId,
                    request,
                    usuarioId,
                    cancellationToken);

                return resultado.EstadoResultado switch
                {
                    EstadoResultadoActualizarOrden.Actualizada =>
                        Results.Ok(resultado.Respuesta),
                    EstadoResultadoActualizarOrden.NoEncontrada =>
                        Results.NotFound(new { mensaje = resultado.Mensaje }),
                    EstadoResultadoActualizarOrden.NoEditable =>
                        Results.Conflict(new { mensaje = resultado.Mensaje }),
                    _ => Results.BadRequest(new
                    {
                        mensaje = resultado.Mensaje,
                        errores = resultado.Errores
                    })
                };
            });

        // 🔥 RM-05-01: Asignar / Reasignar técnico
        gestion.MapPost(
            "/{ordenCompletaId:int}/asignar-tecnico",
            async Task<IResult> (
                int ordenCompletaId,
                AsignarTecnicoRequest request,
                ClaimsPrincipal principal,
                MostrarOrdenservicioLogica logica,
                HttpContext httpContext,
                IAntiforgery antiforgery,
                CancellationToken cancellationToken) =>
            {
                if (!await antiforgery.IsRequestValidAsync(httpContext))
                {
                    return Results.BadRequest(new
                    {
                        mensaje = "El token de seguridad de la solicitud no es válido."
                    });
                }

                if (!int.TryParse(
                    principal.FindFirstValue(ClaimTypes.NameIdentifier),
                    NumberStyles.None,
                    CultureInfo.InvariantCulture,
                    out var usuarioId))
                {
                    return Results.Forbid();
                }

                var resultado = await logica.AsignarTecnicoAsync(
                    ordenCompletaId,
                    request,
                    usuarioId,
                    cancellationToken);

                if (!resultado.Exitoso)
                {
                    return Results.BadRequest(resultado);
                }

                return Results.Ok(resultado);
            });

        lectura.MapGet(
            "/{ordenId:int}",
            async Task<IResult> (
                int ordenId,
                ExportarOrdenServicioLogica logica,
                CancellationToken cancellationToken) =>
            {
                var orden = await logica.ObtenerAsync(
                    ordenId,
                    cancellationToken);
                return orden is null
                    ? Results.NotFound(new { mensaje = "La orden no existe." })
                    : Results.Ok(orden);
            })
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);

        lectura.MapGet(
            "/{ordenId:int}/exportar",
            async Task<IResult> (
                int ordenId,
                ExportarOrdenServicioLogica logica,
                IOrdenPdfGenerator pdfGenerator,
                HttpContext http,
                CadisaDbContext db,
                CancellationToken cancellationToken) =>
            {
                var orden = await logica.ObtenerAsync(
                    ordenId,
                    cancellationToken);
                if (orden is null)
                {
                    return Results.NotFound(new { mensaje = "La orden no existe." });
                }

                var pdf = pdfGenerator.Generar(orden);

                db.SecurityAudits.Add(new SecurityAudit
                {
                    UserId = int.Parse(
                        http.User.FindFirstValue(ClaimTypes.NameIdentifier)!,
                        CultureInfo.InvariantCulture),
                    Event = "OrdenExportada",
                    Detail = $"OrdenId={ordenId};Formato=PDF"
                });
                await db.SaveChangesAsync(cancellationToken);

                return Results.File(
                    pdf,
                    contentType: "application/pdf",
                    fileDownloadName: $"orden-{orden.Numero}.pdf");
            })
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);
    }

    private static bool PaginaValida(ObtenerOrdenServicioRequest request) =>
        request.Pagina > 0
        && request.TamanoPagina is > 0 and <= TamanoPaginaMaximo
        && (long)(request.Pagina - 1) * request.TamanoPagina <= int.MaxValue;

    private static async Task<(bool Prohibido, int? EmpleadoId)> ResolverTecnicoAsync(
        ClaimsPrincipal principal,
        MostrarOrdenservicioLogica logica,
        CancellationToken cancellationToken)
    {
        if (!principal.IsInRole(CadisaRoles.Tecnico))
        {
            return (false, null);
        }

        if (!int.TryParse(
            principal.FindFirstValue(ClaimTypes.NameIdentifier),
            NumberStyles.None,
            CultureInfo.InvariantCulture,
            out var usuarioId))
        {
            return (true, null);
        }

        var empleadoId = await logica.ObtenerEmpleadoIdAsync(
            usuarioId,
            cancellationToken);
        return (empleadoId is null, empleadoId);
    }
}
