using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using SGO.CADISA.Application.SystemStatus;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Infrastructure;

public static class DependencyInjection
{
    private const string DefaultLocalConnection =
        "Server=localhost;Database=CADISADB;Integrated Security=True;Encrypt=True;TrustServerCertificate=True";

    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("CadisaDb")
            ?? DefaultLocalConnection;

        services.AddDbContext<CadisaDbContext>(options => options.UseSqlServer(connectionString));
        services.AddScoped<IDatabaseProbe, SqlServerDatabaseProbe>();

        return services;
    }
}
