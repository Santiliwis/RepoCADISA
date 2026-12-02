using System.Net;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Authorization.Infrastructure;
using Microsoft.AspNetCore.Routing;
using Microsoft.AspNetCore.Mvc.Testing;
using SGO.CADISA.Api.Authorization;
using Microsoft.Extensions.DependencyInjection;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class PermissionMatrixTests : IClassFixture<CadisaApiFactory>
{
    private static readonly string[] AdministratorOnly = [CadisaRoles.Administrador];
    private static readonly string[] ClientManagement  = [CadisaRoles.Administrador, CadisaRoles.Operaciones];
    private static readonly string[] OrderRead         = [CadisaRoles.Administrador, CadisaRoles.Operaciones, CadisaRoles.Tecnico];
    private static readonly string[] BillingManagement = [CadisaRoles.Administrador, CadisaRoles.Facturacion];
    private static readonly string[] ReportsManagement = [CadisaRoles.Administrador, CadisaRoles.Gerente];
    private static readonly string[] AnyAuthenticated  = CadisaRoles.All;

    private readonly CadisaApiFactory _factory;

    public PermissionMatrixTests(CadisaApiFactory factory) => _factory = factory;

    public static TheoryData<string, string, string[]> Matrix => new()
    {
        { "GET",  "/api/users",                                    AdministratorOnly },
        { "POST", "/api/users",                                    AdministratorOnly },
        { "PUT",  "/api/users/1/role",                             AdministratorOnly },
        { "POST", "/api/users/1/activation",                       AdministratorOnly },
        { "POST", "/api/clientes",                                 AdministratorOnly },
        { "PUT",  "/api/clientes/1",                               AdministratorOnly },
        { "GET",  "/api/system/status",                            AdministratorOnly },
        { "GET",  "/api/administracion/importaciones/clientes/plantilla", AdministratorOnly },
        { "POST", "/api/administracion/importaciones/clientes/validar",   AdministratorOnly },
        { "POST", "/api/administracion/importaciones/clientes/importar",  AdministratorOnly },
        { "PUT",  "/api/administracion/registros/cliente/1/estado", AdministratorOnly },
        { "GET",  "/api/administracion/bitacora?limite=0",          AdministratorOnly },

        { "GET", "/api/clientes/buscar?termino=ana",               ClientManagement },
        { "GET", "/api/clientes/1",                                ClientManagement },
        { "GET", "/api/catalogos/provincias",                      ClientManagement },
        { "GET", "/api/catalogos/cantones?provinciaId=1",          ClientManagement },
        { "GET", "/api/catalogos/distritos?cantonId=1",            ClientManagement },
        { "GET", "/api/catalogos/tipos-pago",                      ClientManagement },
        { "GET", "/api/servicios",                                 ClientManagement },
        { "GET", "/api/empleados",                                 ClientManagement },
        { "GET", "/api/agenda/calendario?desde=2026-10-26&hasta=2026-11-01", ClientManagement },

        { "GET",  "/api/ordenes/1",                                AdministratorOnly },
        { "GET",  "/api/ordenes/1/exportar",                       AdministratorOnly },
        { "GET",  "/api/ordenes/buscar?numeroOrden=ORD-000001",    ClientManagement },
        { "GET",  "/api/ordenes/tecnicos-disponibles",             ClientManagement },
        { "POST", "/api/ordenes",                                  ClientManagement },
        { "PUT",  "/api/ordenes/1",                                ClientManagement },
        { "POST", "/api/ordenes/1/asignar-tecnico",                ClientManagement },
        { "GET",  "/api/agenda/opciones",                          ClientManagement },
        { "GET",  "/api/agenda/disponibilidad?fecha=2026-10-20&horaInicio=09:00&horaFin=11:00", ClientManagement },
        { "PUT",  "/api/agenda/tecnicos/1/especialidades",         ClientManagement },

        { "GET",  "/api/facturacion/facturas",                     BillingManagement },
        { "GET",  "/api/facturacion/facturas/1",                   BillingManagement },
        { "GET",  "/api/facturacion/facturas/1/pdf",               BillingManagement },
        { "GET",  "/api/facturacion/estado-cuenta/1",              BillingManagement },
        { "GET",  "/api/facturacion/ordenes-por-facturar",         BillingManagement },
        { "POST", "/api/facturacion/ordenes/1/factura",            BillingManagement },
        { "POST", "/api/facturacion/facturas/1/pagos",             BillingManagement },

        { "GET",  "/api/reportes/operativo?desde=2026-11-01&hasta=2026-11-30",                     ReportsManagement },
        { "GET",  "/api/reportes/financiero?desde=2026-11-01&hasta=2026-11-30",                    ReportsManagement },
        { "GET",  "/api/reportes/operativo/desglose/op.ordenes?desde=2026-11-01&hasta=2026-11-30", ReportsManagement },
        { "GET",  "/api/reportes/financiero/exportar/pdf?desde=2026-11-01&hasta=2026-11-30",      ReportsManagement },
        { "GET",  "/api/reportes/operativo/exportar/excel?desde=2026-11-01&hasta=2026-11-30",     ReportsManagement },

        { "GET",  "/api/auth/me",                                  AnyAuthenticated },
        { "POST", "/api/auth/logout",                              AnyAuthenticated },
        { "GET",  "/api/usuarios/obtener-usuario?usuarioId=1",     AnyAuthenticated },
        { "PUT",  "/api/usuarios/cambiar-contrase\u00f1a",          AnyAuthenticated },
    };

    public static TheoryData<string, string> PublicEndpoints => new()
    {
        { "GET",  "/api/auth/csrf" },
        { "POST", "/api/auth/login" },
        { "POST", "/api/auth/activate" },
        { "GET",  "/health/live" },
        { "GET",  "/health/ready" },
    };

    // El listado y el detalle filtran por el empleado del Técnico y responden 403 si el
    // usuario no tiene empleado, así que una petición real depende de la base. Se revisa
    // la política asignada al endpoint, que es lo que decide la autorización.
    [Theory]
    [InlineData("/api/ordenes/")]
    [InlineData("/api/ordenes/{ordenCompletaId:int}/detalle")]
    [InlineData("/api/ordenes/estados")]
    public void LecturaDeOrdenesSoloExigeLaPoliticaDeLectura(string ruta)
    {
        var endpoint = _factory.Services.GetRequiredService<EndpointDataSource>().Endpoints
            .OfType<RouteEndpoint>()
            .Single(e => e.RoutePattern.RawText == ruta
                && e.Metadata.GetMetadata<IHttpMethodMetadata>()?.HttpMethods.Contains("GET") == true);

        var politicas = endpoint.Metadata.GetOrderedMetadata<IAuthorizeData>()
            .Select(data => data.Policy)
            .ToArray();

        Assert.Contains(CadisaPolicies.OrderRead, politicas);
        Assert.DoesNotContain(CadisaPolicies.OrderManagement, politicas);
    }

    [Theory]
    [InlineData("/api/ordenes?pagina=1&tamanoPagina=10")]
    [InlineData("/api/ordenes/1/detalle")]
    [InlineData("/api/ordenes/estados")]
    public async Task LecturaDeOrdenesRechazaRolesSinPermiso(string path)
    {
        foreach (var role in CadisaRoles.All.Except(OrderRead))
        {
            using var client = _factory.CreateClientForRole(role);
            var response = await client.GetAsync(path);

            Assert.True(
                response.StatusCode is HttpStatusCode.Forbidden or HttpStatusCode.Unauthorized,
                $"El rol '{role}' no debe acceder a GET {path}, pero la API respondio {(int)response.StatusCode}.");
        }
    }

    // /api/empleados respondía 500 porque IEmpleadoAD no estaba registrado: una prueba de
    // permisos no lo detecta (500 no es 401 ni 403), así que se comprueba la inyección.
    [Fact]
    public void ServiciosDeLosListadosEstanRegistrados()
    {
        using var scope = _factory.Services.CreateScope();
        Assert.NotNull(scope.ServiceProvider.GetService<SGO.CADISA.Application.InterfazAD.IEmpleadoAD>());
        Assert.NotNull(scope.ServiceProvider.GetService<SGO.CADISA.Application.InterfazAD.IRegistroServicioAD>());
    }

    // RM-08-02, escenario 3: las rutas de /api/ordenes admiten al Técnico, así que
    // ninguna operación de facturación puede quedar dentro de ese grupo.
    [Fact]
    public void FacturacionNoQuedaDentroDeOrdenes()
    {
        var rutas = _factory.Services.GetRequiredService<EndpointDataSource>().Endpoints
            .OfType<RouteEndpoint>()
            .Select(e => e.RoutePattern.RawText ?? string.Empty);

        Assert.DoesNotContain(rutas, ruta =>
            ruta.Contains("api/ordenes", StringComparison.OrdinalIgnoreCase)
            && ruta.Contains("factura", StringComparison.OrdinalIgnoreCase));
    }

    [Fact]
    public async Task PoliticaDeLecturaDeOrdenesIncluyeTecnicos()
    {
        var policyProvider = _factory.Services.GetRequiredService<IAuthorizationPolicyProvider>();
        var policy = await policyProvider.GetPolicyAsync(CadisaPolicies.OrderRead);

        Assert.NotNull(policy);
        var roleRequirement = Assert.Single(
            policy.Requirements.OfType<RolesAuthorizationRequirement>());
        Assert.Contains(CadisaRoles.Tecnico, roleRequirement.AllowedRoles);
    }

    [Theory]
    [MemberData(nameof(Matrix))]
    public async Task RolesNoAutorizadosRecibenRechazo(string method, string path, string[] allowedRoles)
    {
        foreach (var role in CadisaRoles.All.Except(allowedRoles))
        {
            using var client = _factory.CreateClientForRole(role);
            using var request = new HttpRequestMessage(new HttpMethod(method), path);
            var response = await client.SendAsync(request);

            Assert.True(
                response.StatusCode is HttpStatusCode.Forbidden or HttpStatusCode.Unauthorized,
                $"El rol '{role}' no debe acceder a {method} {path}, pero la API respondio {(int)response.StatusCode}.");
        }
    }

    [Theory]
    [MemberData(nameof(Matrix))]
    public async Task RolesAutorizadosNOrecibenRechazoDeAutorizacion(string method, string path, string[] allowedRoles)
    {
        foreach (var role in allowedRoles)
        {
            using var client = _factory.CreateClientForRole(role);
            using var request = new HttpRequestMessage(new HttpMethod(method), path);
            var response = await client.SendAsync(request);

            Assert.False(
                response.StatusCode is HttpStatusCode.Unauthorized or HttpStatusCode.Forbidden,
                $"El rol '{role}' SI debe poder acceder a {method} {path}, pero la API respondio {(int)response.StatusCode}.");
        }
    }

    [Theory]
    [MemberData(nameof(Matrix))]
    public async Task SolicitudesAnonimasRecibenRechazo(string method, string path, string[] _)
    {
        using var client = _factory.CreateClient();
        using var request = new HttpRequestMessage(new HttpMethod(method), path);
        var response = await client.SendAsync(request);

        Assert.True(
            response.StatusCode is HttpStatusCode.Unauthorized or HttpStatusCode.Forbidden,
            $"Una solicitud anonima a {method} {path} debe rechazarse, pero la API respondio {(int)response.StatusCode}.");
    }

    [Theory]
    [MemberData(nameof(PublicEndpoints))]
    public async Task EndpointsPublicosNoRequierenAutenticacion(string method, string path)
    {
        using var client = _factory.CreateClient(new WebApplicationFactoryClientOptions
        {
            BaseAddress = new Uri("https://localhost")
        });
        using var request = new HttpRequestMessage(new HttpMethod(method), path);
        var response = await client.SendAsync(request);

        Assert.False(
            response.StatusCode is HttpStatusCode.Unauthorized or HttpStatusCode.Forbidden or HttpStatusCode.InternalServerError,
            $"El endpoint publico {method} {path} no debe rechazar por falta de autenticacion.");
    }
}
