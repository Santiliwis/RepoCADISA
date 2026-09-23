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
    public DbSet<Cliente> Clientes => Set<Cliente>();
    public DbSet<Provincia> Provincias => Set<Provincia>();
    public DbSet<Canton> Cantones => Set<Canton>();
    public DbSet<Distrito> Distritos => Set<Distrito>();
    public DbSet<TipoPago> TiposPago => Set<TipoPago>();
    public DbSet<Empresa> Empresas => Set<Empresa>();
    public DbSet<Direccion> Direcciones => Set<Direccion>();           
}
