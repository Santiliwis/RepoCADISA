using System.Data;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.Ordenes;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class CambiarEstadoOrdenTecnicoAD(
    CadisaDbContext dbContext
) : ICambiarEstadoOrdenTecnicoAD
{
    public async Task<CambiarEstadoOrdenTecnicoResponse> CambiarAsync(
        int ordenCompletaId,
        int usuarioId,
        CambiarEstadoOrdenTecnicoRequest request,
        CancellationToken cancellationToken = default)
    {
        var respuesta = new CambiarEstadoOrdenTecnicoResponse
        {
            OrdenCompletaID = ordenCompletaId,
            UsuarioID = usuarioId
        };

        // 1. Identificar al empleado desde la sesión.
        var empleadoId = await dbContext.Users
            .AsNoTracking()
            .Where(usuario => usuario.Id == usuarioId)
            .Select(usuario => usuario.EmployeeId)
            .FirstOrDefaultAsync(cancellationToken);

        if (!empleadoId.HasValue)
        {
            return NoEncontrada(respuesta);
        }

        // La transacción protege el estado y su historial.
        await using var transaccion =
            await dbContext.Database.BeginTransactionAsync(
                IsolationLevel.Serializable,
                cancellationToken);

        // 2. Consultar exclusivamente órdenes propias.
        var orden = await dbContext.OrdenesCompletas
            .FirstOrDefaultAsync(
                item =>
                    item.OrdenCompletaID == ordenCompletaId
                    && dbContext.TechnicianOrders.Any(
                        asignacion =>
                            asignacion.OrderId == item.OrdenCompletaID
                            && asignacion.EmployeeId == empleadoId.Value),
                cancellationToken);

        if (orden is null)
        {
            return NoEncontrada(respuesta);
        }

        respuesta.NumeroOrden = orden.NumeroOrden ?? string.Empty;

        // 3. Obtener el estado actual.
        if (!orden.EstadoID.HasValue)
        {
            respuesta.Resultado =
                ResultadoCambioEstadoOrdenTecnico.EstadoNoConfigurado;
            respuesta.Mensaje =
                "La orden no tiene un estado configurado.";
            return respuesta;
        }

        var estadoActualId = orden.EstadoID.Value;

        var estadoActual = await dbContext.Estados
            .AsNoTracking()
            .Where(e => e.EstadoID == estadoActualId)
            .Select(e => e.NombreEstado)
            .FirstOrDefaultAsync(cancellationToken);

        if (string.IsNullOrWhiteSpace(estadoActual))
        {
            respuesta.Resultado =
                ResultadoCambioEstadoOrdenTecnico.EstadoNoConfigurado;
            respuesta.Mensaje =
                "No se encontró el estado actual.";
            return respuesta;
        }

        respuesta.EstadoAnterior = estadoActual;

        // 4. Determinar las transiciones autorizadas.
        var permitidos =
            TransicionesEstadoTecnico
                .ObtenerSiguientesEstadosPermitidos(estadoActual);

        respuesta.SiguientesEstadosPermitidos = permitidos;

        var estadoSolicitado = request.Estado?.Trim();

        if (!TransicionesEstadoTecnico.EsTransicionPermitida(
                estadoActual,
                estadoSolicitado))
        {
            respuesta.Resultado =
                ResultadoCambioEstadoOrdenTecnico.TransicionInvalida;

            respuesta.Mensaje =
                TransicionesEstadoTecnico
                    .ObtenerMensajeTransicionInvalida(
                        estadoActual,
                        estadoSolicitado);

            return respuesta;
        }

        // 5. Reprogramada requiere justificación.
        var requiereMotivo =
            TransicionesEstadoTecnico.RequiereMotivo(
                estadoSolicitado);

        var motivo = requiereMotivo
            ? request.Motivo?.Trim()
            : null;

        if (requiereMotivo &&
            string.IsNullOrWhiteSpace(motivo))
        {
            respuesta.Resultado =
                ResultadoCambioEstadoOrdenTecnico.MotivoRequerido;

            respuesta.Mensaje =
                "Debe indicar el motivo de la reprogramación.";

            return respuesta;
        }

        // 6. Buscar el nuevo estado en el catálogo.
        var estados = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Ordenes"
            select estado
        ).ToListAsync(cancellationToken);

        var nuevoEstado = estados.FirstOrDefault(
            e => string.Equals(
                e.NombreEstado,
                estadoSolicitado,
                StringComparison.OrdinalIgnoreCase));

        if (nuevoEstado is null)
        {
            respuesta.Resultado =
                ResultadoCambioEstadoOrdenTecnico.EstadoNoConfigurado;

            respuesta.Mensaje =
                $"El estado '{estadoSolicitado}' no existe en el catálogo.";

            return respuesta;
        }


        // RM-03-03: para finalizar, el técnico debe haber registrado
        // al menos una observación con una fotografía en esta orden.
        // Se valida en el servidor, dentro de la transacción de cambio
        // de estado, para que no pueda omitirse desde otra interfaz.
        if (string.Equals(
            estadoSolicitado,
            "Finalizada",
            StringComparison.OrdinalIgnoreCase))
        {
            bool tieneEvidencia = await dbContext.OrderObservations
                .AsNoTracking()
                .AnyAsync(observacion =>
                    observacion.OrdenCompletaId == ordenCompletaId &&
                    observacion.EmpleadoId == empleadoId.Value &&
                    observacion.Fotos.Any(),
                    cancellationToken);

            if (!tieneEvidencia)
            {
                respuesta.Exitoso = false;
                respuesta.Resultado =
                    ResultadoCambioEstadoOrdenTecnico.Conflicto;
                respuesta.Mensaje =
                    "Para finalizar la orden, registre al menos una " +
                    "observación con una fotografía.";
                return respuesta;
            }
        }

        // Un técnico no puede tener dos órdenes En Proceso.

        if (string.Equals(
            estadoSolicitado,
            TransicionesEstadoTecnico.EnProceso,
            StringComparison.OrdinalIgnoreCase))
        {
            var otraOrdenEnProceso = await dbContext
                .OrdenesCompletas
                .AsNoTracking()
                .Where(o =>
                    o.OrdenCompletaID != ordenCompletaId
                    && o.EstadoID == nuevoEstado.EstadoID
                    && dbContext.TechnicianOrders.Any(a =>
                        a.OrderId == o.OrdenCompletaID
                        && a.EmployeeId == empleadoId.Value))
                .Select(o => new
                {
                    o.NumeroOrden
                })
                .FirstOrDefaultAsync(cancellationToken);

            if (otraOrdenEnProceso is not null)
            {
                respuesta.Exitoso = false;

                respuesta.Resultado =
                    ResultadoCambioEstadoOrdenTecnico.Conflicto;

                respuesta.Mensaje =
                    $"Ya tiene la orden " +
                    $"{otraOrdenEnProceso.NumeroOrden} " +
                    $"en proceso. Debe finalizarla " +
                    $"antes de iniciar otra.";

                return respuesta;
            }
        }


        // 7. Registrar fecha y usuario del cambio.
        var fechaCambio = DateTime.UtcNow;

        orden.EstadoID = nuevoEstado.EstadoID;

        dbContext.OrderStatusHistory.Add(
            new OrderStatusHistory
            {
                OrderId = ordenCompletaId,
                PreviousStatusId = estadoActualId,
                NewStatusId = nuevoEstado.EstadoID,
                Reason = motivo,
                UserId = usuarioId,
                ChangedAtUtc = fechaCambio
            });

        dbContext.SecurityAudits.Add(
            new SecurityAudit
            {
                ActorUserId = usuarioId,
                Event = "EstadoOrdenCambiado",
                Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                    $"Entidad=Orden;OrdenID={ordenCompletaId};Numero={orden.NumeroOrden};Anterior={estadoActual};Nuevo={nuevoEstado.NombreEstado}"),
                AtUtc = fechaCambio
            });

        // 8. Guardar estado e historial juntos.
        await dbContext.SaveChangesAsync(cancellationToken);
        await transaccion.CommitAsync(cancellationToken);

        respuesta.Exitoso = true;
        respuesta.Resultado =
            ResultadoCambioEstadoOrdenTecnico.Actualizada;

        respuesta.EstadoNuevo = nuevoEstado.NombreEstado;
        respuesta.FechaCambioUtc = fechaCambio;
        respuesta.Motivo = motivo;

        respuesta.PendienteDeOperaciones =
            requiereMotivo;

        respuesta.SiguientesEstadosPermitidos =
            TransicionesEstadoTecnico
                .ObtenerSiguientesEstadosPermitidos(
                    nuevoEstado.NombreEstado);

        respuesta.Mensaje = requiereMotivo
            ? "Reprogramación registrada. Pendiente de gestión por Operaciones."
            : "Estado de la orden actualizado correctamente.";

        return respuesta;
    }

    private static CambiarEstadoOrdenTecnicoResponse NoEncontrada(
        CambiarEstadoOrdenTecnicoResponse respuesta)
    {
        respuesta.Exitoso = false;

        respuesta.Resultado =
            ResultadoCambioEstadoOrdenTecnico.OrdenNoEncontrada;

        respuesta.Mensaje =
            "No se encontró una orden asignada al técnico.";

        return respuesta;
    }
}
