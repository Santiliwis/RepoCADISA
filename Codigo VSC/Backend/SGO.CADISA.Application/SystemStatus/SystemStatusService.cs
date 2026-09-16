namespace SGO.CADISA.Application.SystemStatus;

public sealed class SystemStatusService(IDatabaseProbe databaseProbe) : ISystemStatusService
{
    public async Task<SystemStatusResponse> GetAsync(CancellationToken cancellationToken)
    {
        var databaseAvailable = await databaseProbe.CanConnectAsync(cancellationToken);

        return new SystemStatusResponse(
            ServiceAvailability.Available,
            databaseAvailable ? ServiceAvailability.Available : ServiceAvailability.Unavailable,
            DateTimeOffset.UtcNow);
    }
}
