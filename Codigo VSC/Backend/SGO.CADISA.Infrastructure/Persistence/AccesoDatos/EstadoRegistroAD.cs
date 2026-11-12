using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

// RM-10-02: cambia el estado (Activo / Inactivo) sin borrar nada; las órdenes, facturas,
// pagos y la bitácora del registro se conservan. Cada cambio queda en BitacoraSeguridad.
public sealed class EstadoRegistroAD(CadisaDbContext db) : IEstadoRegistroAD
{
    private const string Activo = "Activo";
    private const string Inactivo = "Inactivo";

    public async Task<CambioEstadoRegistroResponse> CambiarAsync(
        TipoRegistro tipo,
        int id,
        CambiarEstadoRegistroRequest request,
        int actorUsuarioId,
        CancellationToken cancellationToken)
    {
        var categoria = ReglasEstadoRegistro.Categoria(tipo);
        var estados = await (
            from estado in db.Estados.AsNoTracking()
            join cat in db.StateCategories.AsNoTracking() on estado.CategoriaEstadoID equals cat.Id
            where cat.Name == categoria
            select new { estado.EstadoID, estado.NombreEstado }
        ).ToListAsync(cancellationToken);

        var activoId = estados.FirstOrDefault(e => e.NombreEstado == Activo)?.EstadoID;
        var inactivoId = estados.FirstOrDefault(e => e.NombreEstado == Inactivo)?.EstadoID;
        if (activoId is null || inactivoId is null)
            return CambioEstadoRegistroResponse.Conflicto($"Faltan los estados Activo e Inactivo de «{categoria}».");

        var destino = request.Activo ? activoId.Value : inactivoId.Value;
        var nombre = ReglasEstadoRegistro.Nombre(tipo);
        string? aviso = null;

        switch (tipo)
        {
            case TipoRegistro.Usuario:
            {
                var usuario = await db.Users.FirstOrDefaultAsync(u => u.Id == id, cancellationToken);
                if (usuario is null)
                    return CambioEstadoRegistroResponse.NoExiste("El usuario no existe.");

                if (usuario.StateId != activoId && usuario.StateId != inactivoId)
                    return CambioEstadoRegistroResponse.Conflicto(
                        "La cuenta todavía no se ha activado. Use «Nuevo código» para que la persona la active.");

                // Restricción vigente: la cuenta de un técnico inactivo no se reactiva sola.
                if (request.Activo && usuario.EmployeeId is { } empleadoId)
                {
                    var empleadoActivo = await (
                        from empleado in db.Empleados.AsNoTracking()
                        join estado in db.Estados.AsNoTracking() on empleado.EstadoId equals estado.EstadoID
                        where empleado.EmpleadoId == empleadoId && estado.NombreEstado == Activo
                        select empleado.EmpleadoId
                    ).AnyAsync(cancellationToken);
                    if (!empleadoActivo)
                        return CambioEstadoRegistroResponse.Conflicto(
                            "El técnico asociado a esta cuenta está inactivo. Reactive primero al técnico en Empleados.");
                }

                if (usuario.StateId == destino)
                    return YaEstaba(nombre, request.Activo);

                usuario.StateId = destino;
                break;
            }
            case TipoRegistro.Cliente:
            {
                var cliente = await db.Clientes.FirstOrDefaultAsync(c => c.ClienteID == id, cancellationToken);
                if (cliente is null)
                    return CambioEstadoRegistroResponse.NoExiste("El cliente no existe.");
                if (cliente.EstadoID == destino)
                    return YaEstaba(nombre, request.Activo);

                cliente.EstadoID = destino;
                break;
            }
            default:
            {
                var empleado = await db.Empleados.FirstOrDefaultAsync(e => e.EmpleadoId == id, cancellationToken);
                if (empleado is null)
                    return CambioEstadoRegistroResponse.NoExiste("El técnico no existe.");
                if (empleado.EstadoId == destino)
                    return YaEstaba(nombre, request.Activo);

                if (!request.Activo)
                {
                    var ordenesActivas = await (
                        from asignacion in db.TechnicianOrders.AsNoTracking()
                        join orden in db.OrdenesCompletas.AsNoTracking() on asignacion.OrderId equals orden.OrdenCompletaID
                        join estado in db.Estados.AsNoTracking() on orden.EstadoID equals (int?)estado.EstadoID
                        where asignacion.EmployeeId == id && !EstadosOrden.Finales.Contains(estado.NombreEstado)
                        select orden.OrdenCompletaID
                    ).CountAsync(cancellationToken);

                    if (ordenesActivas > 0)
                        aviso = $" Tiene {ordenesActivas} orden(es) sin terminar: reasígnelas desde Órdenes.";
                }

                empleado.EstadoId = destino;
                break;
            }
        }

        db.SecurityAudits.Add(new SecurityAudit
        {
            UserId = tipo == TipoRegistro.Usuario ? id : null,
            ActorUserId = actorUsuarioId,
            Event = request.Activo ? "RegistroReactivado" : "RegistroDesactivado",
            Detail = ReglasEstadoRegistro.Detalle(tipo, id, request.Motivo),
        });

        await db.SaveChangesAsync(cancellationToken);

        var accion = request.Activo ? "reactivado" : "desactivado";
        var efecto = request.Activo
            ? " Ya puede usarse en operaciones nuevas."
            : " No se podrá usar en operaciones nuevas; su historial se conserva.";
        return CambioEstadoRegistroResponse.Correcto($"El {nombre} quedó {accion}.{efecto}{aviso}");
    }

    private static CambioEstadoRegistroResponse YaEstaba(string nombre, bool activo) =>
        CambioEstadoRegistroResponse.Conflicto($"El {nombre} ya está {(activo ? "activo" : "inactivo")}.");
}
