using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence;

public sealed class CadisaDbContext(DbContextOptions<CadisaDbContext> options) : DbContext(options)
{
    public DbSet<Empleado> Empleados => Set<Empleado>();
    public DbSet<Persona> Personas => Set<Persona>();
    public DbSet<Estado> Estados => Set<Estado>();
    public DbSet<Correo> Correos => Set<Correo>();
    public DbSet<Telefono> Telefonos => Set<Telefono>();
    public DbSet<Usuario> Usuarios => Set<Usuario>();
}
