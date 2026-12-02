using System.Net;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// RQNF-001: toda ruta protegida rechaza el acceso anónimo. Recorre las rutas registradas en la API
// (no una lista escrita a mano), así una ruta nueva queda cubierta sin tocar esta prueba.
public sealed partial class RQNF001AutenticacionObligatoriaTests : IClassFixture<CadisaApiFactory>
{
    private readonly CadisaApiFactory _factory;

    public RQNF001AutenticacionObligatoriaTests(CadisaApiFactory factory) => _factory = factory;

    [Fact]
    public async Task TodaRutaProtegidaRechazaSolicitudesAnonimas()
    {
        var rutas = _factory.Services
            .GetRequiredService<EndpointDataSource>()
            .Endpoints
            .OfType<RouteEndpoint>()
            .Where(endpoint => !RQNF012ArquitecturaTests.EndpointsPublicosPermitidos
                .Contains(endpoint.RoutePattern.RawText ?? string.Empty))
            .SelectMany(endpoint =>
                (endpoint.Metadata.GetMetadata<IHttpMethodMetadata>()?.HttpMethods ?? ["GET"])
                .Select(metodo => (Metodo: metodo, Ruta: RutaConcreta(endpoint.RoutePattern.RawText!))))
            .Distinct()
            .ToList();

        Assert.NotEmpty(rutas);

        using var client = _factory.CreateClient();
        var aceptadas = new List<string>();
        foreach (var (metodo, ruta) in rutas)
        {
            using var request = new HttpRequestMessage(new HttpMethod(metodo), ruta);
            var response = await client.SendAsync(request);
            if (response.StatusCode != HttpStatusCode.Unauthorized)
            {
                aceptadas.Add($"{metodo} {ruta} -> {(int)response.StatusCode}");
            }
        }

        Assert.True(
            aceptadas.Count == 0,
            $"Rutas protegidas que no respondieron 401 a un anónimo ({aceptadas.Count} de {rutas.Count}):\n"
            + string.Join('\n', aceptadas));
    }

    [Fact]
    public void LaPruebaCubreLasRutasDeTodosLosModulos()
    {
        var rutas = _factory.Services
            .GetRequiredService<EndpointDataSource>()
            .Endpoints
            .OfType<RouteEndpoint>()
            .Select(endpoint => endpoint.RoutePattern.RawText ?? string.Empty)
            .ToList();

        foreach (var modulo in new[]
                 {
                     "/api/users", "/api/clientes", "/api/servicios", "/api/ordenes", "/api/agenda",
                     "/api/empleados", "/api/facturacion", "/api/reportes", "/api/administracion",
                 })
        {
            Assert.Contains(rutas, ruta => ruta.StartsWith(modulo, StringComparison.OrdinalIgnoreCase));
        }
    }

    // Sustituye cada parámetro de ruta ({id:int}, {tipo}, ...) por un valor que cumple su restricción.
    private static string RutaConcreta(string patron) =>
        ParametroDeRuta().Replace(patron, "1");

    [GeneratedRegex(@"\{[^}]+\}")]
    private static partial Regex ParametroDeRuta();
}
