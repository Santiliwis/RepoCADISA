using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class RegistroServicioAD(CadisaDbContext dbContext)
    : IRegistroServicioAD
{
    public async Task<bool> ExisteCodigoAsync(
        string codigo,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Servicios
            .AsNoTracking()
            .AnyAsync(
                s => s.Codigo == codigo,
                cancellationToken);
    }

    public async Task<List<string>> ObtenerCodigosAsync(
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Servicios
            .AsNoTracking()
            .Select(s => s.Codigo)
            .ToListAsync(cancellationToken);
    }

    public async Task<bool> ExisteCategoriaAsync(
        int categoriaServicioId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.CategoriasServicio
            .AsNoTracking()
            .AnyAsync(
                c => c.CategoriaServicioID == categoriaServicioId,
                cancellationToken);
    }

    public async Task<int?> ObtenerEstadoActivoServicioAsync(
    CancellationToken cancellationToken = default)
    {
        return await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Servicios"
            && estado.NombreEstado == "Activo"
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<List<CategoriaServicio>> ObtenerCategoriasAsync(
        CancellationToken cancellationToken = default)
    {
        return await dbContext.CategoriasServicio
            .AsNoTracking()
            .OrderBy(c => c.DescripcionCategoriaServicio)
            .ToListAsync(cancellationToken);
    }

    public async Task<int> RegistrarAsync(
        Servicio servicio,
        CancellationToken cancellationToken = default)
    {
        dbContext.Servicios.Add(servicio);

        await dbContext.SaveChangesAsync(cancellationToken);

        return servicio.ServicioID;
    }
    public async Task<List<Servicio>> ObtenerServiciosActivosAsync(
        CancellationToken cancellationToken = default)
    {
        var estadoActivoId =
            await ObtenerEstadoActivoServicioAsync(
                cancellationToken);

        if (!estadoActivoId.HasValue)
        {
            return [];
        }

        return await dbContext.Servicios
            .AsNoTracking()
            .Where(
                s => s.EstadoID ==
                     estadoActivoId.Value)
            .OrderBy(s => s.Nombre)
            .ToListAsync(cancellationToken);
    }

    public async Task<List<ServicioListado>> ObtenerServiciosAsync(
        CancellationToken cancellationToken = default)
    {
        return await (
            from servicio in dbContext.Servicios.AsNoTracking()
            join categoria in dbContext.CategoriasServicio.AsNoTracking()
                on servicio.CategoriaServicioID equals categoria.CategoriaServicioID into categorias
            from categoria in categorias.DefaultIfEmpty()
            join estado in dbContext.Estados.AsNoTracking()
                on servicio.EstadoID equals estado.EstadoID into estados
            from estado in estados.DefaultIfEmpty()
            orderby servicio.Nombre
            select new ServicioListado(
                servicio.ServicioID,
                servicio.Codigo,
                servicio.Nombre,
                servicio.CategoriaServicioID,
                categoria == null ? string.Empty : categoria.DescripcionCategoriaServicio,
                servicio.UnidadCobro,
                servicio.PrecioBase,
                servicio.Impuesto,
                servicio.TiempoEstimado,
                estado == null ? string.Empty : estado.NombreEstado))
            .ToListAsync(cancellationToken);
    }
}
