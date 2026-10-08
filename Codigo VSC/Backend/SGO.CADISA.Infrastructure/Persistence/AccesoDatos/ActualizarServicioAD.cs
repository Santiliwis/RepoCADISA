using System.Globalization;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ActualizarServicioAD(CadisaDbContext dbContext)
    : IActualizarServicioAD
{
    public async Task<Servicio?> ObtenerPorIdAsync(
        int servicioId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.Servicios
            .AsNoTracking()
            .SingleOrDefaultAsync(
                s => s.ServicioID == servicioId,
                cancellationToken);
    }
    public async Task<Servicio?> ObtenerPorCodigoAsync(
    string codigo,
    CancellationToken cancellationToken = default)
    {
        return await dbContext.Servicios
            .AsNoTracking()
            .SingleOrDefaultAsync(
                s => s.Codigo == codigo,
                cancellationToken);
    }

    public async Task<bool> ExisteCategoriaAsync(
        int categoriaServicioId,
        CancellationToken cancellationToken = default)
    {
        return await dbContext.CategoriasServicio
            .AsNoTracking()
            .AnyAsync(
                c =>
                    c.CategoriaServicioID
                    == categoriaServicioId,
                cancellationToken);
    }

    public async Task<int?> ObtenerEstadoServicioAsync(
        string nombreEstado,
        CancellationToken cancellationToken = default)
    {
        return await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Servicios"
                && estado.NombreEstado == nombreEstado
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<List<CambioServicio>?> ActualizarAsync(
        int servicioId,
        ActualizarServicioRequest request,
        int estadoId,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        await using var transaccion =
            await dbContext.Database.BeginTransactionAsync(
                cancellationToken);

        try
        {
            var servicio =
                await dbContext.Servicios
                    .SingleOrDefaultAsync(
                        s => s.ServicioID == servicioId,
                        cancellationToken);

            if (servicio is null)
            {
                return null;
            }

            var cambios =
                new List<CambioServicio>();


            // Descripción

            if (!string.Equals(servicio.Descripcion, request.Descripcion, StringComparison.Ordinal))
            {
                cambios.Add(
                    new CambioServicio
                    {
                        Campo = "Descripción",
                        ValorAnterior =
                            servicio.Descripcion,
                        ValorNuevo =
                            request.Descripcion
                    });

                servicio.Descripcion =
                    request.Descripcion;
            }


            // Categoría

            if (servicio.CategoriaServicioID
                != request.CategoriaServicioID)
            {
                cambios.Add(
                    new CambioServicio
                    {
                        Campo = "Categoría",
                        ValorAnterior =
                            servicio.CategoriaServicioID
                                .ToString(
                                    CultureInfo.InvariantCulture),

                        ValorNuevo =
                            request.CategoriaServicioID
                                .ToString(
                                    CultureInfo.InvariantCulture)
                    });

                servicio.CategoriaServicioID =
                    request.CategoriaServicioID;
            }


            // Unidad de cobro

            if (!string.Equals(
                servicio.UnidadCobro,
                request.UnidadCobro,
                StringComparison.Ordinal))
            {
                cambios.Add(
                    new CambioServicio
                    {
                        Campo = "Unidad de cobro",
                        ValorAnterior =
                            servicio.UnidadCobro,
                        ValorNuevo =
                            request.UnidadCobro
                    });

                servicio.UnidadCobro =
                    request.UnidadCobro;
            }


            // Precio base

            if (servicio.PrecioBase
                != request.PrecioBase)
            {
                cambios.Add(
                    new CambioServicio
                    {
                        Campo = "Precio base",

                        ValorAnterior =
                            servicio.PrecioBase
                                .ToString(
                                    "0.00",
                                    CultureInfo.InvariantCulture),

                        ValorNuevo =
                            request.PrecioBase
                                .ToString(
                                    "0.00",
                                    CultureInfo.InvariantCulture)
                    });

                servicio.PrecioBase =
                    request.PrecioBase;
            }


            // Impuesto

            if (servicio.Impuesto
                != request.Impuesto)
            {
                cambios.Add(
                    new CambioServicio
                    {
                        Campo = "Impuesto",

                        ValorAnterior =
                            servicio.Impuesto
                                .ToString(
                                    "0.00",
                                    CultureInfo.InvariantCulture),

                        ValorNuevo =
                            request.Impuesto
                                .ToString(
                                    "0.00",
                                    CultureInfo.InvariantCulture)
                    });

                servicio.Impuesto =
                    request.Impuesto;
            }


            // Estado

            if (servicio.EstadoID != estadoId)
            {
                var estadoAnterior =
                    await dbContext.Estados
                        .AsNoTracking()
                        .Where(
                            e =>
                                e.EstadoID
                                == servicio.EstadoID)
                        .Select(
                            e => e.NombreEstado)
                        .FirstOrDefaultAsync(
                            cancellationToken);

                cambios.Add(
                    new CambioServicio
                    {
                        Campo = "Estado",

                        ValorAnterior =
                            estadoAnterior
                            ?? servicio.EstadoID
                                .ToString(
                                    CultureInfo.InvariantCulture),

                        ValorNuevo =
                            request.Estado
                    });

                servicio.EstadoID =
                    estadoId;
            }


            // Registrar modificaciones en BitacoraSeguridad

            foreach (var cambio in cambios)
            {
                dbContext.SecurityAudits.Add(
                    new SecurityAudit
                    {
                        ActorUserId = usuarioId,

                        Event =
                            "ServicioActualizado",

                        Detail =
                            CrearDetalleAuditoria(
                                servicioId,
                                cambio),

                        AtUtc =
                            DateTime.UtcNow
                    });
            }


            await dbContext.SaveChangesAsync(
                cancellationToken);

            await transaccion.CommitAsync(
                cancellationToken);

            return cambios;
        }
        catch
        {
            await transaccion.RollbackAsync(
                cancellationToken);

            throw;
        }
    }

    private static string CrearDetalleAuditoria(
        int servicioId,
        CambioServicio cambio)
    {
        return
            $"ServicioID={servicioId}; "
            + $"Campo={cambio.Campo}; "
            + $"Anterior={cambio.ValorAnterior}; "
            + $"Nuevo={cambio.ValorNuevo}";
    }
}