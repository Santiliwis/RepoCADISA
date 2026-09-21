using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ClienteCatalogosAD(CadisaDbContext dbContext)
    : IClienteCatalogosAD
{
    public async Task<List<Provincia>> ObtenerProvinciasAsync(
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Provincias
            .AsNoTracking()
            .OrderBy(p => p.ProvinciaID)
            .ToListAsync(cancellationToken);
    }

    public async Task<List<Canton>> ObtenerCantonesPorProvinciaAsync(
        int provinciaId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Cantones
            .AsNoTracking()
            .Where(c => c.ProvinciaID == provinciaId)
            .OrderBy(c => c.CantonID)
            .ToListAsync(cancellationToken);
    }

    public async Task<List<Distrito>> ObtenerDistritosPorCantonAsync(
        int cantonId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Distritos
            .AsNoTracking()
            .Where(d => d.CantonID == cantonId)
            .OrderBy(d => d.DistritoID)
            .ToListAsync(cancellationToken);
    }

    public async Task<List<TipoPago>> ObtenerTiposPagoAsync(
        CancellationToken cancellationToken = default)
    {
        return await dbContext.TiposPago
            .AsNoTracking()
            .OrderBy(t => t.TipoPagoID)
            .ToListAsync(cancellationToken);
    }
}