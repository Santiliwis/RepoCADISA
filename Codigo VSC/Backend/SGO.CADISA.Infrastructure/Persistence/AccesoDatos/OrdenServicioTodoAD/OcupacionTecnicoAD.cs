using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Agenda;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

// Lee de la base lo que ocupa a un técnico. Lo usan la asignación (RM-05-01) y la
// reprogramación (RM-04-02) para no aceptar órdenes que se superponen; la regla del
// choque está en DisponibilidadTecnicosCalculator.BuscarChoque.
internal static class OcupacionTecnicoAD
{
    // Órdenes activas del técnico desde el día anterior (una orden larga puede pasar
    // la medianoche) hasta el día de la nueva orden, sin contar la orden que se edita.
    public static async Task<List<DisponibilidadTecnicosCalculator.Ocupacion>> CargarAsync(
        CadisaDbContext dbContext,
        int empleadoId,
        DateTime fecha,
        int ordenExcluida,
        CancellationToken cancellationToken)
    {
        var desde = fecha.Date.AddDays(-1);
        var hasta = fecha.Date.AddDays(1);

        var ordenes = await (
            from asignacion in dbContext.TechnicianOrders.AsNoTracking()
            join orden in dbContext.OrdenesCompletas.AsNoTracking()
                on asignacion.OrderId equals orden.OrdenCompletaID
            join estado in dbContext.Estados.AsNoTracking()
                on orden.EstadoID equals estado.EstadoID into estados
            from estado in estados.DefaultIfEmpty()
            where asignacion.EmployeeId == empleadoId
                && orden.OrdenCompletaID != ordenExcluida
                && orden.Fecha.HasValue
                && orden.Fecha.Value >= desde
                && orden.Fecha.Value < hasta
            select new
            {
                orden.OrdenCompletaID,
                orden.NumeroOrden,
                Fecha = orden.Fecha!.Value,
                orden.HoraInicio,
                Estado = estado == null ? null : estado.NombreEstado
            })
            .ToListAsync(cancellationToken);

        var activas = ordenes.Where(orden => !EstadosOrden.EsFinal(orden.Estado)).ToList();
        var duraciones = await DuracionesAsync(
            dbContext, activas.Select(orden => orden.OrdenCompletaID).ToArray(), cancellationToken);

        return activas
            .Select(orden => new DisponibilidadTecnicosCalculator.Ocupacion(
                orden.NumeroOrden ?? $"Orden #{orden.OrdenCompletaID}",
                orden.Fecha.Date + (orden.HoraInicio ?? TimeSpan.Zero),
                duraciones.GetValueOrDefault(orden.OrdenCompletaID)))
            .ToList();
    }

    // Duración estimada de cada orden según sus servicios (tiempo × cantidad + 15 min entre servicios).
    public static async Task<Dictionary<int, TimeSpan?>> DuracionesAsync(
        CadisaDbContext dbContext,
        int[] ordenIds,
        CancellationToken cancellationToken)
    {
        if (ordenIds.Length == 0)
        {
            return [];
        }

        var detalles = await (
            from enlace in dbContext.OrdenesMedias.AsNoTracking()
            join detalle in dbContext.OrdenesUnitarias.AsNoTracking()
                on enlace.OrdenUnitariaID equals detalle.OrdenUnitariaID
            join servicio in dbContext.Servicios.AsNoTracking()
                on detalle.ServicioID equals (int?)servicio.ServicioID into servicios
            from servicio in servicios.DefaultIfEmpty()
            where ordenIds.Contains(enlace.OrdenCompletaID)
            select new
            {
                enlace.OrdenCompletaID,
                TiempoEstimado = servicio == null ? null : servicio.TiempoEstimado,
                Cantidad = detalle.Cantidad ?? 0
            })
            .ToListAsync(cancellationToken);

        return detalles
            .GroupBy(detalle => detalle.OrdenCompletaID)
            .ToDictionary(
                grupo => grupo.Key,
                grupo => DisponibilidadTecnicosCalculator.CalcularDuracionOrden(
                    grupo.Select(detalle => ((string?)detalle.TiempoEstimado, detalle.Cantidad)).ToList()));
    }

    public static string MensajeChoque(DisponibilidadTecnicosCalculator.Ocupacion choque) =>
        $"El técnico ya tiene la orden {choque.NumeroOrden} el {choque.Inicio:dd/MM/yyyy} a las {choque.Inicio:HH:mm}, "
        + "que se cruza con este horario. Elija otra fecha u hora, u otro técnico.";
}
