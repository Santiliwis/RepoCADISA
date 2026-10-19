using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Agenda;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ObtenerOrdenesServicioAD(
    CadisaDbContext dbContext) : IObtenerOrdenServicioAD
{
    public async Task<ObtenerOrdenServicioResponse> ListAsync(
        ObtenerOrdenServicioRequest request,
        int? empleadoId,
        CancellationToken cancellationToken = default)
    {
        IQueryable<OrdenCompleta> query =
            dbContext.OrdenesCompletas.AsNoTracking();

        if (empleadoId.HasValue)
        {
            query = query.Where(orden => dbContext.TechnicianOrders.Any(
                asignacion => asignacion.OrderId == orden.OrdenCompletaID
                    && asignacion.EmployeeId == empleadoId.Value));
        }

        if (!string.IsNullOrWhiteSpace(request.Estado))
        {
            var estado = request.Estado.Trim();
            query = query.Where(orden => dbContext.Estados.Any(
                registroEstado => registroEstado.EstadoID == orden.EstadoID
                    && registroEstado.NombreEstado == estado));
        }

        if (request.OrdenCompletaID.HasValue)
        {
            query = query.Where(orden =>
                orden.OrdenCompletaID == request.OrdenCompletaID.Value);
        }

        if (!string.IsNullOrWhiteSpace(request.NumeroOrden))
        {
            var numeroOrden = request.NumeroOrden.Trim();
            query = query.Where(orden =>
                orden.NumeroOrden != null
                && orden.NumeroOrden.Contains(numeroOrden));
        }

        if (request.FechaOrden.HasValue)
        {
            var fecha = request.FechaOrden.Value.Date;
            query = query.Where(orden =>
                orden.Fecha.HasValue && orden.Fecha.Value == fecha);
        }

        if (!string.IsNullOrWhiteSpace(request.ClienteNombre))
        {
            var nombre = request.ClienteNombre.Trim();
            query = query.Where(orden => dbContext.Clientes.Any(cliente =>
                cliente.ClienteID == orden.ClienteID
                && (
                    (cliente.TipoClienteID == 1
                        && dbContext.Personas.Any(persona =>
                            persona.Cedula == cliente.Cedula
                            && (persona.Nombre + " " + persona.Apellido1 + " " + persona.Apellido2)
                                .Contains(nombre)))
                    || (cliente.TipoClienteID == 2
                        && dbContext.Empresas.Any(empresa =>
                            empresa.EmpresaID == cliente.EmpresaID
                            && empresa.RazonSocial != null
                            && empresa.RazonSocial.Contains(nombre))))));
        }

        var totalRegistros = await query.CountAsync(cancellationToken);
        var skip = (request.Pagina - 1) * request.TamanoPagina;

        var ordenes = await query
            .OrderByDescending(orden => orden.Fecha)
            .ThenByDescending(orden => orden.OrdenCompletaID)
            .Skip(skip)
            .Take(request.TamanoPagina)
            .Select(orden => new OrdenServicioResumenResponse
            {
                OrdenCompletaID = orden.OrdenCompletaID,
                NumeroOrden = orden.NumeroOrden ?? string.Empty,
                FechaServicio = orden.Fecha,
                MontoEstimado = orden.MontoEstimado,
                Estado = dbContext.Estados
                    .Where(estado => estado.EstadoID == orden.EstadoID)
                    .Select(estado => estado.NombreEstado)
                    .FirstOrDefault() ?? string.Empty,
                ClienteNombre = dbContext.Clientes
                    .Where(cliente => cliente.ClienteID == orden.ClienteID)
                    .Select(cliente => cliente.TipoClienteID == 1
                        ? dbContext.Personas
                            .Where(persona => persona.Cedula == cliente.Cedula)
                            .Select(persona => persona.Nombre + " "
                                + persona.Apellido1 + " " + persona.Apellido2)
                            .FirstOrDefault()
                        : dbContext.Empresas
                            .Where(empresa => empresa.EmpresaID == cliente.EmpresaID)
                            .Select(empresa => empresa.RazonSocial)
                            .FirstOrDefault())
                    .FirstOrDefault() ?? string.Empty,
                TecnicoNombre = (
                    from asignacion in dbContext.TechnicianOrders
                    join empleado in dbContext.Empleados
                        on asignacion.EmployeeId equals empleado.EmpleadoId
                    join persona in dbContext.Personas
                        on empleado.Cedula equals persona.Cedula
                    where asignacion.OrderId == orden.OrdenCompletaID
                    orderby asignacion.Id
                    select persona.Nombre + " "
                        + persona.Apellido1 + " " + persona.Apellido2
                ).FirstOrDefault()
            })
            .ToListAsync(cancellationToken);

        var totalPaginas = (int)(((long)totalRegistros + request.TamanoPagina - 1)
            / request.TamanoPagina);

        return new ObtenerOrdenServicioResponse
        {
            Ordenes = ordenes,
            Pagina = request.Pagina,
            TamanoPagina = request.TamanoPagina,
            TotalRegistros = totalRegistros,
            TotalPaginas = totalPaginas
        };
    }

    public async Task<DetalleSeguimientoOrdenServicioResponse?> ObtenerDetalleAsync(
        int ordenCompletaId,
        int? empleadoId,
        CancellationToken cancellationToken = default)
    {
        var orden = await ObtenerOrdenBaseAsync(ordenCompletaId, empleadoId, cancellationToken);
        if (orden is null)
        {
            return null;
        }

        var asignaciones =
            await (from asignacion in dbContext.TechnicianOrders.AsNoTracking()
                   join empleado in dbContext.Empleados.AsNoTracking()
                       on asignacion.EmployeeId equals empleado.EmpleadoId
                   join persona in dbContext.Personas.AsNoTracking()
                       on empleado.Cedula equals persona.Cedula
                   where asignacion.OrderId == ordenCompletaId
                   orderby asignacion.Id
                   select new AsignacionOrdenServicioResponse
                   {
                       TecnicoNombre = persona.Nombre + " "
                           + persona.Apellido1 + " " + persona.Apellido2,
                       Estado = "Asignado",
                       FechaAsignacion = null
                   }).ToListAsync(cancellationToken);

        var historial =
            await (from cambio in dbContext.OrderStatusHistory.AsNoTracking()
                   join nuevoEstado in dbContext.Estados.AsNoTracking()
                       on cambio.NewStatusId equals nuevoEstado.EstadoID
                   join usuario in dbContext.Users.AsNoTracking()
                       on cambio.UserId equals usuario.Id
                   join estadoAnteriorLeft in dbContext.Estados.AsNoTracking()
                       on cambio.PreviousStatusId equals (int?)estadoAnteriorLeft.EstadoID into estadosAnteriores
                   from estadoAnterior in estadosAnteriores.DefaultIfEmpty()
                   where cambio.OrderId == ordenCompletaId
                   orderby cambio.ChangedAtUtc
                   select new CambioEstadoOrdenServicioResponse
                   {
                       EstadoAnterior = estadoAnterior == null
                           ? null
                           : estadoAnterior.NombreEstado,
                       EstadoNuevo = nuevoEstado.NombreEstado,
                       FechaCambio = cambio.ChangedAtUtc,
                       Motivo = cambio.Reason,
                       Usuario = usuario.Name
                   }).ToListAsync(cancellationToken);

        return new DetalleSeguimientoOrdenServicioResponse
        {
            OrdenCompletaID = orden.OrdenCompletaID,
            NumeroOrden = orden.NumeroOrden,
            ClienteID = orden.ClienteID,
            ClienteNombre = orden.ClienteNombre,
            Estado = orden.Estado,
            DireccionID = orden.DireccionID,
            Direcciones = orden.Direcciones,
            FechaServicio = orden.FechaServicio,
            HoraInicio = orden.HoraInicio,
            HoraFinEstimada = orden.HoraFinEstimada,
            Prioridad = orden.Prioridad,
            Observaciones = orden.Observaciones,
            MontoEstimado = orden.MontoEstimado,
            Servicios = orden.Servicios,
            Asignaciones = asignaciones,
            HistorialEstados = historial,
            Documentos = []
        };
    }

    public Task<OrdenServicioDetalleResponse?> BuscarPorNumeroAsync(
        string numeroOrden,
        CancellationToken cancellationToken = default) =>
        ObtenerOrdenBaseAsync(null, null, cancellationToken, numeroOrden);

    public Task<int?> ObtenerEmpleadoIdAsync(
        int usuarioId,
        CancellationToken cancellationToken = default) =>
        dbContext.Users
            .AsNoTracking()
            .Where(usuario => usuario.Id == usuarioId)
            .Select(usuario => usuario.EmployeeId)
            .FirstOrDefaultAsync(cancellationToken);

    private async Task<OrdenServicioDetalleResponse?> ObtenerOrdenBaseAsync(
        int? ordenCompletaId,
        int? empleadoId,
        CancellationToken cancellationToken,
        string? numeroOrden = null)
    {
        var orden = await dbContext.OrdenesCompletas
            .AsNoTracking()
            .FirstOrDefaultAsync(
                item => ordenCompletaId.HasValue
                    ? item.OrdenCompletaID == ordenCompletaId.Value
                    : item.NumeroOrden == numeroOrden,
                cancellationToken);

        if (orden is null)
        {
            return null;
        }

        if (empleadoId.HasValue
            && !await dbContext.TechnicianOrders.AsNoTracking().AnyAsync(
                asignacion => asignacion.OrderId == orden.OrdenCompletaID
                    && asignacion.EmployeeId == empleadoId.Value,
                cancellationToken))
        {
            return null;
        }

        var clienteNombre = await ObtenerNombreClienteAsync(
            orden.ClienteID,
            cancellationToken);
        var estado = await dbContext.Estados
            .AsNoTracking()
            .Where(item => item.EstadoID == orden.EstadoID)
            .Select(item => item.NombreEstado)
            .FirstOrDefaultAsync(cancellationToken) ?? string.Empty;
        var direcciones = await ObtenerDireccionesAsync(
            orden.ClienteID,
            orden.EmpresaID,
            orden.DireccionID,
            cancellationToken);
        var servicios =
            await (from relacion in dbContext.OrdenesMedias.AsNoTracking()
                   join detalle in dbContext.OrdenesUnitarias.AsNoTracking()
                       on relacion.OrdenUnitariaID equals detalle.OrdenUnitariaID
                   join servicio in dbContext.Servicios.AsNoTracking()
                       on detalle.ServicioID equals (int?)servicio.ServicioID
                   where relacion.OrdenCompletaID == orden.OrdenCompletaID
                   orderby detalle.OrdenUnitariaID
                   select new ServicioOrdenResponse
                   {
                       ServicioID = servicio.ServicioID,
                       NombreServicio = servicio.Nombre,
                       CodigoServicio = servicio.Codigo,
                       Cantidad = detalle.Cantidad ?? 0,
                       TiempoEstimado = servicio.TiempoEstimado
                   }).ToListAsync(cancellationToken);

        TimeSpan? horaFinEstimada = null;
        var duracion = DisponibilidadTecnicosCalculator.CalcularDuracionOrden(
            servicios.Select(item => (item.TiempoEstimado, item.Cantidad)).ToList());
        if (orden.HoraInicio.HasValue && duracion.HasValue)
        {
            horaFinEstimada = TimeSpan.FromTicks(
                (orden.HoraInicio.Value + duracion.Value).Ticks % TimeSpan.TicksPerDay);
        }

        return new OrdenServicioDetalleResponse
        {
            OrdenCompletaID = orden.OrdenCompletaID,
            NumeroOrden = orden.NumeroOrden ?? string.Empty,
            ClienteID = orden.ClienteID ?? 0,
            ClienteNombre = clienteNombre,
            Estado = estado,
            DireccionID = orden.DireccionID ?? 0,
            Direcciones = direcciones,
            FechaServicio = orden.Fecha,
            HoraInicio = orden.HoraInicio,
            HoraFinEstimada = horaFinEstimada,
            Prioridad = orden.Prioridad ?? string.Empty,
            Observaciones = orden.Descripcion,
            MontoEstimado = orden.MontoEstimado,
            Servicios = servicios
        };
    }

    private async Task<string> ObtenerNombreClienteAsync(
        int? clienteId,
        CancellationToken cancellationToken)
    {
        if (!clienteId.HasValue)
        {
            return string.Empty;
        }

        var cliente = await dbContext.Clientes
            .AsNoTracking()
            .FirstOrDefaultAsync(
                item => item.ClienteID == clienteId.Value,
                cancellationToken);

        if (cliente is null)
        {
            return string.Empty;
        }

        if (cliente.TipoClienteID == 1 && cliente.Cedula is not null)
        {
            return await dbContext.Personas
                .AsNoTracking()
                .Where(persona => persona.Cedula == cliente.Cedula)
                .Select(persona => persona.Nombre + " "
                    + persona.Apellido1 + " " + persona.Apellido2)
                .FirstOrDefaultAsync(cancellationToken) ?? string.Empty;
        }

        if (cliente.TipoClienteID == 2 && cliente.EmpresaID.HasValue)
        {
            return await dbContext.Empresas
                .AsNoTracking()
                .Where(empresa => empresa.EmpresaID == cliente.EmpresaID.Value)
                .Select(empresa => empresa.RazonSocial)
                .FirstOrDefaultAsync(cancellationToken) ?? string.Empty;
        }

        return string.Empty;
    }

    private async Task<List<DireccionOrdenServicioResponse>> ObtenerDireccionesAsync(
        int? clienteId,
        int? empresaId,
        int? direccionActualId,
        CancellationToken cancellationToken)
    {
        List<int> direccionIds = clienteId.HasValue
            ? await dbContext.CustomerAddressLinks
                .AsNoTracking()
                .Where(link => link.CustomerId == clienteId.Value)
                .Select(link => link.AddressId)
                .Distinct()
                .ToListAsync(cancellationToken)
            : [];

        if (empresaId.HasValue)
        {
            var direccionEmpresaId = await dbContext.Empresas
                .AsNoTracking()
                .Where(empresa => empresa.EmpresaID == empresaId.Value)
                .Select(empresa => empresa.DireccionID)
                .FirstOrDefaultAsync(cancellationToken);
            if (direccionEmpresaId.HasValue)
            {
                direccionIds.Add(direccionEmpresaId.Value);
            }
        }

        if (direccionActualId.HasValue)
        {
            direccionIds.Add(direccionActualId.Value);
        }

        direccionIds = direccionIds.Distinct().ToList();
        if (direccionIds.Count == 0)
        {
            return [];
        }

        return await (from direccion in dbContext.Direcciones.AsNoTracking()
                      join distrito in dbContext.Distritos.AsNoTracking()
                          on direccion.DistritoID equals distrito.DistritoID
                      join canton in dbContext.Cantones.AsNoTracking()
                          on distrito.CantonID equals canton.CantonID
                      join provincia in dbContext.Provincias.AsNoTracking()
                          on canton.ProvinciaID equals provincia.ProvinciaID
                      where direccionIds.Contains(direccion.DireccionID)
                      orderby provincia.NombreProvincia, canton.NombreCanton,
                          distrito.NombreDistrito, direccion.DireccionID
                      select new DireccionOrdenServicioResponse
                      {
                          DireccionID = direccion.DireccionID,
                          Descripcion = provincia.NombreProvincia + ", "
                              + canton.NombreCanton + ", "
                              + distrito.NombreDistrito + " - "
                              + (direccion.DireccionExacta ?? string.Empty)
                      }).ToListAsync(cancellationToken);
    }
}
