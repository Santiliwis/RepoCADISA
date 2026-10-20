using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ExportarOrdenServicioAD(CadisaDbContext dbContext)
    : IExportarOrdenServicioAD
{
    public async Task<OrdenExportacionDto?> ObtenerOrdenParaExportarAsync(
        int ordenId, CancellationToken cancellationToken = default)
    {
        // 1. Cabecera
        var orden = await dbContext.OrdenesCompletas
            .AsNoTracking()
            .FirstOrDefaultAsync(o => o.OrdenCompletaID == ordenId, cancellationToken);

        if (orden is null) return null;

        // 2. Estado
        var estado = await dbContext.Estados
            .AsNoTracking()
            .Where(e => e.EstadoID == orden.EstadoID)
            .Select(e => e.NombreEstado)
            .FirstOrDefaultAsync(cancellationToken) ?? "";

        // 3. Cliente + Persona (join por Cedula)
        var cliente = await dbContext.Clientes
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.ClienteID == orden.ClienteID, cancellationToken);

        var persona = cliente?.Cedula is null
            ? null
            : await dbContext.Personas
                .AsNoTracking()
                .FirstOrDefaultAsync(p => p.Cedula == cliente.Cedula, cancellationToken);

        var clienteNombre = persona is null
            ? "(sin cliente)"
            : $"{persona.Nombre} {persona.Apellido1} {persona.Apellido2}".Trim();
        var clienteIdentificacion = persona?.Cedula ?? cliente?.Cedula ?? "";

        // 4. Dirección
        var direccion = await dbContext.Direcciones
            .AsNoTracking()
            .Where(d => d.DireccionID == orden.DireccionID)
            .Select(d => d.DireccionExacta)
            .FirstOrDefaultAsync(cancellationToken) ?? "";

        // 5. Servicios
        var servicios = await (
            from media in dbContext.OrdenesMedias.AsNoTracking()
            join unit in dbContext.OrdenesUnitarias.AsNoTracking()
                on media.OrdenUnitariaID equals unit.OrdenUnitariaID
            join srv in dbContext.Servicios.AsNoTracking()
                on unit.ServicioID equals srv.ServicioID
            where media.OrdenCompletaID == ordenId
            select new ServicioOrdenDto(
                srv.Codigo,
                srv.Nombre,
                unit.Cantidad ?? 0m,
                unit.PrecioUnitarioAplicado ?? 0m,
                unit.ImpuestoAplicado ?? 0m,
                (unit.Cantidad ?? 0m)
                    * (unit.PrecioUnitarioAplicado ?? 0m)
                    * (1 + (unit.ImpuestoAplicado ?? 0m) / 100m)
            )
        ).ToListAsync(cancellationToken);

        // 6. Fecha
        var fecha = orden.Fecha.HasValue
            ? new DateTimeOffset(orden.Fecha.Value, TimeSpan.Zero)
            : DateTimeOffset.UtcNow;

        return new OrdenExportacionDto(
            orden.OrdenCompletaID,
            orden.NumeroOrden ?? $"ORD-{orden.OrdenCompletaID:000000}",
            fecha,
            clienteNombre,
            clienteIdentificacion,
            direccion,
            estado,
            "Sin asignar",
            orden.Descripcion,
            servicios);
    }
}
