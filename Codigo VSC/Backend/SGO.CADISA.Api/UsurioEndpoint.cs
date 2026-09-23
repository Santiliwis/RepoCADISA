using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.UserModule;

namespace SGO.CADISA.Api;

public static class UsuarioEndpoint
{
    private sealed record CambiarContraseñaRequest(
        int UsuarioId,
        string ContraseñaActual,
        string ContraseñaNueva);

    public static IEndpointRouteBuilder MapUsuarioEndpoints(
        this IEndpointRouteBuilder app)
    {
        app.MapGet("/api/usuarios/obtener-usuario", async (
            int usuarioId,
            IUsuarioAD usuarioAD,
            CancellationToken cancellationToken) =>
        {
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
        });

        app.MapPut("/api/usuarios/cambiar-contraseña", async (
            CambiarContraseñaRequest request,
            CambiarContraseña cambiarContraseña,
            CancellationToken cancellationToken) =>
        {
            var actualizado = await cambiarContraseña.CambiarContraseñaAsync(
                request.UsuarioId,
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
        });

        return app;
    }
}
