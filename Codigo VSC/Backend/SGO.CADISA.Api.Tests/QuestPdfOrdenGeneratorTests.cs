using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Servicios;

namespace SGO.CADISA.Api.Tests;

public sealed class QuestPdfOrdenGeneratorTests
{
    [Fact]
    public void GeneraUnPdfConLogoYVariasLineas()
    {
        var orden = new OrdenExportacionDto(
            12,
            "ORD-000012",
            new DateTimeOffset(2026, 10, 29, 9, 30, 0, TimeSpan.FromHours(-6)),
            "Cliente de prueba S.A.",
            "3-101-000000",
            "San José, Escazú, 200 m norte del parque",
            "Asignada",
            "Luis Mora Solís",
            "Ingresar por el portón lateral.",
            [
                new ServicioOrdenDto("LIM-01", "Limpieza general de oficinas", 2, 25000, 13, 56500),
                new ServicioOrdenDto("VID-02", "Limpieza de ventanales", 1, 18000, 13, 20340),
            ]);

        var pdf = new QuestPdfOrdenGenerator().Generar(orden);

        Assert.True(pdf.Length > 10_000, "El PDF debería incluir el logo embebido.");
        Assert.Equal("%PDF", System.Text.Encoding.ASCII.GetString(pdf, 0, 4));

        // Para revisar el diseño a mano: definir CADISA_PDF_PRUEBA con una ruta de salida.
        var salida = Environment.GetEnvironmentVariable("CADISA_PDF_PRUEBA");
        if (!string.IsNullOrWhiteSpace(salida)) File.WriteAllBytes(salida, pdf);
    }
}
