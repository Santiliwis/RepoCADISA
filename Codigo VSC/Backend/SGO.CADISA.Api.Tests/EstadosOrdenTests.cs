using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Api.Tests;

public sealed class EstadosOrdenTests
{
    [Theory]
    [InlineData("Finalizada")]
    [InlineData(" finalizada ")]
    [InlineData("Terminada")]
    [InlineData("Cancelada")]
    public void ReconoceLosEstadosCerrados(string estado)
    {
        Assert.True(EstadosOrden.EsFinal(estado));
    }

    [Theory]
    [InlineData("Pendiente")]
    [InlineData("Asignada")]
    [InlineData("En progreso")]
    [InlineData("Reprogramada")]
    [InlineData("")]
    [InlineData(null)]
    public void NoConsideraCerradosLosEstadosAbiertos(string? estado)
    {
        Assert.False(EstadosOrden.EsFinal(estado));
    }
}
