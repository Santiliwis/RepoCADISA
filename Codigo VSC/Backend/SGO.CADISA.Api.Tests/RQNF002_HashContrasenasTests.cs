using System.Buffers.Binary;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// RQNF-002: las contraseñas se guardan con hash adaptativo y sal, nunca como texto reversible.
// El sistema usa dos hashers sobre la misma columna dbo.Usuario.PasswordHash:
// - PasswordHasher<SecurityUser> en AuthenticationEndpoints (inicio de sesión, activación y restablecimiento);
// - IPasswordHasher<Usuario> del contenedor en CambiarContraseña / ComprobarUsuario (RM-01-05).
public sealed class RQNF002HashContrasenasTests : IClassFixture<CadisaApiFactory>
{
    private const string Contrasena = "Cadisa#2026Segura";

    // Formato V3 de ASP.NET Core Identity: 0x01 | PRF | iteraciones | largo de sal | sal | subclave.
    private const byte MarcadorFormatoV3 = 0x01;
    private const uint PrfHmacSha512 = 2;
    private const int IteracionesMinimas = 100_000;
    private const int LargoMinimoSal = 16;

    private readonly CadisaApiFactory _factory;

    public RQNF002HashContrasenasTests(CadisaApiFactory factory) => _factory = factory;

    public static TheoryData<string> Hashers => new() { "SecurityUser", "Usuario" };

    [Theory]
    [MemberData(nameof(Hashers))]
    public void ElHashUsaPbkdf2ConHmacSha512SalEIteracionesAdaptativas(string hasher)
    {
        var bytes = Convert.FromBase64String(Hashear(hasher, Contrasena));

        Assert.Equal(MarcadorFormatoV3, bytes[0]);
        Assert.Equal(PrfHmacSha512, BinaryPrimitives.ReadUInt32BigEndian(bytes.AsSpan(1, 4)));
        Assert.True(BinaryPrimitives.ReadUInt32BigEndian(bytes.AsSpan(5, 4)) >= IteracionesMinimas);
        Assert.True(BinaryPrimitives.ReadUInt32BigEndian(bytes.AsSpan(9, 4)) >= LargoMinimoSal);
    }

    [Theory]
    [MemberData(nameof(Hashers))]
    public void LaMismaContrasenaProduceHashesDistintosPorLaSal(string hasher)
    {
        Assert.NotEqual(Hashear(hasher, Contrasena), Hashear(hasher, Contrasena));
    }

    [Theory]
    [MemberData(nameof(Hashers))]
    public void ElHashNoContieneLaContrasenaLegible(string hasher)
    {
        var hash = Hashear(hasher, Contrasena);

        Assert.DoesNotContain(Contrasena, hash, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain(
            Contrasena,
            System.Text.Encoding.UTF8.GetString(Convert.FromBase64String(hash)),
            StringComparison.OrdinalIgnoreCase);
    }

    [Theory]
    [MemberData(nameof(Hashers))]
    public void SoloLaContrasenaCorrectaVerificaContraElHash(string hasher)
    {
        var hash = Hashear(hasher, Contrasena);

        Assert.Equal(PasswordVerificationResult.Success, Verificar(hasher, hash, Contrasena));
        Assert.Equal(PasswordVerificationResult.Failed, Verificar(hasher, hash, Contrasena + "x"));
        Assert.Equal(PasswordVerificationResult.Failed, Verificar(hasher, hash, Contrasena.ToUpperInvariant()));
    }

    [Fact]
    public void LaTablaUsuarioSoloGuardaElHashDeLaContrasena()
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<CadisaDbContext>();
        var columnas = db.Model.FindEntityType(typeof(SecurityUser))!
            .GetProperties()
            .Select(propiedad => propiedad.GetColumnName())
            .ToList();

        Assert.Contains("PasswordHash", columnas);
        Assert.DoesNotContain(columnas, columna =>
            columna != "PasswordHash"
            && (columna.Contains("Password", StringComparison.OrdinalIgnoreCase)
                || columna.Contains("Contrasena", StringComparison.OrdinalIgnoreCase)
                || columna.Contains("Contraseña", StringComparison.OrdinalIgnoreCase)));
    }

    private string Hashear(string hasher, string contrasena) => hasher switch
    {
        "SecurityUser" => new PasswordHasher<SecurityUser>().HashPassword(UsuarioSeguridad(), contrasena),
        _ => HasherDelContenedor().HashPassword(new Usuario(), contrasena),
    };

    private PasswordVerificationResult Verificar(string hasher, string hash, string contrasena) => hasher switch
    {
        "SecurityUser" => new PasswordHasher<SecurityUser>().VerifyHashedPassword(UsuarioSeguridad(), hash, contrasena),
        _ => HasherDelContenedor().VerifyHashedPassword(new Usuario(), hash, contrasena),
    };

    private IPasswordHasher<Usuario> HasherDelContenedor() =>
        _factory.Services.GetRequiredService<IPasswordHasher<Usuario>>();

    private static SecurityUser UsuarioSeguridad() => new()
    {
        Name = "Prueba RQNF-002",
        Email = "rqnf002@cadisa.test",
    };
}
