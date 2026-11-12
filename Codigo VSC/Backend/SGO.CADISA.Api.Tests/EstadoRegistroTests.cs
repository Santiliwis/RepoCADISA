using SGO.CADISA.Application.Objetos;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// RM-10-02: activar o desactivar usuarios, clientes y técnicos.
public sealed class EstadoRegistroTests
{
    private const int Actor = 7;

    [Theory]
    [InlineData("usuario", TipoRegistro.Usuario)]
    [InlineData("Clientes", TipoRegistro.Cliente)]
    [InlineData("tecnico", TipoRegistro.Tecnico)]
    [InlineData("técnico", TipoRegistro.Tecnico)]
    public void ReconoceElTipoDeRegistro(string texto, TipoRegistro esperado)
    {
        Assert.Equal(esperado, ReglasEstadoRegistro.Tipo(texto));
    }

    [Theory]
    [InlineData("factura")]
    [InlineData("")]
    [InlineData(null)]
    public void TipoDesconocidoNoSeAcepta(string? texto)
    {
        Assert.Null(ReglasEstadoRegistro.Tipo(texto));
    }

    [Fact]
    public void DesactivarExigeMotivo()
    {
        Assert.NotNull(ReglasEstadoRegistro.Validar(TipoRegistro.Cliente, 3, new(false, null), Actor));
        Assert.NotNull(ReglasEstadoRegistro.Validar(TipoRegistro.Cliente, 3, new(false, "   "), Actor));
        Assert.NotNull(ReglasEstadoRegistro.Validar(TipoRegistro.Cliente, 3, new(false, "abc"), Actor));
        Assert.Null(ReglasEstadoRegistro.Validar(TipoRegistro.Cliente, 3, new(false, "Cerró el negocio"), Actor));
    }

    [Fact]
    public void ReactivarNoExigeMotivo()
    {
        Assert.Null(ReglasEstadoRegistro.Validar(TipoRegistro.Tecnico, 3, new(true, null), Actor));
    }

    [Fact]
    public void MotivoDemasiadoLargoSeRechaza()
    {
        var motivo = new string('a', ReglasEstadoRegistro.LargoMaximoMotivo + 1);

        Assert.NotNull(ReglasEstadoRegistro.Validar(TipoRegistro.Usuario, 3, new(false, motivo), Actor));
    }

    [Fact]
    public void ElAdministradorNoPuedeDesactivarSuPropiaCuenta()
    {
        var error = ReglasEstadoRegistro.Validar(TipoRegistro.Usuario, Actor, new(false, "Prueba de bloqueo"), Actor);

        Assert.NotNull(error);
        Assert.Contains("propia cuenta", error, StringComparison.Ordinal);
    }

    [Fact]
    public void ElMismoIdDeOtroTipoNoEsLaCuentaPropia()
    {
        Assert.Null(ReglasEstadoRegistro.Validar(TipoRegistro.Cliente, Actor, new(false, "Cliente duplicado"), Actor));
    }

    [Fact]
    public void ElDetalleDeBitacoraCabeEnLaColumna()
    {
        var motivo = new string('m', ReglasEstadoRegistro.LargoMaximoMotivo);

        var detalle = ReglasEstadoRegistro.Detalle(TipoRegistro.Tecnico, 123456, motivo);

        Assert.True(detalle.Length <= 200, $"Detalle de {detalle.Length} caracteres.");
        Assert.StartsWith("Tipo=Tecnico;Id=123456;Motivo=", detalle, StringComparison.Ordinal);
    }
}
