namespace SGO.CADISA.Application.Agenda;

/// <summary>Filters technicians by a requested service interval and optional specialty.</summary>
public sealed record ConsultaDisponibilidadRequest(
    DateOnly Fecha,
    TimeOnly HoraInicio,
    TimeOnly? HoraFin,
    int? CategoriaServicioId);

/// <summary>Describes an assignment that overlaps a requested interval.</summary>
public sealed record ConflictoTecnicoResponse(
    int OrdenCompletaId,
    string NumeroOrden,
    string Intervalo,
    string Motivo);

/// <summary>Reports whether a technician can take the requested service interval.</summary>
public sealed record DisponibilidadTecnicoResponse(
    int EmpleadoId,
    string Nombre,
    bool Disponible,
    IReadOnlyList<ConflictoTecnicoResponse> Conflictos);

/// <summary>Returns availability results for a requested schedule.</summary>
public sealed record ConsultaDisponibilidadResponse(
    DateOnly Fecha,
    TimeOnly HoraInicio,
    TimeOnly? HoraFin,
    bool HayDisponibles,
    string Mensaje,
    IReadOnlyList<DisponibilidadTecnicoResponse> Tecnicos);

/// <summary>Provides service categories and active technicians for agenda setup.</summary>
public sealed record AgendaOpcionesResponse(
    IReadOnlyList<CategoriaEspecialidadResponse> Categorias,
    IReadOnlyList<TecnicoEspecialidadesResponse> Tecnicos);

/// <summary>Represents a service category that may be assigned as a technician specialty.</summary>
public sealed record CategoriaEspecialidadResponse(
    int CategoriaServicioId,
    string Nombre);

/// <summary>Represents an active technician and their configured specialties.</summary>
public sealed record TecnicoEspecialidadesResponse(
    int EmpleadoId,
    string Nombre,
    IReadOnlyList<int> CategoriaServicioIds);

/// <summary>Replaces the complete specialty list for one technician.</summary>
public sealed record ActualizarEspecialidadesRequest(
    IReadOnlyList<int> CategoriaServicioIds);

/// <summary>Describes the result of replacing a technician's specialties.</summary>
public sealed record ActualizarEspecialidadesResponse(string Mensaje);

/// <summary>One technician assignment placed on the agenda calendar.</summary>
public sealed record AsignacionCalendarioResponse(
    int OrdenCompletaId,
    string NumeroOrden,
    int EmpleadoId,
    DateOnly Fecha,
    TimeOnly? HoraInicio,
    TimeOnly? HoraFin,
    string? Estado);

/// <summary>Active technicians and their assignments between two dates (inclusive).</summary>
public sealed record CalendarioTecnicosResponse(
    DateOnly Desde,
    DateOnly Hasta,
    IReadOnlyList<TecnicoCalendarioResponse> Tecnicos,
    IReadOnlyList<AsignacionCalendarioResponse> Asignaciones);

/// <summary>Technician shown as a row or color on the agenda calendar.</summary>
public sealed record TecnicoCalendarioResponse(int EmpleadoId, string Nombre);

public enum EstadoActualizarEspecialidades
{
    Actualizada,
    TecnicoNoEncontrado,
    CategoriaInvalida
}
