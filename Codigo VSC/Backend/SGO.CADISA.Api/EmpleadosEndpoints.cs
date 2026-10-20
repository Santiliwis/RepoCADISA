
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;

namespace SGO.CADISA.Api;

public static class EmpleadosEndpoints
{
    public static void MapEmpleadosEndpoints(
        this WebApplication app)
    {
        var grupo = app.MapGroup("/api/empleados")
            .RequireAuthorization(
                CadisaPolicies.OrderManagement);

        grupo.MapGet(
            "/",
            async (
                IEmpleadoAD empleadoAD,
                CancellationToken cancellationToken) =>
            {
                var empleados =
                    await empleadoAD.ObtenerEmpleadosAsync(
                        cancellationToken);

                return Results.Ok(empleados);
            });
    }
}
