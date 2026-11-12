using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Mvc;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api;

// EP-10 Administración y mantenimiento de datos. Solo el Administrador.
public static class AdministracionEndpoints
{
    private const string ContentTypeExcel =
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

    public static IEndpointRouteBuilder MapAdministracionEndpoints(this IEndpointRouteBuilder app)
    {
        var grupo = app.MapGroup("/api/administracion")
            .RequireAuthorization(CadisaPolicies.AdministratorOnly);

        // RM-10-01: plantilla autorizada para importar clientes históricos desde Excel.
        grupo.MapGet("/importaciones/clientes/plantilla", () =>
        {
            var bytes = ReglasImportacionClientes.GenerarPlantillaExcel();
            return Results.File(bytes, ContentTypeExcel, "plantilla-clientes-cadisa.xlsx");
        });

        // RM-10-01 (escenario 1): prevalidación del archivo sin modificar la base de datos.
        grupo.MapPost("/importaciones/clientes/validar", async (
            HttpContext httpContext,
            IAntiforgery antiforgery,
            [FromServices] IImportacionClientesAD importacionAD,
            CancellationToken cancellationToken) =>
        {
            if (!await antiforgery.IsRequestValidAsync(httpContext))
                return Results.BadRequest(new { mensaje = "El token de seguridad no es válido." });

            var (error, nombre, bytes) = await LeerArchivoExcelAsync(httpContext.Request, cancellationToken);
            if (error is not null)
                return Results.BadRequest(new { mensaje = error });

            var resultado = await importacionAD.ValidarAsync(nombre, bytes, cancellationToken);
            return Results.Ok(resultado);
        }).DisableAntiforgery();

        // RM-10-01 (escenarios 2 y 3): importación transaccional o rechazo completo con reporte.
        grupo.MapPost("/importaciones/clientes/importar", async (
            HttpContext httpContext,
            ClaimsPrincipal principal,
            IAntiforgery antiforgery,
            [FromServices] IImportacionClientesAD importacionAD,
            CancellationToken cancellationToken) =>
        {
            if (!await antiforgery.IsRequestValidAsync(httpContext))
                return Results.BadRequest(new { mensaje = "El token de seguridad no es válido." });

            if (!int.TryParse(principal.FindFirstValue(ClaimTypes.NameIdentifier), NumberStyles.None,
                    CultureInfo.InvariantCulture, out var actorId))
                return Results.Forbid();

            var (error, nombre, bytes) = await LeerArchivoExcelAsync(httpContext.Request, cancellationToken);
            if (error is not null)
                return Results.BadRequest(new { mensaje = error });

            var nombreUsuario = principal.FindFirstValue(ClaimTypes.Name)
                ?? principal.FindFirstValue(ClaimTypes.Email)
                ?? $"Usuario #{actorId}";

            var resultado = await importacionAD.ImportarAsync(
                nombre,
                bytes,
                actorId,
                nombreUsuario,
                cancellationToken);

            if (resultado.TieneErroresCriticos || resultado.Resumen is null)
                return Results.UnprocessableEntity(resultado);

            return Results.Ok(resultado);
        }).DisableAntiforgery();

        // RM-10-02: activar o desactivar usuarios, clientes y técnicos.
        grupo.MapPut("/registros/{tipo}/{id:int}/estado", async (
            string tipo,
            int id,
            CambiarEstadoRegistroRequest request,
            ClaimsPrincipal principal,
            [FromServices] IEstadoRegistroAD ad,
            HttpContext httpContext,
            IAntiforgery antiforgery,
            CancellationToken cancellationToken) =>
        {
            if (!await antiforgery.IsRequestValidAsync(httpContext))
                return Results.BadRequest(new { mensaje = "El token de seguridad no es válido." });

            if (!int.TryParse(principal.FindFirstValue(ClaimTypes.NameIdentifier), NumberStyles.None,
                    CultureInfo.InvariantCulture, out var actorId))
                return Results.Forbid();

            if (ReglasEstadoRegistro.Tipo(tipo) is not { } tipoRegistro)
                return Results.BadRequest(new { mensaje = "Tipo de registro no válido. Use usuario, cliente o tecnico." });

            if (ReglasEstadoRegistro.Validar(tipoRegistro, id, request, actorId) is { } error)
                return Results.BadRequest(new { mensaje = error });

            var resultado = await ad.CambiarAsync(tipoRegistro, id, request, actorId, cancellationToken);

            return resultado.Resultado switch
            {
                ResultadoEstadoRegistro.Correcto => Results.Ok(new { mensaje = resultado.Mensaje }),
                ResultadoEstadoRegistro.NoExiste => Results.NotFound(new { mensaje = resultado.Mensaje }),
                ResultadoEstadoRegistro.Conflicto => Results.Conflict(new { mensaje = resultado.Mensaje }),
                _ => Results.BadRequest(new { mensaje = resultado.Mensaje }),
            };
        });

        // RQNF-013: consulta de la bitácora de auditoría de acciones críticas.
        grupo.MapGet("/bitacora", async (
            string? categoria,
            string? evento,
            string? busqueda,
            int? limite,
            [FromServices] IBitacoraAuditoriaAD bitacoraAD,
            CancellationToken cancellationToken) =>
        {
            var filtro = new FiltroBitacoraAuditoria
            {
                Categoria = categoria,
                Evento = evento,
                Busqueda = busqueda,
                Limite = limite ?? ReglasBitacoraAuditoria.LimitePredeterminado,
            };

            if (ReglasBitacoraAuditoria.ValidarFiltro(filtro) is { } error)
                return Results.BadRequest(new { mensaje = error });

            var respuesta = await bitacoraAD.ConsultarAsync(filtro, cancellationToken);
            return Results.Ok(respuesta);
        });

        return app;
    }

    private static async Task<(string? Error, string Nombre, byte[] Contenido)> LeerArchivoExcelAsync(
        HttpRequest request,
        CancellationToken cancellationToken)
    {
        if (!request.HasFormContentType)
            return ("Adjunte un archivo Excel (.xlsx) mediante el formulario.", string.Empty, []);

        var form = await request.ReadFormAsync(cancellationToken);
        var archivo = form.Files.GetFile("archivo") ?? (form.Files.Count > 0 ? form.Files[0] : null);
        if (archivo is null || archivo.Length <= 0)
            return ("Seleccione un archivo Excel (.xlsx) con datos para continuar.", string.Empty, []);

        if (archivo.Length > ReglasImportacionClientes.TamanoMaximoBytes)
            return ("El archivo supera el tamaño máximo permitido de 5 MB.", string.Empty, []);

        var extension = Path.GetExtension(archivo.FileName);
        if (!string.Equals(extension, ".xlsx", StringComparison.OrdinalIgnoreCase))
            return ("Formato de archivo no válido. Cargue un archivo Excel (.xlsx).", string.Empty, []);

        await using var memoria = new MemoryStream((int)archivo.Length);
        await archivo.CopyToAsync(memoria, cancellationToken);
        return (null, archivo.FileName, memoria.ToArray());
    }
}
