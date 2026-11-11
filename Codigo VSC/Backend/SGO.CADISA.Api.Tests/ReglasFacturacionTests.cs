using SGO.CADISA.Application.Objetos;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// RM-07-01 (generar factura) y RM-08-01 (pagos y abonos).
public sealed class ReglasFacturacionTests
{
    private static readonly DateOnly Hoy = new(2026, 11, 11);
    private static readonly DateOnly Emision = new(2026, 11, 1);

    private static RegistrarPagoRequest Pago(decimal monto, string medio = "Efectivo", string referencia = "REC-1", DateOnly? fecha = null) =>
        new() { Monto = monto, MedioPago = medio, Referencia = referencia, Fecha = fecha };

    private static string? Validar(string estado, decimal saldo, RegistrarPagoRequest pago) =>
        ReglasFacturacion.ValidarPago(estado, saldo, pago, Emision, Hoy);

    [Theory]
    [InlineData(null, "F-00000001")]
    [InlineData("", "F-00000001")]
    [InlineData("F-00000041", "F-00000042")]
    [InlineData("F-00000999", "F-00001000")]
    [InlineData("otro", "F-00000001")]
    public void SiguienteNumeroEsConsecutivo(string? ultimo, string esperado)
    {
        Assert.Equal(esperado, ReglasFacturacion.SiguienteNumero(ultimo));
    }

    [Fact]
    public void TotalesSumanLineasEImpuestos()
    {
        var totales = ReglasFacturacion.CalcularTotales(
        [
            new LineaFactura("Limpieza", 2, 10_000m, 13m),
            new LineaFactura("Revisión", 1, 5_000m, 0m),
        ]);

        Assert.Equal(25_000m, totales.Subtotal);
        Assert.Equal(2_600m, totales.Impuestos);
        Assert.Equal(27_600m, totales.Total);
        Assert.Equal(20_000m, totales.Lineas[0].SubtotalLinea);
        Assert.Null(ReglasFacturacion.ValidarDetalle(totales));
    }

    [Fact]
    public void OrdenSinLineasNoSeFactura()
    {
        var totales = ReglasFacturacion.CalcularTotales([]);

        Assert.NotNull(ReglasFacturacion.ValidarDetalle(totales));
    }

    [Fact]
    public void OrdenConLineasEnCeroNoSeFactura()
    {
        var totales = ReglasFacturacion.CalcularTotales([new LineaFactura("Limpieza", 0, 10_000m, 13m)]);

        Assert.NotNull(ReglasFacturacion.ValidarDetalle(totales));
    }

    [Theory]
    [InlineData("2026-11-11T15:30:00Z")] // 09:30 en Costa Rica
    [InlineData("2026-11-12T02:00:00Z")] // 20:00 del 11 en Costa Rica
    public void VencimientoEsElDiaDeEmisionEnCostaRicaMasElPlazo(string emisionUtc)
    {
        var emision = DateTime.Parse(emisionUtc, System.Globalization.CultureInfo.InvariantCulture,
            System.Globalization.DateTimeStyles.AdjustToUniversal);

        var vencimiento = ReglasFacturacion.CalcularVencimiento(emision);

        Assert.Equal(new DateOnly(2026, 12, 11), ReglasFacturacion.FechaLocal(vencimiento));
        Assert.Equal(new DateTime(2026, 12, 11, 6, 0, 0, DateTimeKind.Utc), vencimiento);
    }

    [Fact]
    public void FechaLocalUsaLaHoraDeCostaRica()
    {
        Assert.Equal(new DateOnly(2026, 11, 11),
            ReglasFacturacion.FechaLocal(new DateTime(2026, 11, 12, 5, 59, 0, DateTimeKind.Utc)));
        Assert.Equal(new DateOnly(2026, 11, 12),
            ReglasFacturacion.FechaLocal(new DateTime(2026, 11, 12, 6, 0, 0, DateTimeKind.Utc)));
    }

    [Theory]
    [InlineData("Finalizada", true)]
    [InlineData("Terminada", true)]
    [InlineData("Pendiente", false)]
    [InlineData("Asignada", false)]
    [InlineData("En proceso", false)]
    [InlineData("Reprogramada", false)]
    [InlineData("Cancelada", false)]
    public void SoloLaOrdenFinalizadaSeFactura(string estado, bool facturable)
    {
        Assert.Equal(facturable, EstadosOrden.EsFacturable(estado));
    }

    [Fact]
    public void AbonoValidoDejaLaFacturaAbonada()
    {
        Assert.Null(Validar("Pendiente", 10_000m, Pago(4_000m)));
        Assert.Equal("Abonada", ReglasFacturacion.EstadoTrasPago(6_000m));
    }

    [Fact]
    public void PagoTotalDejaLaFacturaPagada()
    {
        Assert.Null(Validar("Abonada", 6_000m, Pago(6_000m)));
        Assert.Equal("Pagada", ReglasFacturacion.EstadoTrasPago(0m));
    }

    [Theory]
    [InlineData(0)]
    [InlineData(-1)]
    [InlineData(10_000.01)]
    [InlineData(1.005)]
    public void MontoInvalidoOExcedenteSeRechaza(decimal monto)
    {
        Assert.NotNull(Validar("Pendiente", 10_000m, Pago(monto)));
    }

    [Theory]
    [InlineData("Pagada", 0)]
    [InlineData("Anulada", 5_000)]
    public void FacturaPagadaOAnuladaNoAdmitePagos(string estado, decimal saldo)
    {
        Assert.NotNull(Validar(estado, saldo, Pago(100m)));
    }

    [Theory]
    [InlineData("Cheque", "REC-1")]
    [InlineData("", "REC-1")]
    [InlineData("Efectivo", "")]
    [InlineData("Efectivo", "   ")]
    public void MedioYReferenciaSonObligatorios(string medio, string referencia)
    {
        Assert.NotNull(Validar("Pendiente", 10_000m, Pago(100m, medio, referencia)));
    }

    [Fact]
    public void ReferenciaDemasiadoLargaSeRechaza()
    {
        var referencia = new string('A', ReglasFacturacion.LargoMaximoReferencia + 1);

        Assert.NotNull(Validar("Pendiente", 10_000m, Pago(100m, referencia: referencia)));
    }

    [Fact]
    public void FechaDePagoFuturaSeRechazaYLaPasadaSeAcepta()
    {
        Assert.NotNull(Validar("Pendiente", 10_000m, Pago(100m, fecha: Hoy.AddDays(1))));
        Assert.Null(Validar("Pendiente", 10_000m, Pago(100m, fecha: Hoy.AddDays(-3))));
        Assert.Null(Validar("Pendiente", 10_000m, Pago(100m, fecha: Emision)));
    }

    [Fact]
    public void FechaDePagoAnteriorALaEmisionSeRechaza()
    {
        Assert.NotNull(Validar("Pendiente", 10_000m, Pago(100m, fecha: Emision.AddDays(-1))));
    }
}
