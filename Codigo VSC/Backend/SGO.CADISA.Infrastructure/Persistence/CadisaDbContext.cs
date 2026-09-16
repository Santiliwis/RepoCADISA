using Microsoft.EntityFrameworkCore;

namespace SGO.CADISA.Infrastructure.Persistence;

public sealed class CadisaDbContext(DbContextOptions<CadisaDbContext> options) : DbContext(options);
