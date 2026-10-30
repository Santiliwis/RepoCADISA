using SGO.CADISA.Application.Agenda;

namespace SGO.CADISA.Api.Tests;

public sealed class DisponibilidadTecnicosCalculatorTests
{
    [Theory]
    [InlineData("90 minutos", 90)]
    [InlineData("1.5 horas", 90)]
    [InlineData("1,5 h", 90)]
    [InlineData("45 min", 45)]
    [InlineData("2 horas y 30 minutos", 150)]
    public void ConvierteLaDuracionEstimadaAMinutos(string texto, decimal esperado)
    {
        var valido = DisponibilidadTecnicosCalculator.TryParseDuracionMinutos(
            texto,
            out var minutos);

        Assert.True(valido);
        Assert.Equal(esperado, minutos);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("por confirmar")]
    [InlineData("0 minutos")]
    [InlineData("200 horas")]
    public void RechazaDuracionesQueNoPuedeInterpretar(string? texto)
    {
        Assert.False(DisponibilidadTecnicosCalculator.TryParseDuracionMinutos(
            texto,
            out _));
    }

    [Fact]
    public void DetectaSolapamientoParcialYRespetaLosLimitesDelIntervalo()
    {
        var inicioConsulta = new DateTime(2026, 10, 20, 9, 0, 0);
        var finConsulta = new DateTime(2026, 10, 20, 11, 0, 0);

        Assert.True(DisponibilidadTecnicosCalculator.SeSuperponen(
            new DateTime(2026, 10, 20, 10, 30, 0),
            TimeSpan.FromHours(1),
            inicioConsulta,
            finConsulta));
        Assert.False(DisponibilidadTecnicosCalculator.SeSuperponen(
            new DateTime(2026, 10, 20, 8, 0, 0),
            TimeSpan.FromHours(1),
            inicioConsulta,
            finConsulta));
        Assert.False(DisponibilidadTecnicosCalculator.SeSuperponen(
            new DateTime(2026, 10, 20, 11, 0, 0),
            TimeSpan.FromHours(1),
            inicioConsulta,
            finConsulta));
    }

    [Fact]
    public void DetectaUnaAsignacionQueCruzaLaMedianoche()
    {
        var inicioOcupacion = new DateTime(2026, 10, 19, 23, 0, 0);
        var inicioConsulta = new DateTime(2026, 10, 20, 0, 30, 0);
        var finConsulta = new DateTime(2026, 10, 20, 1, 0, 0);

        Assert.True(DisponibilidadTecnicosCalculator.SeSuperponen(
            inicioOcupacion,
            TimeSpan.FromHours(2),
            inicioConsulta,
            finConsulta));
    }

    // DEF-01 / DEF-02: choque de horario por superposición, no solo por la misma hora de inicio.
    private static readonly DateTime Dia = new(2026, 11, 10);

    private static DisponibilidadTecnicosCalculator.Ocupacion Orden(string numero, int hora, int minutos, double? duracionHoras) =>
        new(numero, Dia.AddHours(hora).AddMinutes(minutos), duracionHoras is null ? null : TimeSpan.FromHours(duracionHoras.Value));

    [Fact]
    public void DetectaUnaOrdenQueSeSuperponeAunqueEmpieceAOtraHora()
    {
        var ocupaciones = new[] { Orden("ORD-000001", 8, 0, 2) };

        var choque = DisponibilidadTecnicosCalculator.BuscarChoque(ocupaciones, Dia.AddHours(9), TimeSpan.FromHours(2));

        Assert.Equal("ORD-000001", choque?.NumeroOrden);
    }

    [Fact]
    public void OrdenesSeguidasNoChocan()
    {
        var ocupaciones = new[] { Orden("ORD-000001", 8, 0, 2) };

        Assert.Null(DisponibilidadTecnicosCalculator.BuscarChoque(ocupaciones, Dia.AddHours(10), TimeSpan.FromHours(1)));
        Assert.Null(DisponibilidadTecnicosCalculator.BuscarChoque(ocupaciones, Dia.AddHours(6), TimeSpan.FromHours(2)));
    }

    [Fact]
    public void UnaOrdenSinDuracionConocidaOcupaElDiaCompleto()
    {
        var ocupaciones = new[] { Orden("ORD-000002", 8, 0, null) };

        var choque = DisponibilidadTecnicosCalculator.BuscarChoque(ocupaciones, Dia.AddHours(15), TimeSpan.FromHours(1));

        Assert.Equal("ORD-000002", choque?.NumeroOrden);
    }

    [Fact]
    public void SiLaOrdenNuevaNoTieneDuracionSeRevisaSoloSuHoraDeInicio()
    {
        var ocupaciones = new[] { Orden("ORD-000001", 8, 0, 2) };

        Assert.NotNull(DisponibilidadTecnicosCalculator.BuscarChoque(ocupaciones, Dia.AddHours(9).AddMinutes(30), null));
        Assert.Null(DisponibilidadTecnicosCalculator.BuscarChoque(ocupaciones, Dia.AddHours(7).AddMinutes(30), null));
    }

    [Fact]
    public void UnaOrdenDelDiaAnteriorQuePasaLaMedianocheChoca()
    {
        var ocupaciones = new[] { Orden("ORD-000003", -2, 0, 4) };

        var choque = DisponibilidadTecnicosCalculator.BuscarChoque(ocupaciones, Dia.AddHours(1), TimeSpan.FromHours(1));

        Assert.Equal("ORD-000003", choque?.NumeroOrden);
    }
}
