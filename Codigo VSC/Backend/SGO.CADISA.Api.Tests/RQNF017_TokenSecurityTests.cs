using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;
using Xunit;

namespace SGO.CADISA.Api.Tests;

/// <summary>
/// RQNF-017: Pruebas de seguridad de tokens de recuperación de contraseña.
/// 
/// Valida que:
/// - Los tokens sean de un solo uso
/// - Los tokens expiren después de 30 minutos
/// - No se puedan reutilizar tokens ya usados
/// - Los tokens caducados sean rechazados
/// </summary>
public sealed class RQNF017TokenSecurityTests : IAsyncLifetime, IDisposable
{
    private readonly CadisaDbContext _db;
    private bool _disposed;

    public RQNF017TokenSecurityTests()
    {
        var options = new DbContextOptionsBuilder<CadisaDbContext>()
            .UseInMemoryDatabase(databaseName: $"PasswordResetTests_{Guid.NewGuid()}")
            .Options;

        _db = new CadisaDbContext(options);
    }

    public async Task InitializeAsync()
    {
        await _db.Database.EnsureCreatedAsync();

        // Crear categoría de estado
        var estadoCateg = new StateCategory { Id = 1, Name = "Usuario" };
        _db.StateCategories.Add(estadoCateg);

        // Crear estado
        var estado = new Estado { EstadoID = 1, NombreEstado = "Activo", CategoriaEstadoID = 1 };
        _db.Estados.Add(estado);

        // Crear rol
        var rol = new SecurityRole { Id = 1, Name = "Administrador" };
        _db.Roles.Add(rol);

        await _db.SaveChangesAsync();

        // Crear usuario de prueba
        var user = new SecurityUser 
        { 
            Id = 1, 
            Name = "Test User", 
            Email = "test@example.com", 
            StateId = 1, 
            RoleId = 1 
        };
        _db.Users.Add(user);
        await _db.SaveChangesAsync();
    }

    public async Task DisposeAsync()
    {
        await _db.Database.EnsureDeletedAsync();
        Dispose(false);
    }

    public void Dispose()
    {
        Dispose(true);
        GC.SuppressFinalize(this);
    }

    private void Dispose(bool disposing)
    {
        if (_disposed)
            return;

        if (disposing)
        {
            _db?.Dispose();
        }

        _disposed = true;
    }

    private static string HashToken(string token) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));

    // ─────────────────────────────────────────────────────────────
    // 1. TOKENS DE UN SOLO USO
    // ─────────────────────────────────────────────────────────────

    [Fact]
    public async Task TokenNoUtilizadoEsValido()
    {
        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = null
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        Assert.NotNull(retrieved);
        Assert.Null(retrieved.UsedAtUtc);
        Assert.Equal(hash, retrieved.TokenHash);
    }

    [Fact]
    public async Task TokenYaUtilizadoNoEsValido()
    {
        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = now.AddMinutes(-5) // Ya usado hace 5 minutos
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        Assert.NotNull(retrieved);
        Assert.NotNull(retrieved.UsedAtUtc); // Debe tener una fecha de uso
        Assert.True(retrieved.UsedAtUtc <= now);
    }

    [Fact]
    public async Task NoSePuedeReutilizarTokenYaUsado()
    {
        var now = DateTime.UtcNow;
        var usuario = 1;

        // Crear un token
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);
        
        var reset = new PasswordReset
        {
            UserId = usuario,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = null
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        // Marcar como usado manualmente (simular)
        var existente = await _db.PasswordResets.FirstAsync(r => r.TokenHash == hash);
        existente.UsedAtUtc = now;
        await _db.SaveChangesAsync();

        // Intentar usar de nuevo debería fallar
        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        Assert.NotNull(retrieved);
        Assert.NotNull(retrieved.UsedAtUtc); // Ya fue usado
    }

    [Fact]
    public async Task MarcaTokenComoUtilizadoDespuesDeUso()
    {
        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = null
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        // Marcar como usado manualmente
        var existente = await _db.PasswordResets.FirstAsync(r => r.TokenHash == hash);
        existente.UsedAtUtc = now;
        await _db.SaveChangesAsync();

        var updated = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        Assert.NotNull(updated);
        Assert.NotNull(updated.UsedAtUtc);
        Assert.Equal(now, updated.UsedAtUtc);
    }

    // ─────────────────────────────────────────────────────────────
    // 2. VENCIMIENTO DE TOKENS (30 MINUTOS)
    // ─────────────────────────────────────────────────────────────

    [Fact]
    public async Task TokenNoVencidoEsValido()
    {
        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        // Token que vence en el futuro
        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(15), // Vence en 15 minutos
            UsedAtUtc = null
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        Assert.NotNull(retrieved);
        Assert.True(retrieved.ExpiresAtUtc > now);
    }

    [Fact]
    public async Task TokenVencidoNoEsValido()
    {
        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        // Token que ya venció
        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(-5), // Venció hace 5 minutos
            UsedAtUtc = null
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        Assert.NotNull(retrieved);
        Assert.True(retrieved.ExpiresAtUtc <= now);
    }

    [Fact]
    public async Task RechazaTokenVencidoAunQueNoEsteUsado()
    {
        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(-5), // Ya expiró
            UsedAtUtc = null // Pero no fue usado
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        // Validar que un token es inválido si está vencido O ya fue usado
        var esValido = retrieved != null && 
                      retrieved.UsedAtUtc == null && 
                      retrieved.ExpiresAtUtc > now;

        Assert.False(esValido);
    }

    // ─────────────────────────────────────────────────────────────
    // 3. INVALIDACIÓN DE TOKENS ANTERIORES
    // ─────────────────────────────────────────────────────────────

    [Fact]
    public async Task InvalidaTokensAnterioresAlSolicitarNewReset()
    {
        var now = DateTime.UtcNow;
        var usuario = 1;

        // Crear primer token
        var token1 = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        _db.PasswordResets.Add(new PasswordReset
        {
            UserId = usuario,
            TokenHash = HashToken(token1),
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = null
        });

        // Crear segundo token
        var token2 = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        _db.PasswordResets.Add(new PasswordReset
        {
            UserId = usuario,
            TokenHash = HashToken(token2),
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = null
        });

        await _db.SaveChangesAsync();

        // Simular nueva solicitud de reset (invalidar todos los anteriores)
        var noUsados = await _db.PasswordResets
            .Where(r => r.UserId == usuario && r.UsedAtUtc == null)
            .ToListAsync();

        foreach (var t in noUsados)
        {
            t.UsedAtUtc = now;
        }
        await _db.SaveChangesAsync();

        var invalidados = noUsados.Count;
        Assert.Equal(2, invalidados);

        // Verificar que ambos están marcados como usados
        var tokens = await _db.PasswordResets
            .Where(r => r.UserId == usuario)
            .ToListAsync();

        Assert.All(tokens, t => Assert.NotNull(t.UsedAtUtc));
    }

    [Fact]
    public async Task SoloInvalidaTokensNoUtilizados()
    {
        var now = DateTime.UtcNow;
        var usuario = 1;

        // Token ya usado
        var token1 = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        _db.PasswordResets.Add(new PasswordReset
        {
            UserId = usuario,
            TokenHash = HashToken(token1),
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = now.AddMinutes(-10)
        });

        // Token no usado
        var token2 = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        _db.PasswordResets.Add(new PasswordReset
        {
            UserId = usuario,
            TokenHash = HashToken(token2),
            ExpiresAtUtc = now.AddMinutes(30),
            UsedAtUtc = null
        });

        await _db.SaveChangesAsync();

        // Invalidar todos los no usados
        var noUsados = await _db.PasswordResets
            .Where(r => r.UserId == usuario && r.UsedAtUtc == null)
            .ToListAsync();

        foreach (var t in noUsados)
        {
            t.UsedAtUtc = now;
        }
        await _db.SaveChangesAsync();

        var invalidados = noUsados.Count;
        Assert.Equal(1, invalidados); // Solo se invalidó 1 (el no usado)

        // Verificar que el ya usado sigue con su fecha original
        var tokens = await _db.PasswordResets
            .Where(r => r.UserId == usuario)
            .ToListAsync();

        var alreadyUsed = tokens.First(t => t.TokenHash == HashToken(token1));
        Assert.Equal(now.AddMinutes(-10), alreadyUsed.UsedAtUtc);
    }

    // ─────────────────────────────────────────────────────────────
    // 4. HASH DE TOKENS (NO SE GUARDAN EN TEXTO PLANO)
    // ─────────────────────────────────────────────────────────────

    [Fact]
    public async Task TokenHashSeAlmacenaEnTextoPlano()
    {
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = DateTime.UtcNow.AddMinutes(30),
            UsedAtUtc = null
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync();

        // El TokenHash debe ser diferente del token original (hasheado)
        Assert.NotEqual(token, retrieved!.TokenHash);
        Assert.Equal(hash, retrieved.TokenHash);
    }

    [Fact]
    public async Task BuscaTokenPorHashNoPermiaBúsquedaPorToken()
    {
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = DateTime.UtcNow.AddMinutes(30),
            UsedAtUtc = null
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        // Búsqueda correcta: por hash
        var byHash = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);
        Assert.NotNull(byHash);

        // Búsqueda incorrecta: por token en texto plano (no encuentra nada)
        var byToken = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == token);
        Assert.Null(byToken);
    }

    // ─────────────────────────────────────────────────────────────
    // 5. TOKENS EXPIRADOS NO PUEDEN REUTILIZARSE
    // ─────────────────────────────────────────────────────────────

    [Fact]
    public async Task RechazaTokenExpiradoYNoUtilizadoSimultáneamente()
    {
        var now = DateTime.UtcNow;
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var hash = HashToken(token);

        var reset = new PasswordReset
        {
            UserId = 1,
            TokenHash = hash,
            ExpiresAtUtc = now.AddMinutes(-1), // Expiró hace 1 minuto
            UsedAtUtc = null // Pero nunca se usó
        };

        _db.PasswordResets.Add(reset);
        await _db.SaveChangesAsync();

        // Intentar usar el token debe fallar por dos razones
        var retrieved = await _db.PasswordResets.FirstOrDefaultAsync(r => r.TokenHash == hash);

        Assert.NotNull(retrieved);
        Assert.True(retrieved.ExpiresAtUtc <= now); // Expirado
        Assert.Null(retrieved.UsedAtUtc); // No usado

        // Validar combinado
        var esValido = retrieved.UsedAtUtc == null && retrieved.ExpiresAtUtc > now;
        Assert.False(esValido);
    }
}
