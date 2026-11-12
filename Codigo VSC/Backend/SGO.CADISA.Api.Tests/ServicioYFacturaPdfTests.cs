using SGO.CADISA.Application.LogicaNegocio.Servicios;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Servicios;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// Código automático de servicios y plantilla del PDF de facturas.
public sealed class ServicioYFacturaPdfTests
{
    [Theory]
    [InlineData(new string[0], "001")]
    [InlineData(new[] { "001", "002" }, "003")]
    [InlineData(new[] { "009", "DEMO-SERV-010", "004" }, "010")]
    [InlineData(new[] { "DEMO-SERV-001", "DEMO-SERV-002" }, "001")]
    [InlineData(new[] { " 015 ", "abc" }, "016")]
    public void SiguienteCodigoEsElMayorNumericoMasUno(string[] existentes, string esperado)
    {
        Assert.Equal(esperado, RegistroServicioLogica.SiguienteCodigo(existentes));
    }

    [Fact]
    public void LaFacturaEnHtmlTieneMarcaDetalleTotalesYPagos()
    {
        var factura = new FacturaDetalleDto
        {
            NumeroFactura = "F-00000007",
            NumeroOrden = "ORD-000002",
            ClienteNombre = "Luis <Prueba>",
            ClienteIdentificacion = "101110111",
            Estado = "Abonada",
            FechaEmision = new DateTime(2026, 11, 12, 2, 0, 0, DateTimeKind.Utc),
            FechaVencimiento = new DateTime(2026, 12, 11, 6, 0, 0, DateTimeKind.Utc),
            Subtotal = 42_000m,
            Impuestos = 5_460m,
            Total = 47_460m,
            SaldoPendiente = 27_460m,
            Detalles = [new FacturaDetalleLineaDto { Descripcion = "Limpieza profunda", Cantidad = 1, PrecioUnitario = 42_000m, SubtotalLinea = 42_000m }],
            Pagos = [new PagoFacturaDto { Fecha = new DateTime(2026, 11, 12, 3, 0, 0, DateTimeKind.Utc), MedioPago = "Transferencia", Referencia = "TRF-1001", Monto = 20_000m }],
        };

        var html = HtmlFacturaPdfGenerator.CrearHtml(factura);

        Assert.Contains("F-00000007", html, StringComparison.Ordinal);
        Assert.Contains("ORD-000002", html, StringComparison.Ordinal);
        Assert.Contains("Luis &lt;Prueba&gt;", html, StringComparison.Ordinal);
        Assert.Contains("Limpieza profunda", html, StringComparison.Ordinal);
        Assert.Contains("TRF-1001", html, StringComparison.Ordinal);
        // La emisión 02:00 UTC del 12 es el 11 en Costa Rica.
        Assert.Contains("11/11/2026", html, StringComparison.Ordinal);
        Assert.Contains("11/12/2026", html, StringComparison.Ordinal);
        Assert.Contains("data:image/png;base64,", html, StringComparison.Ordinal);
        Assert.DoesNotContain("{{", html, StringComparison.Ordinal);
    }
}
