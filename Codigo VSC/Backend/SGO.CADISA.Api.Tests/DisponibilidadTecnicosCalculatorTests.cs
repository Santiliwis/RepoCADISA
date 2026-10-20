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
}
