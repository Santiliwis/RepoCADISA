using Microsoft.AspNetCore.Antiforgery;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.UserModule;
using System.Security.Claims;

namespace SGO.CADISA.Api;

public static class UsuarioEndpoint
{
    public sealed record CambiarContraseñaRequest(
        string ContraseñaActual,
        string ContraseñaNueva);

    public static IEndpointRouteBuilder MapUsuarioEndpoints(
        this IEndpointRouteBuilder app)
    {
        app.MapGet("/api/usuarios/obtener-usuario", async (
            int usuarioId,
            IUsuarioAD usuarioAD,
            ClaimsPrincipal principal,
            CancellationToken cancellationToken) =>
        {
            var currentId = principal.FindFirstValue(ClaimTypes.NameIdentifier);
            if (currentId != usuarioId.ToString(System.Globalization.CultureInfo.InvariantCulture) && !principal.IsInRole("Administrador"))
                return Results.Forbid();

            var usuario = await usuarioAD.ObtenerUsuarioPorIdAsync(
                usuarioId,
                cancellationToken);

            if (usuario is null)
            {
                return Results.NotFound(new
                {
                    mensaje = "No se encontró el usuario."
                });
            }

            return Results.Ok(new
            {
                usuario.UsuarioId,
                usuario.EstadoId,
                usuario.EmpleadoId,
                usuario.RolId
            });
        }).RequireAuthorization();

        app.MapPut("/api/usuarios/cambiar-contraseña", async (
            CambiarContraseñaRequest request,
            ClaimsPrincipal usuarioAutenticado,
            CambiarContraseña cambiarContraseña,
            HttpContext http,
            IAntiforgery antiforgery,
            CancellationToken cancellationToken) =>
        {
            try { await antiforgery.ValidateRequestAsync(http); }
            catch (AntiforgeryValidationException) { return Results.BadRequest(); }

            var usuarioIdTexto = usuarioAutenticado.FindFirstValue(
                ClaimTypes.NameIdentifier)
                ?? usuarioAutenticado.FindFirstValue("sub");

            if (!int.TryParse(usuarioIdTexto, out var usuarioId))
            {
                return Results.Unauthorized();
            }

            var actualizado = await cambiarContraseña.CambiarContraseñaAsync(
                usuarioId,
                request.ContraseñaActual,
                request.ContraseñaNueva,
                cancellationToken);

            if (!actualizado.Actualizada)
            {
                return Results.BadRequest(new
                {
                    mensaje = "No se pudo actualizar la contraseña.",
                    criteriosIncumplidos = actualizado.CriteriosIncumplidos
                });
            }

            return Results.Ok(new
            {
                mensaje = "La contraseña se actualizó correctamente."
            });
        }).RequireAuthorization();

        return app;
    }
}
