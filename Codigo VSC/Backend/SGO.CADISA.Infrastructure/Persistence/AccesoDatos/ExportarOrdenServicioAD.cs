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

        // 3. Cliente: persona física (por cédula) o persona jurídica (por empresa)
        var cliente = await dbContext.Clientes
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.ClienteID == orden.ClienteID, cancellationToken);

        var persona = cliente?.Cedula is null
            ? null
            : await dbContext.Personas
                .AsNoTracking()
                .FirstOrDefaultAsync(p => p.Cedula == cliente.Cedula, cancellationToken);

        var empresa = persona is null && cliente?.EmpresaID is not null
            ? await dbContext.Empresas
                .AsNoTracking()
                .FirstOrDefaultAsync(e => e.EmpresaID == cliente.EmpresaID, cancellationToken)
            : null;

        var clienteNombre = persona is not null
            ? $"{persona.Nombre} {persona.Apellido1} {persona.Apellido2}".Trim()
            : empresa?.RazonSocial ?? "(sin cliente)";
        var clienteIdentificacion = persona?.Cedula ?? empresa?.Cedula ?? cliente?.Cedula ?? "";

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

        // 6. Técnico asignado: el mismo criterio que el listado de órdenes
        var tecnico = await (
            from asignacion in dbContext.TechnicianOrders.AsNoTracking()
            join empleado in dbContext.Empleados.AsNoTracking()
                on asignacion.EmployeeId equals empleado.EmpleadoId
            join personaTecnico in dbContext.Personas.AsNoTracking()
                on empleado.Cedula equals personaTecnico.Cedula
            where asignacion.OrderId == ordenId
            orderby asignacion.Id
            select personaTecnico.Nombre + " "
                + personaTecnico.Apellido1 + " " + personaTecnico.Apellido2
        ).FirstOrDefaultAsync(cancellationToken);

        // 7. Fecha y hora del servicio en hora local de Costa Rica, sin conversión
        // (offset cero, igual que el listado; el cliente la formatea en UTC).
        var fecha = orden.Fecha.HasValue
            ? new DateTimeOffset(
                orden.Fecha.Value.Date + (orden.HoraInicio ?? TimeSpan.Zero),
                TimeSpan.Zero)
            : DateTimeOffset.UtcNow;

        return new OrdenExportacionDto(
            orden.OrdenCompletaID,
            orden.NumeroOrden ?? $"ORD-{orden.OrdenCompletaID:000000}",
            fecha,
            clienteNombre,
            clienteIdentificacion,
            direccion,
            estado,
            tecnico?.Trim() ?? "Sin asignar",
            orden.Descripcion,
            servicios);
    }
}
