using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence;

public sealed class CadisaDbContext(DbContextOptions<CadisaDbContext> options) : DbContext(options)
{
    public DbSet<Empleado> Empleados => Set<Empleado>();
}
