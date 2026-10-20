using SGO.CADISA.Application.LogicaNegocio.Clientes.Validaciones;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class RQNF015ValidacionesUsuarioTests
{
    private static readonly string[] RolesPermitidos =
        ["Administrador", "Operaciones", "Tecnico", "Gerente", "Facturacion"];

    // ─────────────────────────────────────────────
    // NOMBRE
    // ─────────────────────────────────────────────

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void NombreRechazaVacios(string? nombre)
    {
        Assert.False(ValidacionesUsuario.EsNombreValido(nombre));
    }

    [Fact]
    public void NombreRechazaExcedeLimite()
    {
        var nombre = new string('a', 151);
        Assert.False(ValidacionesUsuario.EsNombreValido(nombre));
    }

    [Fact]
    public void NombreAceptaExactamenteEnElLimite()
    {
        var nombre = new string('a', 150);
        Assert.True(ValidacionesUsuario.EsNombreValido(nombre));
    }

    [Fact]
    public void NombreAceptaTextoNormal()
    {
        Assert.True(ValidacionesUsuario.EsNombreValido("Ana María Jiménez"));
    }

    // ─────────────────────────────────────────────
    // CORREO
    // ─────────────────────────────────────────────

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("noesuncorreo")]
    [InlineData("sin@dominio")]
    [InlineData("@sinusuario.com")]
    public void CorreoRechazaValoresInvalidos(string? correo)
    {
        Assert.False(ValidacionesUsuario.EsCorreoValido(correo));
    }

    [Theory]
    [InlineData("usuario@dominio.com")]
    [InlineData("a.b.c@sub.dominio.co.cr")]
    public void CorreoAceptaValoresValidos(string correo)
    {
        Assert.True(ValidacionesUsuario.EsCorreoValido(correo));
    }

    // ─────────────────────────────────────────────
    // ROL
    // ─────────────────────────────────────────────

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("SuperAdmin")]
    [InlineData("Root")]
    public void RolRechazaValoresInvalidos(string? rol)
    {
        Assert.False(ValidacionesUsuario.EsRolValido(rol, RolesPermitidos));
    }

    [Theory]
    [InlineData("Administrador")]
    [InlineData("Operaciones")]
    [InlineData("Tecnico")]
    [InlineData("Gerente")]
    [InlineData("Facturacion")]
    public void RolAceptaValoresValidos(string rol)
    {
        Assert.True(ValidacionesUsuario.EsRolValido(rol, RolesPermitidos));
    }

    // ─────────────────────────────────────────────
    // PASSWORD
    // ─────────────────────────────────────────────

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("corta1")]                 // < 12
    [InlineData("todominusculas1")]        // sin mayúscula
    [InlineData("TODOMAYUSCULAS1")]        // sin minúscula
    [InlineData("SinNumerosAqui")]         // sin número
    [InlineData("123456789012")]           // solo números
    public void PasswordRechazaValoresInvalidos(string? password)
    {
        Assert.False(ValidacionesUsuario.EsPasswordValido(password));
    }

    [Theory]
    [InlineData("Password1234")]           // 12 chars exactos
    [InlineData("MiClaveSegura2025")]
    [InlineData("Abcdefghijkl1")]
    public void PasswordAceptaValoresValidos(string password)
    {
        Assert.True(ValidacionesUsuario.EsPasswordValido(password));
    }

    // ─────────────────────────────────────────────
    // TOKEN
    // ─────────────────────────────────────────────

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("corto")]
    [InlineData("ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ")] // 64 pero no hex
    public void TokenRechazaValoresInvalidos(string? token)
    {
        Assert.False(ValidacionesUsuario.EsTokenValido(token));
    }

    [Fact]
    public void TokenAceptaHexValido()
    {
        var token = new string('A', 64);
        Assert.True(ValidacionesUsuario.EsTokenValido(token));
    }

    [Fact]
    public void TokenRechazaLongitudIncorrecta()
    {
        var token = new string('A', 63);
        Assert.False(ValidacionesUsuario.EsTokenValido(token));
    }
}
