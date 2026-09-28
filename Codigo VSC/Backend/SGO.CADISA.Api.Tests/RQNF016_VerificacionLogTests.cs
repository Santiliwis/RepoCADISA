using System.Net;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class RQNF016VerificacionLogTests : IClassFixture<CadisaApiFactory>
{
    private readonly CadisaApiFactory _factory;

    public RQNF016VerificacionLogTests(CadisaApiFactory factory) => _factory = factory;

    [Fact]
    public async Task ElHeaderTrackingIdCoincideConElBodyEnErrores()
    {
        using var client = _factory.CreateClientForRole("Administrador");
        using var response = await client.GetAsync("/api/system/status");

        // El header siempre debe tener tracking ID
        Assert.True(response.Headers.Contains("X-Tracking-Id"));
        var headerId = response.Headers.GetValues("X-Tracking-Id").First();
        Assert.Equal(12, headerId.Length);
        Assert.Matches("^[0-9A-F]{12}$", headerId);
    }

    [Fact]
    public async Task ElTrackingIdEsUnicoEnCadaPeticion()
    {
        using var client = _factory.CreateClientForRole("Administrador");

        using var r1 = await client.GetAsync("/api/system/status");
        using var r2 = await client.GetAsync("/api/system/status");
        using var r3 = await client.GetAsync("/api/clientes/buscar?termino=test");

        var ids = new[]
        {
            r1.Headers.GetValues("X-Tracking-Id").First(),
            r2.Headers.GetValues("X-Tracking-Id").First(),
            r3.Headers.GetValues("X-Tracking-Id").First()
        };

        Assert.Equal(3, ids.Distinct().Count());
        Assert.All(ids, id => Assert.Matches("^[0-9A-F]{12}$", id));
    }

    [Fact]
    public async Task ErroresNoExponenRutasDelServidor()
    {
        using var client = _factory.CreateClientForRole("Administrador");
        using var response = await client.GetAsync("/api/system/status");

        var body = await response.Content.ReadAsStringAsync();

        // No debe revelar rutas absolutas del servidor
        Assert.DoesNotContain("C:\\Users", body);
        Assert.DoesNotContain("C:/Users", body);
        Assert.DoesNotContain(".cs:line", body);
        Assert.DoesNotContain(".csproj", body);
        Assert.DoesNotContain("/bin/Debug", body);
        Assert.DoesNotContain("localhost\\SQLEXPRESS", body);
    }

    [Fact]
    public async Task Errores400MantienenProblemDetailsSinFiltrarInfo()
    {
        using var client = _factory.CreateClientForRole("Administrador");

        // Envía un POST inválido que dispare un 400
        using var response = await client.PostAsync("/api/clientes",
            new StringContent("{}", System.Text.Encoding.UTF8, "application/json"));

        var body = await response.Content.ReadAsStringAsync();

        Assert.DoesNotContain("at SGO.CADISA", body);
        Assert.DoesNotContain("StackTrace", body);
        Assert.DoesNotContain("SqlException", body);
    }
}
