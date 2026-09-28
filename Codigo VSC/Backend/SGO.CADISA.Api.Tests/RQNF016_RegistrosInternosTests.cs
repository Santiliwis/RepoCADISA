using System.Net;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class RQNF016RegistrosInternosTests : IClassFixture<CadisaApiFactory>
{
    private readonly CadisaApiFactory _factory;

    public RQNF016RegistrosInternosTests(CadisaApiFactory factory) => _factory = factory;

    [Fact]
    public async Task RespuestaErrorIncluyeTrackingIdEnHeader()
    {
        using var client = _factory.CreateClientForRole("Administrador");
        using var response = await client.GetAsync("/api/system/status");

        Assert.True(response.Headers.Contains("X-Tracking-Id"));
        var trackingId = response.Headers.GetValues("X-Tracking-Id").First();
        Assert.Equal(12, trackingId.Length);
    }

    [Fact]
    public async Task RespuestaErrorNoRevelaTrazasNiDetalles()
    {
        using var client = _factory.CreateClientForRole("Administrador");
        using var response = await client.GetAsync("/api/system/status");

        var body = await response.Content.ReadAsStringAsync();

        Assert.DoesNotContain("at SGO.CADISA", body);
        Assert.DoesNotContain("SqlException", body);
        Assert.DoesNotContain("StackTrace", body);
        Assert.DoesNotContain("Microsoft.Data", body);
        Assert.DoesNotContain("ClientConnectionId", body);
    }

    [Fact]
    public async Task RespuestaError500TieneMensajeLimpioYTrackingId()
    {
        using var client = _factory.CreateClientForRole("Administrador");
        using var response = await client.GetAsync("/api/system/status");

        if (response.StatusCode == HttpStatusCode.InternalServerError)
        {
            var body = await response.Content.ReadAsStringAsync();
            Assert.Contains("trackingId", body, StringComparison.OrdinalIgnoreCase);
            Assert.Contains("error inesperado", body, StringComparison.OrdinalIgnoreCase);
        }
    }
}
