using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SGO.CADISA.Application.SystemStatus;

namespace SGO.CADISA.Infrastructure.Persistence;

public sealed class SqlServerDatabaseProbe(
    CadisaDbContext dbContext,
    ILogger<SqlServerDatabaseProbe> logger) : IDatabaseProbe
{
    private static readonly Action<ILogger, Exception?> LogConnectionFailure =
        LoggerMessage.Define(
            LogLevel.Warning,
            new EventId(1, nameof(SqlServerDatabaseProbe)),
            "No fue posible comprobar la conexión con CADISADB.");

    public async Task<bool> CanConnectAsync(CancellationToken cancellationToken)
    {
        try
        {
            return await dbContext.Database.CanConnectAsync(cancellationToken);
        }
        catch (Exception exception)
        {
            LogConnectionFailure(logger, exception);
            return false;
        }
    }
}
