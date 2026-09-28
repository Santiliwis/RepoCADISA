using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.SystemStatus;

namespace SGO.CADISA.Api;

public static class SystemEndpoints
{
    public static IEndpointRouteBuilder MapSystemEndpoints(this IEndpointRouteBuilder endpoints)
    {
        endpoints.MapGet("/api/system/status", async (
            ISystemStatusService service,
            CancellationToken cancellationToken) =>
        {
            var status = await service.GetAsync(cancellationToken);
            return Results.Ok(status);
        })
        .RequireAuthorization(CadisaPolicies.AdministratorOnly)
        .WithName("GetSystemStatus")
        .WithTags("System");

        return endpoints;
    }
}
