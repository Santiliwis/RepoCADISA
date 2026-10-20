using System.Net;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class RQNF016ErrorHandlingTests : IClassFixture<CadisaApiFactory>
{
    private readonly CadisaApiFactory _factory;

    public RQNF016ErrorHandlingTests(CadisaApiFactory factory) => _factory = factory;

    [Fact]
    public async Task RespuestaExitosaIncluyeHeaderTrackingId()
    {
        using var client = _factory.CreateClientForRole("Administrador");
        using var response = await client.GetAsync("/api/system/status");

        Assert.True(response.Headers.Contains("X-Tracking-Id"));
        var trackingId = response.Headers.GetValues("X-Tracking-Id").First();
        Assert.Equal(12, trackingId.Length);
    }

    [Fact]
    public async Task CadaSolicitudGeneraTrackingIdUnico()
    {
        using var client = _factory.CreateClientForRole("Administrador");

        using var r1 = await client.GetAsync("/api/system/status");
        using var r2 = await client.GetAsync("/api/system/status");

        var id1 = r1.Headers.GetValues("X-Tracking-Id").First();
        var id2 = r2.Headers.GetValues("X-Tracking-Id").First();

        Assert.NotEqual(id1, id2);
    }

    [Fact]
    public async Task RespuestaNoRevelaTrazasNiDetallesInternos()
    {
        using var client = _factory.CreateClientForRole("Administrador");

        // El endpoint /api/system/status intenta consultar SQL Server.
        // En el entorno de pruebas no hay base de datos, así que el
        // middleware debe capturar la excepción y devolver 500 limpio.
        using var response = await client.GetAsync("/api/system/status");

        var body = await response.Content.ReadAsStringAsync();

        // No debe contener palabras clave de stack traces o detalles internos.
        Assert.DoesNotContain("at SGO.CADISA", body);
        Assert.DoesNotContain("SqlException", body);
        Assert.DoesNotContain("StackTrace", body);
        Assert.DoesNotContain("Microsoft.Data", body);
        Assert.DoesNotContain("System.Exception", body);
        Assert.DoesNotContain("Password", body);
        Assert.DoesNotContain("secret", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("connectionString", body, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task Error500DevuelveMensajeYTrackingId()
    {
        using var client = _factory.CreateClientForRole("Administrador");

        using var response = await client.GetAsync("/api/system/status");

        // Si falla por DB ausente, debe ser 500 con mensaje limpio.
        if (response.StatusCode == HttpStatusCode.InternalServerError)
        {
            var body = await response.Content.ReadAsStringAsync();
            Assert.Contains("trackingId", body, StringComparison.OrdinalIgnoreCase);
            Assert.Contains("error inesperado", body, StringComparison.OrdinalIgnoreCase);
        }
    }

    [Fact]
    public async Task Respuesta401NoRevelaDetalles()
    {
        using var client = _factory.CreateClient();
        using var response = await client.GetAsync("/api/users");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);

        var body = await response.Content.ReadAsStringAsync();
        Assert.DoesNotContain("at SGO.CADISA", body);
        Assert.DoesNotContain("SqlException", body);
    }

    [Fact]
    public async Task Respuesta403NoRevelaDetalles()
    {
        using var client = _factory.CreateClientForRole("Operaciones");
        using var response = await client.GetAsync("/api/users");

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);

        var body = await response.Content.ReadAsStringAsync();
        Assert.DoesNotContain("at SGO.CADISA", body);
        Assert.DoesNotContain("SqlException", body);
    }
}
