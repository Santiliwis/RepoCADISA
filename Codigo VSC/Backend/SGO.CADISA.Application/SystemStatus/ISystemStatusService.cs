namespace SGO.CADISA.Application.SystemStatus;

public interface ISystemStatusService
{
    Task<SystemStatusResponse> GetAsync(CancellationToken cancellationToken);
}
