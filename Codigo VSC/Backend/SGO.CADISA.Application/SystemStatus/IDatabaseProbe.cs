namespace SGO.CADISA.Application.SystemStatus;

public interface IDatabaseProbe
{
    Task<bool> CanConnectAsync(CancellationToken cancellationToken);
}
