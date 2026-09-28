using SGO.CADISA.Application.LogicaNegocio.Clientes.Validaciones;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class RQNF015ValidacionesClienteTests
{
    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("12345678")]
    [InlineData("1234567890")]
    [InlineData("abcdefghi")]
    [InlineData("123-456-78")]
    public void CedulaFisicaRechazaValoresInvalidos(string? cedula)
    {
        Assert.False(ValidacionesCliente.EsCedulaFisicaValida(cedula));
    }

    [Theory]
    [InlineData("123456789")]
    [InlineData("1-2345-6789")]
    [InlineData("  123456789  ")]
    public void CedulaFisicaAceptaValoresValidos(string cedula)
    {
        Assert.True(ValidacionesCliente.EsCedulaFisicaValida(cedula));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("123456789")]
    [InlineData("12345678901")]
    [InlineData("abcdefghij")]
    public void CedulaJuridicaRechazaValoresInvalidos(string? cedula)
    {
        Assert.False(ValidacionesCliente.EsCedulaJuridicaValida(cedula));
    }

    [Theory]
    [InlineData("1234567890")]
    [InlineData("3-101-234567")]
    public void CedulaJuridicaAceptaValoresValidos(string cedula)
    {
        Assert.True(ValidacionesCliente.EsCedulaJuridicaValida(cedula));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("1234567")]
    [InlineData("123456789")]
    [InlineData("abcdefgh")]
    public void TelefonoRechazaValoresInvalidos(string? telefono)
    {
        Assert.False(ValidacionesCliente.EsTelefonoValido(telefono));
    }

    [Theory]
    [InlineData("12345678")]
    [InlineData("8888-8888")]
    [InlineData("  12345678  ")]
    public void TelefonoAceptaValoresValidos(string telefono)
    {
        Assert.True(ValidacionesCliente.EsTelefonoValido(telefono));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("noesuncorreo")]
    [InlineData("@sinusuario.com")]
    [InlineData("sin@dominio")]
    [InlineData("con espacios@dominio.com")]
    [InlineData("doble@@dominio.com")]
    public void CorreoRechazaValoresInvalidos(string? correo)
    {
        Assert.False(ValidacionesCliente.EsCorreoValido(correo));
    }

    [Theory]
    [InlineData("usuario@dominio.com")]
    [InlineData("a.b.c@sub.dominio.co.cr")]
    [InlineData("nombre+etiqueta@dominio.com")]
    public void CorreoAceptaValoresValidos(string correo)
    {
        Assert.True(ValidacionesCliente.EsCorreoValido(correo));
    }

    [Fact]
    public void CorreoRechazaLongitudExcesiva()
    {
        var local = new string('a', 250);
        var correo = $"{local}@dominio.com";
        Assert.False(ValidacionesCliente.EsCorreoValido(correo));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void TextoObligatorioRechazaVacios(string? valor)
    {
        Assert.False(ValidacionesCliente.EsTextoObligatorioValido(valor, 100));
    }

    [Fact]
    public void TextoObligatorioRechazaExcedeLimite()
    {
        var texto = new string('a', 101);
        Assert.False(ValidacionesCliente.EsTextoObligatorioValido(texto, 100));
    }

    [Fact]
    public void TextoObligatorioAceptaExactamenteEnElLimite()
    {
        var texto = new string('a', 100);
        Assert.True(ValidacionesCliente.EsTextoObligatorioValido(texto, 100));
    }

    [Fact]
    public void TextoObligatorioAceptaTextoNormal()
    {
        Assert.True(ValidacionesCliente.EsTextoObligatorioValido("Juan Perez", 100));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    public void TextoOpcionalAceptaVacios(string? valor)
    {
        Assert.True(ValidacionesCliente.EsTextoOpcionalValido(valor, 100));
    }

    [Fact]
    public void TextoOpcionalRechazaExcedeLimite()
    {
        var texto = new string('a', 101);
        Assert.False(ValidacionesCliente.EsTextoOpcionalValido(texto, 100));
    }

    [Fact]
    public void TextoOpcionalAceptaEnElLimite()
    {
        var texto = new string('a', 100);
        Assert.True(ValidacionesCliente.EsTextoOpcionalValido(texto, 100));
    }
}
