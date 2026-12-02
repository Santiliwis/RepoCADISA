using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using SGO.CADISA.Application.Agenda;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.InterfazLN;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.LogicaNegocio.Clientes;
using SGO.CADISA.Application.LogicaNegocio.Ordenes;
using SGO.CADISA.Application.LogicaNegocio.Servicios;
using SGO.CADISA.Application.LogicaNegocio.UserModule;
using SGO.CADISA.Application.Logicas;
using SGO.CADISA.Application.SystemStatus;
using SGO.CADISA.Infrastructure.Persistence;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// SCRUM-56 / RQNF-012: revisión arquitectónica automatizada (aislamiento de capas, contratos y seguridad por defecto).
public sealed class RQNF012ArquitecturaTests : IClassFixture<CadisaApiFactory>
{
    internal static readonly HashSet<string> EndpointsPublicosPermitidos = new(StringComparer.OrdinalIgnoreCase)
    {
        "/api/auth/csrf",
        "/api/auth/login",
        "/api/auth/activate",
        "/api/auth/forgot-password",
        "/api/auth/reset-password",
        "/health/live",
        "/health/ready",
        "/openapi/{documentName}.json",
    };

    private readonly CadisaApiFactory _factory;

    public RQNF012ArquitecturaTests(CadisaApiFactory factory) => _factory = factory;

    public static TheoryData<Type> ContratosAccesoDatos => new()
    {
        typeof(IActualizarClienteAD),
        typeof(IActualizarOrdenServicioAD),
        typeof(IActualizarServicioAD),
        typeof(IBitacoraAuditoriaAD),
        typeof(IBusquedaClienteAD),
        typeof(ICambiarEstadoOrdenTecnicoAD),
        typeof(IClienteAD),
        typeof(IClienteCatalogosAD),
        typeof(IConsultarFacturacionAD),
        typeof(ICrearOrdenServicioAD),
        typeof(IEmpleadoAD),
        typeof(IEstadoAD),
        typeof(IEstadoRegistroAD),
        typeof(IExportarOrdenServicioAD),
        typeof(IGenerarFacturaAD),
        typeof(IImportacionClientesAD),
        typeof(IObservacionOrdenAD),
        typeof(IObtenerOrdenServicioAD),
        typeof(IPersonaAD),
        typeof(IRegistrarPagoAD),
        typeof(IRegistroClienteAD),
        typeof(IRegistroServicioAD),
        typeof(IUsuarioAD),
    };

    public static TheoryData<Type> ServiciosYLogicasDeAplicacion => new()
    {
        typeof(ISystemStatusService),
        typeof(IDatabaseProbe),
        typeof(IUsuarioLN),
        typeof(CambiarContraseña),
        typeof(RegistroClienteLogica),
        typeof(BusquedaClienteLogica),
        typeof(ActualizarClienteLogica),
        typeof(RegistroServicioLogica),
        typeof(ActualizarServicioLogica),
        typeof(CrearOrdenServicioLogica),
        typeof(ExportarOrdenServicioLogica),
        typeof(MostrarOrdenServicioLogica),
        typeof(ModificarOrdenServicioLogica),
        typeof(CambiarEstadoOrdenTecnicoLogica),
        typeof(IAgendaService),
        typeof(IOrdenPdfGenerator),
        typeof(IFacturaPdfGenerator),
        typeof(IEmailService),
    };

    [Fact]
    public void CapaApplicationNoDependeDeInfrastructureNiApiNiProveedoresSql()
    {
        var referencias = typeof(SystemStatusService).Assembly
            .GetReferencedAssemblies()
            .Select(a => a.Name ?? string.Empty)
            .ToArray();

        Assert.DoesNotContain("SGO.CADISA.Infrastructure", referencias);
        Assert.DoesNotContain("SGO.CADISA.Api", referencias);
        Assert.DoesNotContain(referencias, nombre =>
            nombre.StartsWith("Microsoft.EntityFrameworkCore", StringComparison.OrdinalIgnoreCase));
        Assert.DoesNotContain(referencias, nombre =>
            nombre.StartsWith("Microsoft.Data.SqlClient", StringComparison.OrdinalIgnoreCase));
    }

    [Fact]
    public void CapaInfrastructureDependeDeApplicationPeroNoDeApi()
    {
        var referencias = typeof(CadisaDbContext).Assembly
            .GetReferencedAssemblies()
            .Select(a => a.Name ?? string.Empty)
            .ToArray();

        Assert.Contains("SGO.CADISA.Application", referencias);
        Assert.DoesNotContain("SGO.CADISA.Api", referencias);
    }

    [Fact]
    public void CapaApiComponeApplicationEInfrastructure()
    {
        var referencias = typeof(Program).Assembly
            .GetReferencedAssemblies()
            .Select(a => a.Name ?? string.Empty)
            .ToArray();

        Assert.Contains("SGO.CADISA.Application", referencias);
        Assert.Contains("SGO.CADISA.Infrastructure", referencias);
    }

    [Theory]
    [MemberData(nameof(ContratosAccesoDatos))]
    public void ContratoDeAccesoADatosTieneImplementacionRegistrada(Type contrato)
    {
        using var scope = _factory.Services.CreateScope();
        var instancia = scope.ServiceProvider.GetService(contrato);

        Assert.NotNull(instancia);
        Assert.Equal(typeof(CadisaDbContext).Assembly, instancia.GetType().Assembly);
    }

    [Theory]
    [MemberData(nameof(ServiciosYLogicasDeAplicacion))]
    public void ServicioDeAplicacionResuelveDesdeContenedor(Type servicio)
    {
        using var scope = _factory.Services.CreateScope();
        var instancia = scope.ServiceProvider.GetService(servicio);

        Assert.NotNull(instancia);
    }

    [Fact]
    public void TodosLosEndpointsRequierenAutorizacionOEstanEnListaPublicaExplicita()
    {
        var endpoints = _factory.Services
            .GetRequiredService<EndpointDataSource>()
            .Endpoints
            .OfType<RouteEndpoint>()
            .ToList();

        Assert.NotEmpty(endpoints);

        foreach (var endpoint in endpoints)
        {
            var ruta = endpoint.RoutePattern.RawText ?? string.Empty;
            var tieneAutorizacion = endpoint.Metadata.GetOrderedMetadata<IAuthorizeData>().Count > 0;
            var permiteAnonimo = endpoint.Metadata.GetMetadata<IAllowAnonymous>() is not null;

            if (EndpointsPublicosPermitidos.Contains(ruta))
                continue;

            Assert.True(
                tieneAutorizacion && !permiteAnonimo,
                $"El endpoint '{ruta}' no declara política de autorización ni pertenece a la lista pública autorizada.");
        }
    }
}
