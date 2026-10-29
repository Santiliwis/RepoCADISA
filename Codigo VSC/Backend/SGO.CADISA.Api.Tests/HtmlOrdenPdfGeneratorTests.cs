using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Servicios;

namespace SGO.CADISA.Api.Tests;

public sealed class HtmlOrdenPdfGeneratorTests
{
    private static readonly OrdenExportacionDto Orden = new(
        12,
        "ORD-000012",
        new DateTimeOffset(2026, 10, 29, 9, 30, 0, TimeSpan.FromHours(-6)),
        "Cliente <Prueba> S.A.",
        "3-101-000000",
        "San José, Escazú",
        "Asignada",
        "Luis Mora Solís",
        "Ingresar por el portón lateral.",
        [
            new ServicioOrdenDto("LIM-01", "Limpieza general de oficinas", 2, 25000, 13, 56500),
            new ServicioOrdenDto("VID-02", "Limpieza de ventanales", 1, 18000, 13, 20340),
        ]);

    [Fact]
    public void LaPlantillaLlenaTodosLosCamposYEscapaElTexto()
    {
        var html = HtmlOrdenPdfGenerator.CrearHtml(Orden);

        Assert.DoesNotContain("{{", html);
        Assert.Contains("ORD-000012", html);
        Assert.Contains("Cliente &lt;Prueba&gt; S.A.", html);
        Assert.Contains("Limpieza de ventanales", html);
        Assert.Contains("data:image/png;base64,", html);
        Assert.Contains("Ingresar por el portón lateral.", html);
    }

    [Fact]
    public void GeneraUnPdfConElNavegadorOConElRespaldo()
    {
        var generador = new HtmlOrdenPdfGenerator(
            new QuestPdfOrdenGenerator(),
            new ConfigurationBuilder().Build(),
            NullLogger<HtmlOrdenPdfGenerator>.Instance);

        var pdf = generador.Generar(Orden);

        Assert.Equal("%PDF", System.Text.Encoding.ASCII.GetString(pdf, 0, 4));

        // Para revisar el diseño a mano: definir CADISA_PDF_PRUEBA con una ruta de salida.
        var salida = Environment.GetEnvironmentVariable("CADISA_PDF_PRUEBA");
        if (!string.IsNullOrWhiteSpace(salida)) File.WriteAllBytes(salida, pdf);
    }
}
