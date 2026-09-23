using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class UsuarioAD(CadisaDbContext dbContext) : IUsuarioAD
{
    public async Task<int> AgregarUsuarioAsync(
        Usuario usuario,
        CancellationToken cancellationToken = default)
    {
        dbContext.Usuarios.Add(usuario);

        await dbContext.SaveChangesAsync(cancellationToken);

        return usuario.UsuarioId;
    }

    public async Task<Usuario?> ObtenerUsuarioPorIdAsync(
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Usuarios.FindAsync(new object[] { usuarioId }, cancellationToken);
    }

    public async Task<string?> ObtenerPasswordHashAsync(
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Usuarios
            .Where(usuario => usuario.UsuarioId == usuarioId)
            .Select(usuario => usuario.PasswordHash)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<bool> ActualizarUsuarioAsync(
        Usuario usuario,
        CancellationToken cancellationToken = default)
    {
        var existeUsuario = await dbContext.Usuarios
            .FirstOrDefaultAsync(
            actual => actual.UsuarioId == usuario.UsuarioId,
            cancellationToken);

        if (existeUsuario != null)
        {
        existeUsuario.EmpleadoId = usuario.EmpleadoId;
        existeUsuario.EstadoId = usuario.EstadoId;
        existeUsuario.RolId = usuario.RolId;
        existeUsuario.PasswordHash = usuario.PasswordHash;

        await dbContext.SaveChangesAsync(cancellationToken);
        return true;
        }
        else
        {
            return false;
        }
            
    } 
    public async Task<bool> ActualizarContraseñaAsync(
        Usuario usuario,
        CancellationToken cancellationToken = default)
    {
        var existeUsuario = await dbContext.Usuarios
            .FirstAsync(
                actual => actual.UsuarioId == usuario.UsuarioId,
                cancellationToken);

        existeUsuario.PasswordHash = usuario.PasswordHash;

        await dbContext.SaveChangesAsync(cancellationToken);
        return true;
    }
}