using Microsoft.Extensions.Diagnostics.HealthChecks;
using SGO.CADISA.Application.SystemStatus;

namespace SGO.CADISA.Api;

public sealed class CadisaDatabaseHealthCheck(IDatabaseProbe databaseProbe) : IHealthCheck
{
    public async Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context,
        CancellationToken cancellationToken = default)
    {
        return await databaseProbe.CanConnectAsync(cancellationToken)
            ? HealthCheckResult.Healthy("CADISADB disponible.")
            : HealthCheckResult.Unhealthy("CADISADB no disponible.");
    }
}
