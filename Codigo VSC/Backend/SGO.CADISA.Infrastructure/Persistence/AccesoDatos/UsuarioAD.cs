using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class UsuarioAD(CadisaDbContext dbContext) : IUsuarioAD
{
    public async Task<int> AgregarUsuarioAsync(
        Usuario usuario, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(usuario.Nombre) || string.IsNullOrWhiteSpace(usuario.Correo) ||
            usuario.EstadoId <= 0 || usuario.RolId <= 0)
            throw new ArgumentException("El usuario requiere nombre, correo, estado y rol.", nameof(usuario));

        var entity = new SecurityUser
        {
            Name = usuario.Nombre.Trim(),
            Email = usuario.Correo.Trim(),
            StateId = usuario.EstadoId,
            EmployeeId = usuario.EmpleadoId,
            RoleId = usuario.RolId,
            PasswordHash = string.IsNullOrEmpty(usuario.PasswordHash) ? null : usuario.PasswordHash
        };
        dbContext.Users.Add(entity);
        await dbContext.SaveChangesAsync(cancellationToken);
        return entity.Id;
    }

    public async Task<Usuario?> ObtenerUsuarioPorIdAsync(
        int usuarioId, CancellationToken cancellationToken = default)
    {
        return await dbContext.Users.AsNoTracking()
            .Where(user => user.Id == usuarioId)
            .Select(user => new Usuario
            {
                UsuarioId = user.Id,
                EstadoId = user.StateId,
                EmpleadoId = user.EmployeeId,
                RolId = user.RoleId,
                Nombre = user.Name,
                Correo = user.Email
            })
            .FirstOrDefaultAsync(cancellationToken);
    }

    public Task<string?> ObtenerPasswordHashAsync(
        int usuarioId, CancellationToken cancellationToken = default) =>
        dbContext.Users.AsNoTracking()
            .Where(user => user.Id == usuarioId)
            .Select(user => user.PasswordHash)
            .FirstOrDefaultAsync(cancellationToken);

    public async Task<bool> ActualizarUsuarioAsync(
        Usuario usuario, CancellationToken cancellationToken = default)
    {
        var entity = await dbContext.Users.FirstOrDefaultAsync(
            user => user.Id == usuario.UsuarioId, cancellationToken);
        if (entity is null) return false;

        if (!string.IsNullOrWhiteSpace(usuario.Nombre)) entity.Name = usuario.Nombre.Trim();
        if (!string.IsNullOrWhiteSpace(usuario.Correo)) entity.Email = usuario.Correo.Trim();
        if (usuario.EstadoId > 0) entity.StateId = usuario.EstadoId;
        entity.EmployeeId = usuario.EmpleadoId;
        if (usuario.RolId > 0 && entity.RoleId != usuario.RolId)
        {
            dbContext.SecurityAudits.Add(new SecurityAudit
            {
                UserId = entity.Id, Event = "RolCambiado", Detail = $"RolID {entity.RoleId} → {usuario.RolId}"
            });
            entity.RoleId = usuario.RolId;
        }
        if (!string.IsNullOrEmpty(usuario.PasswordHash)) entity.PasswordHash = usuario.PasswordHash;
        await dbContext.SaveChangesAsync(cancellationToken);
        return true;
    }

    public async Task<bool> ActualizarContraseñaAsync(
        Usuario usuario, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(usuario.PasswordHash)) return false;
        var entity = await dbContext.Users.FirstOrDefaultAsync(
            user => user.Id == usuario.UsuarioId, cancellationToken);
        if (entity is null) return false;

        entity.PasswordHash = usuario.PasswordHash;
        dbContext.SecurityAudits.Add(new SecurityAudit
        {
            UserId = entity.Id, ActorUserId = entity.Id, Event = "ContrasenaCambiada"
        });
        await dbContext.SaveChangesAsync(cancellationToken);
        return true;
    }
}
