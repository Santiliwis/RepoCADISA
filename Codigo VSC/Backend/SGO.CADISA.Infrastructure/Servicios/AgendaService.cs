using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.Agenda;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Persistence;

namespace SGO.CADISA.Infrastructure.Servicios;

public sealed class AgendaService(CadisaDbContext dbContext) : IAgendaService
{
    private const string EstadoActivo = "Activo";
    private const string CategoriaEmpleados = "Empleados";

    public async Task<AgendaOpcionesResponse> ObtenerOpcionesAsync(
        CancellationToken cancellationToken)
    {
        var tecnicos = await ObtenerTecnicosActivosAsync(cancellationToken);
        var idsTecnicos = tecnicos.Select(tecnico => tecnico.EmpleadoId).ToArray();

        var especialidades = idsTecnicos.Length == 0
            ? []
            : await dbContext.TechnicianSpecialties
                .AsNoTracking()
                .Where(especialidad => idsTecnicos.Contains(especialidad.EmpleadoId))
                .ToListAsync(cancellationToken);

        var categorias = await dbContext.CategoriasServicio
            .AsNoTracking()
            .OrderBy(categoria => categoria.DescripcionCategoriaServicio)
            .Select(categoria => new CategoriaEspecialidadResponse(
                categoria.CategoriaServicioID,
                categoria.DescripcionCategoriaServicio))
            .ToListAsync(cancellationToken);

        return new AgendaOpcionesResponse(
            categorias,
            tecnicos.Select(tecnico => new TecnicoEspecialidadesResponse(
                tecnico.EmpleadoId,
                tecnico.Nombre,
                especialidades
                    .Where(especialidad => especialidad.EmpleadoId == tecnico.EmpleadoId)
                    .Select(especialidad => especialidad.CategoriaServicioId)
                    .Order()
                    .ToArray()))
                .ToArray());
    }

    public async Task<EstadoActualizarEspecialidades> ActualizarEspecialidadesAsync(
        int empleadoId,
        ActualizarEspecialidadesRequest request,
        CancellationToken cancellationToken)
    {
        var idsCategorias = request.CategoriaServicioIds.Distinct().ToArray();
        if (idsCategorias.Any(id => id <= 0))
        {
            return EstadoActualizarEspecialidades.CategoriaInvalida;
        }

        var tecnicoExiste = await (
                from empleado in dbContext.Empleados.AsNoTracking()
                join estado in dbContext.Estados.AsNoTracking()
                    on empleado.EstadoId equals estado.EstadoID
                join categoriaEstado in dbContext.StateCategories.AsNoTracking()
                    on estado.CategoriaEstadoID equals categoriaEstado.Id
                where empleado.EmpleadoId == empleadoId
                    && estado.NombreEstado == EstadoActivo
                    && categoriaEstado.Name == CategoriaEmpleados
                select empleado.EmpleadoId)
            .AnyAsync(cancellationToken);
        if (!tecnicoExiste)
        {
            return EstadoActualizarEspecialidades.TecnicoNoEncontrado;
        }

        var categoriasValidas = await dbContext.CategoriasServicio
            .CountAsync(categoria => idsCategorias.Contains(categoria.CategoriaServicioID),
                cancellationToken);
        if (categoriasValidas != idsCategorias.Length)
        {
            return EstadoActualizarEspecialidades.CategoriaInvalida;
        }

        await using var transaction =
            await dbContext.Database.BeginTransactionAsync(cancellationToken);

        await dbContext.TechnicianSpecialties
            .Where(especialidad => especialidad.EmpleadoId == empleadoId)
            .ExecuteDeleteAsync(cancellationToken);

        dbContext.TechnicianSpecialties.AddRange(idsCategorias.Select(categoriaId =>
            new TecnicoEspecialidad
            {
                EmpleadoId = empleadoId,
                CategoriaServicioId = categoriaId
            }));

        await dbContext.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return EstadoActualizarEspecialidades.Actualizada;
    }

    public async Task<ConsultaDisponibilidadResponse> ConsultarDisponibilidadAsync(
        ConsultaDisponibilidadRequest request,
        CancellationToken cancellationToken)
    {
        var tecnicos = await ObtenerTecnicosActivosAsync(cancellationToken);

        if (request.CategoriaServicioId.HasValue)
        {
            var idsConEspecialidad = await dbContext.TechnicianSpecialties
                .AsNoTracking()
                .Where(especialidad =>
                    especialidad.CategoriaServicioId == request.CategoriaServicioId.Value)
                .Select(especialidad => especialidad.EmpleadoId)
                .ToListAsync(cancellationToken);

            tecnicos = tecnicos
                .Where(tecnico => idsConEspecialidad.Contains(tecnico.EmpleadoId))
                .ToList();
        }

        if (tecnicos.Count == 0)
        {
            return CrearRespuestaVacia(request);
        }

        var idsTecnicos = tecnicos.Select(tecnico => tecnico.EmpleadoId).ToArray();
        var inicioDia = request.Fecha.AddDays(-7).ToDateTime(TimeOnly.MinValue);
        var inicioDiaSiguiente = request.Fecha.AddDays(1).ToDateTime(TimeOnly.MinValue);

        var asignaciones = await (
            from asignacion in dbContext.TechnicianOrders.AsNoTracking()
            join orden in dbContext.OrdenesCompletas.AsNoTracking()
                on asignacion.OrderId equals orden.OrdenCompletaID
            join estado in dbContext.Estados.AsNoTracking()
                on orden.EstadoID equals estado.EstadoID into estados
            from estado in estados.DefaultIfEmpty()
            where idsTecnicos.Contains(asignacion.EmployeeId)
                && orden.Fecha.HasValue
                && orden.Fecha.Value >= inicioDia
                && orden.Fecha.Value < inicioDiaSiguiente
            select new AsignacionAgenda(
                asignacion.EmployeeId,
                orden.OrdenCompletaID,
                orden.NumeroOrden,
                orden.Fecha,
                orden.HoraInicio,
                estado == null ? null : estado.NombreEstado))
            .ToListAsync(cancellationToken);

        var asignacionesActivas = asignaciones
            .Where(asignacion => !EstadosOrden.EsFinal(asignacion.Estado))
            .ToList();

        var idsOrdenes = asignacionesActivas
            .Select(asignacion => asignacion.OrdenCompletaId)
            .Distinct()
            .ToArray();

        var duracionesServicios = idsOrdenes.Length == 0
            ? []
            : await (
                from enlace in dbContext.OrdenesMedias.AsNoTracking()
                join detalle in dbContext.OrdenesUnitarias.AsNoTracking()
                    on enlace.OrdenUnitariaID equals detalle.OrdenUnitariaID
                join servicio in dbContext.Servicios.AsNoTracking()
                    on detalle.ServicioID equals (int?)servicio.ServicioID into servicios
                from servicio in servicios.DefaultIfEmpty()
                where idsOrdenes.Contains(enlace.OrdenCompletaID)
                select new DuracionServicioOrden(
                    enlace.OrdenCompletaID,
                    servicio == null ? null : servicio.TiempoEstimado,
                    detalle.Cantidad))
                .ToListAsync(cancellationToken);

        var duracionesPorOrden = CalcularDuraciones(duracionesServicios);
        var inicioConsulta = request.Fecha.ToDateTime(request.HoraInicio);
        // Sin hora de fin se consulta el instante de inicio: ocupado si una orden lo cubre.
        var finConsulta = request.HoraFin.HasValue
            ? request.Fecha.ToDateTime(request.HoraFin.Value)
            : inicioConsulta.AddMinutes(1);
        var respuestaTecnicos = new List<DisponibilidadTecnicoResponse>(tecnicos.Count);

        foreach (var tecnico in tecnicos)
        {
            var conflictos = new List<ConflictoTecnicoResponse>();
            foreach (var asignacion in asignacionesActivas.Where(
                asignacion => asignacion.EmpleadoId == tecnico.EmpleadoId))
            {
                var inicioOcupacion = asignacion.Fecha!.Value.Date;
                if (asignacion.HoraInicio.HasValue)
                {
                    inicioOcupacion = inicioOcupacion.Add(asignacion.HoraInicio.Value);
                }

                var duracionConocida = duracionesPorOrden.TryGetValue(
                    asignacion.OrdenCompletaId,
                    out var duracion)
                    && duracion.HasValue;
                var tiempoOcupado = duracionConocida
                    ? duracion!.Value
                    : TimeSpan.FromDays(1);

                if (!DisponibilidadTecnicosCalculator.SeSuperponen(
                    inicioOcupacion,
                    tiempoOcupado,
                    inicioConsulta,
                    finConsulta))
                {
                    continue;
                }

                var finOcupacion = inicioOcupacion.Add(tiempoOcupado);
                var intervalo = $"{inicioOcupacion:HH:mm} - {finOcupacion:HH:mm}";
                if (finOcupacion.Date > inicioOcupacion.Date)
                {
                    intervalo += " (día siguiente)";
                }

                conflictos.Add(new ConflictoTecnicoResponse(
                    asignacion.OrdenCompletaId,
                    asignacion.NumeroOrden ?? $"Orden #{asignacion.OrdenCompletaId}",
                    intervalo,
                    duracionConocida
                        ? "La asignación se superpone con el intervalo consultado."
                        : "La orden no tiene una duración estimada válida; se considera ocupada por seguridad."));
            }

            respuestaTecnicos.Add(new DisponibilidadTecnicoResponse(
                tecnico.EmpleadoId,
                tecnico.Nombre,
                conflictos.Count == 0,
                conflictos));
        }

        if (request.CategoriaServicioId.HasValue)
        {
            respuestaTecnicos = respuestaTecnicos
                .Where(tecnico => tecnico.Disponible)
                .ToList();
        }

        var hayDisponibles = respuestaTecnicos.Any(tecnico => tecnico.Disponible);
        return new ConsultaDisponibilidadResponse(
            request.Fecha,
            request.HoraInicio,
            request.HoraFin,
            hayDisponibles,
            hayDisponibles
                ? "Se encontraron técnicos disponibles para el horario."
                : "No hay técnicos disponibles. Seleccione otra fecha u horario.",
            respuestaTecnicos);
    }

    public async Task<CalendarioTecnicosResponse> ObtenerCalendarioAsync(
        DateOnly desde,
        DateOnly hasta,
        CancellationToken cancellationToken)
    {
        var tecnicos = await ObtenerTecnicosActivosAsync(cancellationToken);
        var idsTecnicos = tecnicos.Select(tecnico => tecnico.EmpleadoId).ToArray();
        var inicio = desde.ToDateTime(TimeOnly.MinValue);
        var finExclusivo = hasta.AddDays(1).ToDateTime(TimeOnly.MinValue);

        var asignaciones = idsTecnicos.Length == 0
            ? []
            : await (
                from asignacion in dbContext.TechnicianOrders.AsNoTracking()
                join orden in dbContext.OrdenesCompletas.AsNoTracking()
                    on asignacion.OrderId equals orden.OrdenCompletaID
                join estado in dbContext.Estados.AsNoTracking()
                    on orden.EstadoID equals estado.EstadoID into estados
                from estado in estados.DefaultIfEmpty()
                where idsTecnicos.Contains(asignacion.EmployeeId)
                    && orden.Fecha.HasValue
                    && orden.Fecha.Value >= inicio
                    && orden.Fecha.Value < finExclusivo
                select new AsignacionAgenda(
                    asignacion.EmployeeId,
                    orden.OrdenCompletaID,
                    orden.NumeroOrden,
                    orden.Fecha,
                    orden.HoraInicio,
                    estado == null ? null : estado.NombreEstado))
                .ToListAsync(cancellationToken);

        var idsOrdenes = asignaciones
            .Select(asignacion => asignacion.OrdenCompletaId)
            .Distinct()
            .ToArray();

        var duracionesServicios = idsOrdenes.Length == 0
            ? []
            : await (
                from enlace in dbContext.OrdenesMedias.AsNoTracking()
                join detalle in dbContext.OrdenesUnitarias.AsNoTracking()
                    on enlace.OrdenUnitariaID equals detalle.OrdenUnitariaID
                join servicio in dbContext.Servicios.AsNoTracking()
                    on detalle.ServicioID equals (int?)servicio.ServicioID into servicios
                from servicio in servicios.DefaultIfEmpty()
                where idsOrdenes.Contains(enlace.OrdenCompletaID)
                select new DuracionServicioOrden(
                    enlace.OrdenCompletaID,
                    servicio == null ? null : servicio.TiempoEstimado,
                    detalle.Cantidad))
                .ToListAsync(cancellationToken);

        var duracionesPorOrden = CalcularDuraciones(duracionesServicios);

        var eventos = asignaciones
            .OrderBy(asignacion => asignacion.Fecha)
            .ThenBy(asignacion => asignacion.HoraInicio)
            .Select(asignacion =>
            {
                TimeOnly? horaInicio = asignacion.HoraInicio.HasValue
                    ? TimeOnly.FromTimeSpan(asignacion.HoraInicio.Value)
                    : null;
                // Sin duración conocida no se inventa la hora de fin; el calendario la muestra solo con la de inicio.
                TimeOnly? horaFin = horaInicio.HasValue
                    && duracionesPorOrden.TryGetValue(asignacion.OrdenCompletaId, out var duracion)
                    && duracion.HasValue
                        ? horaInicio.Value.Add(duracion.Value)
                        : null;

                return new AsignacionCalendarioResponse(
                    asignacion.OrdenCompletaId,
                    asignacion.NumeroOrden ?? $"Orden #{asignacion.OrdenCompletaId}",
                    asignacion.EmpleadoId,
                    DateOnly.FromDateTime(asignacion.Fecha!.Value),
                    horaInicio,
                    horaFin,
                    asignacion.Estado);
            })
            .ToArray();

        return new CalendarioTecnicosResponse(
            desde,
            hasta,
            tecnicos.Select(tecnico => new TecnicoCalendarioResponse(tecnico.EmpleadoId, tecnico.Nombre)).ToArray(),
            eventos);
    }

    private Task<List<TecnicoBase>> ObtenerTecnicosActivosAsync(
        CancellationToken cancellationToken) =>
        ObtenerTecnicosActivosQuery().ToListAsync(cancellationToken);

    private IQueryable<TecnicoBase> ObtenerTecnicosActivosQuery() =>
        from empleado in dbContext.Empleados.AsNoTracking()
        join estado in dbContext.Estados.AsNoTracking()
            on empleado.EstadoId equals estado.EstadoID
        join categoriaEstado in dbContext.StateCategories.AsNoTracking()
            on estado.CategoriaEstadoID equals categoriaEstado.Id
        join persona in dbContext.Personas.AsNoTracking()
            on empleado.Cedula equals persona.Cedula
        where estado.NombreEstado == EstadoActivo
            && categoriaEstado.Name == CategoriaEmpleados
        select new TecnicoBase(
            empleado.EmpleadoId,
            persona.Nombre + " " + persona.Apellido1 + " " + persona.Apellido2);

    private static Dictionary<int, TimeSpan?> CalcularDuraciones(
        IReadOnlyList<DuracionServicioOrden> servicios)
    {
        var duraciones = new Dictionary<int, TimeSpan?>();
        foreach (var grupo in servicios.GroupBy(servicio => servicio.OrdenCompletaId))
        {
            decimal minutosTotales = 0;
            var duracionValida = true;

            foreach (var servicio in grupo)
            {
                if (servicio.Cantidad is not > 0
                    || !DisponibilidadTecnicosCalculator.TryParseDuracionMinutos(
                        servicio.TiempoEstimado,
                        out var minutosServicio))
                {
                    duracionValida = false;
                    break;
                }

                if (servicio.Cantidad.Value > 10080m / minutosServicio)
                {
                    duracionValida = false;
                    break;
                }

                minutosTotales += minutosServicio * servicio.Cantidad.Value;
            }

            if (!duracionValida
                || minutosTotales <= 0
                || minutosTotales > 10080m)
            {
                duraciones[grupo.Key] = null;
                continue;
            }

            duraciones[grupo.Key] = TimeSpan.FromMinutes((double)decimal.Ceiling(minutosTotales));
        }

        return duraciones;
    }

    private static ConsultaDisponibilidadResponse CrearRespuestaVacia(
        ConsultaDisponibilidadRequest request) =>
        new(
            request.Fecha,
            request.HoraInicio,
            request.HoraFin,
            false,
            "No hay técnicos disponibles. Seleccione otra fecha u horario.",
            []);

    private sealed record TecnicoBase(int EmpleadoId, string Nombre);

    private sealed record AsignacionAgenda(
        int EmpleadoId,
        int OrdenCompletaId,
        string? NumeroOrden,
        DateTime? Fecha,
        TimeSpan? HoraInicio,
        string? Estado);

    private sealed record DuracionServicioOrden(
        int OrdenCompletaId,
        string? TiempoEstimado,
        decimal? Cantidad);
}
