using SGO.CADISA.Application.SystemStatus;
using Xunit;

namespace SGO.CADISA.Application.Tests;

public sealed class SystemStatusServiceTests
{
    [Fact]
    public async Task GetAsyncReturnsAvailableServicesWhenDatabaseConnects()
    {
        var service = new SystemStatusService(new StubDatabaseProbe(true));

        var result = await service.GetAsync(CancellationToken.None);

        Assert.Equal(ServiceAvailability.Available, result.Api);
        Assert.Equal(ServiceAvailability.Available, result.Database);
    }

    [Fact]
    public async Task GetAsyncReturnsUnavailableDatabaseWhenConnectionFails()
    {
        var service = new SystemStatusService(new StubDatabaseProbe(false));

        var result = await service.GetAsync(CancellationToken.None);

        Assert.Equal(ServiceAvailability.Available, result.Api);
        Assert.Equal(ServiceAvailability.Unavailable, result.Database);
    }

    private sealed class StubDatabaseProbe(bool result) : IDatabaseProbe
    {
        public Task<bool> CanConnectAsync(CancellationToken cancellationToken) =>
            Task.FromResult(result);
    }
}
