using System.Globalization;
using System.Data;
using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ActualizarOrdenServicioAD(
    CadisaDbContext dbContext) : IActualizarOrdenServicioAD
{
    private sealed record DetalleAnterior(int? ServicioID, decimal? Cantidad);

    public async Task<ResultadoActualizarOrdenServicio> ActualizarAsync(
        int ordenCompletaId,
        ActualizarOrdenServicioRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        await using var transaction = await dbContext.Database.BeginTransactionAsync(
            IsolationLevel.Serializable,
            cancellationToken);

        var orden = await dbContext.OrdenesCompletas
            .FirstOrDefaultAsync(
                item => item.OrdenCompletaID == ordenCompletaId,
                cancellationToken);

        if (orden is null)
        {
            return new ResultadoActualizarOrdenServicio
            {
                EstadoResultado = EstadoResultadoActualizarOrden.NoEncontrada,
                Mensaje = "No se encontró la orden de servicio."
            };
        }

        var estadoActual = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where estado.EstadoID == orden.EstadoID
                  && categoria.Name == "Ordenes"
            select estado
        ).FirstOrDefaultAsync(cancellationToken);

        var estadosEditables = new[] { "Pendiente", "Asignada", "Reprogramada" };
        if (estadoActual is null
            || !estadosEditables.Contains(
                estadoActual.NombreEstado,
                StringComparer.OrdinalIgnoreCase))
        {
            return new ResultadoActualizarOrdenServicio
            {
                EstadoResultado = EstadoResultadoActualizarOrden.NoEditable,
                Mensaje = "La orden no admite cambios operativos en su estado actual. "
                    + "Para órdenes finalizadas o facturadas, siga el procedimiento autorizado."
            };
        }

        var cambioFecha = orden.Fecha?.Date != request.FechaServicio.Date;
        if (cambioFecha && string.IsNullOrWhiteSpace(request.MotivoReprogramacion))
        {
            return Invalida("motivoReprogramacion",
                "Indique el motivo de la reprogramación.");
        }

        if (request.HoraInicio < TimeSpan.Zero
            || request.HoraInicio >= TimeSpan.FromDays(1))
        {
            return Invalida("horaInicio", "La hora debe estar dentro del día.");
        }

        var errores = new Dictionary<string, string[]>();
        var clienteId = orden.ClienteID;
        var direccionPertenece = clienteId.HasValue
            && await dbContext.Clientes.AsNoTracking().AnyAsync(
                cliente => cliente.ClienteID == clienteId.Value
                    && cliente.DireccionID == request.DireccionID,
                cancellationToken);

        if (!direccionPertenece && clienteId.HasValue)
        {
            direccionPertenece = await dbContext.CustomerAddressLinks
                .AsNoTracking()
                .AnyAsync(link => link.CustomerId == clienteId.Value
                    && link.AddressId == request.DireccionID,
                    cancellationToken);
        }

        if (!direccionPertenece && orden.EmpresaID.HasValue)
        {
            direccionPertenece = await dbContext.Empresas.AsNoTracking()
                .AnyAsync(empresa => empresa.EmpresaID == orden.EmpresaID.Value
                    && empresa.DireccionID == request.DireccionID,
                    cancellationToken);
        }

        if (!direccionPertenece)
        {
            errores["direccionID"] =
                ["La dirección no pertenece al cliente de la orden."];
        }

        var estadoActivoServicioId = await (
            from estado in dbContext.Estados.AsNoTracking()
            join categoria in dbContext.StateCategories.AsNoTracking()
                on estado.CategoriaEstadoID equals categoria.Id
            where categoria.Name == "Servicios"
                  && estado.NombreEstado == "Activo"
            select (int?)estado.EstadoID
        ).FirstOrDefaultAsync(cancellationToken);

        if (!estadoActivoServicioId.HasValue)
        {
            return Invalida("servicios",
                "No se encontró el estado Activo para los servicios.");
        }

        var servicioIds = request.Servicios
            .Select(detalle => detalle.ServicioID)
            .Distinct()
            .ToArray();
        var servicios = await dbContext.Servicios
            .AsNoTracking()
            .Where(servicio => servicioIds.Contains(servicio.ServicioID)
                && servicio.EstadoID == estadoActivoServicioId.Value)
            .ToDictionaryAsync(servicio => servicio.ServicioID, cancellationToken);

        for (var index = 0; index < request.Servicios.Count; index++)
        {
            var detalle = request.Servicios[index];
            if (!servicios.ContainsKey(detalle.ServicioID))
            {
                errores[$"servicios[{index}].servicioID"] =
                    ["El servicio no existe o no está activo."];
            }
        }

        if (errores.Count > 0)
        {
            return new ResultadoActualizarOrdenServicio
            {
                EstadoResultado = EstadoResultadoActualizarOrden.Invalida,
                Mensaje = "No se pudo actualizar la orden. Revise los campos indicados.",
                Errores = errores
            };
        }

        var detallesAnteriores =
            await (from relacion in dbContext.OrdenesMedias.AsNoTracking()
                   join detalle in dbContext.OrdenesUnitarias.AsNoTracking()
                       on relacion.OrdenUnitariaID equals detalle.OrdenUnitariaID
                   where relacion.OrdenCompletaID == ordenCompletaId
                   orderby detalle.OrdenUnitariaID
                   select new
                   DetalleAnterior(detalle.ServicioID, detalle.Cantidad))
                .ToListAsync(cancellationToken);

        var montoEstimado = request.Servicios.Sum(detalle =>
        {
            var servicio = servicios[detalle.ServicioID];
            var subtotal = detalle.Cantidad * servicio.PrecioBase;
            return subtotal + subtotal * (servicio.Impuesto / 100m);
        });

        var estadoReprogramadaId = estadoActual.EstadoID;
        var estadoNuevo = estadoActual.NombreEstado;
        if (cambioFecha)
        {
            var estadoReprogramado = await (
                from estado in dbContext.Estados.AsNoTracking()
                join categoria in dbContext.StateCategories.AsNoTracking()
                    on estado.CategoriaEstadoID equals categoria.Id
                where categoria.Name == "Ordenes"
                      && estado.NombreEstado == "Reprogramada"
                select estado
            ).FirstOrDefaultAsync(cancellationToken);

            if (estadoReprogramado is null)
            {
                return Invalida("fechaServicio",
                    "No se encontró el estado Reprogramada para órdenes.");
            }

            estadoReprogramadaId = estadoReprogramado.EstadoID;
            estadoNuevo = estadoReprogramado.NombreEstado;
        }

        var direccionAnterior = orden.DireccionID;
        var fechaAnterior = orden.Fecha;
        var horaAnterior = orden.HoraInicio;
        var observacionesAnteriores = orden.Descripcion ?? string.Empty;
        var montoAnterior = orden.MontoEstimado;

        orden.DireccionID = request.DireccionID;
        orden.Fecha = request.FechaServicio.Date;
        orden.HoraInicio = request.HoraInicio;
        orden.Descripcion = request.Observaciones.Trim();
        orden.MontoEstimado = montoEstimado;
        if (cambioFecha)
        {
            orden.EstadoID = estadoReprogramadaId;
        }

        var relacionesAnteriores = await dbContext.OrdenesMedias
            .Where(relacion => relacion.OrdenCompletaID == ordenCompletaId)
            .ToListAsync(cancellationToken);
        var idsDetalleAnterior = relacionesAnteriores
            .Select(relacion => relacion.OrdenUnitariaID)
            .ToArray();
        dbContext.OrdenesMedias.RemoveRange(relacionesAnteriores);
        // Sin navegaciones, EF no ordena los borrados: la relación debe salir antes que el detalle.
        await dbContext.SaveChangesAsync(cancellationToken);
        var lineasAnteriores = await dbContext.OrdenesUnitarias
            .Where(detalle => idsDetalleAnterior.Contains(detalle.OrdenUnitariaID))
            .ToListAsync(cancellationToken);
        dbContext.OrdenesUnitarias.RemoveRange(lineasAnteriores);

        if (cambioFecha)
        {
            var asignacionesIncompatibles = await dbContext.TechnicianOrders
                .Where(asignacion => asignacion.OrderId == ordenCompletaId)
                .ToListAsync(cancellationToken);
            dbContext.TechnicianOrders.RemoveRange(asignacionesIncompatibles);
        }

        await dbContext.SaveChangesAsync(cancellationToken);

        var nuevasLineas = request.Servicios.Select(detalle =>
        {
            var servicio = servicios[detalle.ServicioID];
            return new OrdenUnitaria
            {
                ServicioID = servicio.ServicioID,
                Fecha = request.FechaServicio.Date,
                Cantidad = detalle.Cantidad,
                PrecioUnitarioAplicado = servicio.PrecioBase,
                ImpuestoAplicado = servicio.Impuesto
            };
        }).ToList();

        dbContext.OrdenesUnitarias.AddRange(nuevasLineas);
        await dbContext.SaveChangesAsync(cancellationToken);
        dbContext.OrdenesMedias.AddRange(nuevasLineas.Select(detalle =>
            new OrdenMedia
            {
                OrdenCompletaID = ordenCompletaId,
                OrdenUnitariaID = detalle.OrdenUnitariaID
            }));

        if (cambioFecha)
        {
            dbContext.OrderStatusHistory.Add(new OrderStatusHistory
            {
                OrderId = ordenCompletaId,
                PreviousStatusId = estadoActual.EstadoID,
                NewStatusId = estadoReprogramadaId,
                Reason = request.MotivoReprogramacion!.Trim(),
                UserId = usuarioId,
                ChangedAtUtc = DateTime.UtcNow
            });
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        var cambios = new List<CambioOrdenServicioResponse>();
        AgregarCambio(cambios, "direccionID", direccionAnterior, request.DireccionID);
        AgregarCambio(
            cambios,
            "fechaServicio",
            fechaAnterior?.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture),
            request.FechaServicio.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture));
        AgregarCambio(
            cambios,
            "horaInicio",
            horaAnterior?.ToString(@"hh\:mm", CultureInfo.InvariantCulture),
            request.HoraInicio.ToString(@"hh\:mm", CultureInfo.InvariantCulture));
        AgregarCambio(cambios, "observaciones", observacionesAnteriores, request.Observaciones.Trim());
        AgregarCambio(
            cambios,
            "montoEstimado",
            montoAnterior?.ToString("0.00", CultureInfo.InvariantCulture),
            montoEstimado.ToString("0.00", CultureInfo.InvariantCulture));
        AgregarCambio(
            cambios,
            "servicios",
            FormatearServicios(detallesAnteriores),
            FormatearServicios(request.Servicios));

        return new ResultadoActualizarOrdenServicio
        {
            EstadoResultado = EstadoResultadoActualizarOrden.Actualizada,
            Mensaje = cambioFecha
                ? "La orden fue reprogramada."
                : "La orden fue actualizada.",
            Respuesta = new ActualizarOrdenServicioResponse
            {
                Mensaje = cambioFecha
                    ? "La orden fue reprogramada."
                    : "La orden fue actualizada.",
                Estado = estadoNuevo,
                Cambios = cambios
            }
        };
    }

    private static ResultadoActualizarOrdenServicio Invalida(
        string campo,
        string mensaje) =>
        new()
        {
            EstadoResultado = EstadoResultadoActualizarOrden.Invalida,
            Mensaje = "No se pudo actualizar la orden.",
            Errores = new Dictionary<string, string[]> { [campo] = [mensaje] }
        };

    private static void AgregarCambio<T>(
        List<CambioOrdenServicioResponse> cambios,
        string campo,
        T? anterior,
        T? nuevo)
    {
        var anteriorTexto = Convert.ToString(anterior, CultureInfo.InvariantCulture) ?? string.Empty;
        var nuevoTexto = Convert.ToString(nuevo, CultureInfo.InvariantCulture) ?? string.Empty;
        if (!string.Equals(anteriorTexto, nuevoTexto, StringComparison.Ordinal))
        {
            cambios.Add(new CambioOrdenServicioResponse
            {
                Campo = campo,
                ValorAnterior = anteriorTexto,
                ValorNuevo = nuevoTexto
            });
        }
    }

    private static string FormatearServicios(
        IEnumerable<CrearOrdenServicioDetalleRequest> servicios) =>
        string.Join(
            ", ",
            servicios.Select(servicio =>
                $"{servicio.ServicioID}:{servicio.Cantidad.ToString("0.##", CultureInfo.InvariantCulture)}"));

    private static string FormatearServicios(
        IEnumerable<DetalleAnterior> servicios) =>
        string.Join(
            ", ",
            servicios.Select(servicio =>
                $"{servicio.ServicioID}:{servicio.Cantidad?.ToString("0.##", CultureInfo.InvariantCulture)}"));
}
