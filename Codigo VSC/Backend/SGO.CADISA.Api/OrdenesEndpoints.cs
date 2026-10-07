using System.Globalization;
using System.Security.Claims;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.LogicaNegocio.Ordenes;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Api;

public static class OrdenesEndpoints
{
    public static void MapOrdenesEndpoints(this WebApplication app)
    {
        var grupo = app.MapGroup("/api/ordenes");

        grupo.MapPost("/", async (
            CrearOrdenServicioRequest request,
            CrearOrdenServicioLogica logica,
            CancellationToken cancellationToken) =>
        {
            var resultado = await logica.CrearAsync(request, cancellationToken);
            if (!resultado.Exitoso) return Results.BadRequest(resultado);
            return Results.Created(
                $"/api/ordenes/{resultado.OrdenCompletaID}", resultado);
        });

        grupo.MapGet("/{ordenId:int}", async (
            int ordenId,
            ExportarOrdenServicioLogica logica,
            CancellationToken cancellationToken) =>
        {
            var orden = await logica.ObtenerAsync(ordenId, cancellationToken);
            return orden is null
                ? Results.NotFound(new { mensaje = "La orden no existe." })
                : Results.Ok(orden);
        })
        .RequireAuthorization(CadisaPolicies.AdministratorOnly);

        grupo.MapGet("/{ordenId:int}/exportar", async (
            int ordenId,
            ExportarOrdenServicioLogica logica,
            IOrdenPdfGenerator pdfGenerator,
            HttpContext http,
            CadisaDbContext db,
            CancellationToken cancellationToken) =>
        {
            var orden = await logica.ObtenerAsync(ordenId, cancellationToken);
            if (orden is null)
                return Results.NotFound(new { mensaje = "La orden no existe." });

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
}
