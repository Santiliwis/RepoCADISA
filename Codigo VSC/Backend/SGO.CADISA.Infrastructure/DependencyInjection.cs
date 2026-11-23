
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Application.Agenda;
using SGO.CADISA.Application.SystemStatus;
using SGO.CADISA.Infrastructure.Persistence;
using SGO.CADISA.Infrastructure.Persistence.AccesoDatos;
using SGO.CADISA.Infrastructure.Servicios;

namespace SGO.CADISA.Infrastructure;

public static class DependencyInjection
{
    private const string DefaultLocalConnection =
        "Server=localhost;Database=CADISADB;Integrated Security=True;Encrypt=True;TrustServerCertificate=True";

    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var connectionString =
            configuration.GetConnectionString("CadisaDb")
            ?? DefaultLocalConnection;

        services.AddDbContext<CadisaDbContext>(
            options => options.UseSqlServer(connectionString));

        services.AddScoped<IDatabaseProbe, SqlServerDatabaseProbe>();
        services.AddScoped<IRegistroClienteAD, RegistroClienteAD>();
        services.AddScoped<IBusquedaClienteAD, BusquedaClienteAD>();
        services.AddScoped<IActualizarClienteAD, ActualizarClienteAD>();
        services.AddScoped<IRegistroServicioAD, RegistroServicioAD>();
        services.AddScoped<IEmpleadoAD, EmpleadoAD>();
        services.AddScoped<IClienteAD, ClienteAD>();
        services.AddScoped<IPersonaAD, PersonaAD>();
        services.AddScoped<IClienteCatalogosAD, ClienteCatalogosAD>();
        services.AddScoped<IActualizarServicioAD, ActualizarServicioAD>();
        services.AddScoped<IUsuarioAD, UsuarioAD>();

        services.AddScoped<
            IPasswordHasher<Usuario>,
            PasswordHasher<Usuario>>();

        services.AddScoped<IEmailService, SmtpEmailService>();
        services.AddScoped<IEstadoAD, EstadoAD>();
        services.AddScoped<ICrearOrdenServicioAD, CrearOrdenServicioAD>();

        services.AddScoped<
            IExportarOrdenServicioAD,
            ExportarOrdenServicioAD>();

        services.AddSingleton<QuestPdfOrdenGenerator>();

        services.AddSingleton<
            IOrdenPdfGenerator,
            HtmlOrdenPdfGenerator>();

        services.AddScoped<IImportacionClientesAD, ImportacionClientesAD>();
        services.AddScoped<IEstadoRegistroAD, EstadoRegistroAD>();
        services.AddScoped<IBitacoraAuditoriaAD, BitacoraAuditoriaAD>();

        services.AddSingleton<
            IFacturaPdfGenerator,
            HtmlFacturaPdfGenerator>();

        services.AddScoped<
            IObtenerOrdenServicioAD,
            ObtenerOrdenesServicioAD>();

        services.AddScoped<
            IActualizarOrdenServicioAD,
            ActualizarOrdenServicioAD>();

        services.AddScoped<
            ICambiarEstadoOrdenTecnicoAD,
            CambiarEstadoOrdenTecnicoAD>();

        services.AddScoped<
            IObservacionOrdenAD,
            ObservacionOrdenAD>();

        services.AddScoped<IAgendaService, AgendaService>();

        services.AddScoped<IGenerarFacturaAD, GenerarFacturaAD>();
        services.AddScoped<IRegistrarPagoAD, RegistrarPagoAD>();

        services.AddScoped<
            IConsultarFacturacionAD,
            ConsultarFacturacionAD>();

        services.AddScoped<IReportesAD, ReportesAD>();

        //Exportación de reportes PDF y Excel.
        services.AddSingleton<
            IReporteExportador,
            ReporteExportador>();

        return services;
    }
}
