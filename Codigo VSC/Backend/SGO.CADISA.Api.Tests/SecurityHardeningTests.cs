using System.Net;
using SGO.CADISA.Application.Objetos;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class SecurityHardeningTests : IClassFixture<CadisaApiFactory>
{
    private readonly CadisaApiFactory _factory;

    public SecurityHardeningTests(CadisaApiFactory factory) => _factory = factory;

    [Fact]
    public async Task RespuestasIncluyenCabecerasDefensivasHttp()
    {
        using var client = _factory.CreateClient();
        var response = await client.GetAsync("/health/live");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("nosniff", response.Headers.GetValues("X-Content-Type-Options").Single());
        Assert.Equal("DENY", response.Headers.GetValues("X-Frame-Options").Single());
        Assert.Equal("camera=(), microphone=(), geolocation=()", response.Headers.GetValues("Permissions-Policy").Single());
    }

    [Fact]
    public void RelojCostaRicaUsaDesfaseUtcMenosSeis()
    {
        var utcAntes = DateTime.UtcNow;
        var cr = RelojCostaRica.Ahora();
        var utcDespues = DateTime.UtcNow;

        Assert.InRange(cr, utcAntes.AddHours(-6), utcDespues.AddHours(-6));
        Assert.Equal(cr.Date, RelojCostaRica.Hoy());
        Assert.Equal(DateOnly.FromDateTime(cr), RelojCostaRica.FechaHoy());
    }
}
