using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.Agenda;

namespace SGO.CADISA.Api;

public static class AgendaEndpoints
{
    public static void MapAgendaEndpoints(this WebApplication app)
    {
        var agenda = app.MapGroup("/api/agenda")
            .WithTags("Agenda")
            .RequireAuthorization(CadisaPolicies.OrderManagement);

        agenda.MapGet(
                "/opciones",
                async Task<Ok<AgendaOpcionesResponse>> (
                    IAgendaService servicio,
                    CancellationToken cancellationToken) =>
                {
                    var opciones = await servicio.ObtenerOpcionesAsync(cancellationToken);
                    return TypedResults.Ok(opciones);
                })
            .WithName("ObtenerOpcionesAgenda")
            .WithSummary("Obtiene técnicos activos, especialidades y categorías disponibles.")
            .WithDescription("Lista los empleados técnicos activos y sus especialidades configuradas.")
            .Produces(StatusCodes.Status401Unauthorized)
            .Produces(StatusCodes.Status403Forbidden);

        agenda.MapPut(
                "/tecnicos/{empleadoId:int}/especialidades",
                async Task<Results<
                    Ok<ActualizarEspecialidadesResponse>,
                    BadRequest<ProblemDetails>,
                    NotFound<ProblemDetails>>> (
                    int empleadoId,
                    ActualizarEspecialidadesRequest request,
                    HttpContext httpContext,
                    IAntiforgery antiforgery,
                    IAgendaService servicio,
                    CancellationToken cancellationToken) =>
                {
                    if (empleadoId <= 0 || request.CategoriaServicioIds is null)
                    {
                        return TypedResults.BadRequest(new ProblemDetails
                        {
                            Status = StatusCodes.Status400BadRequest,
                            Title = "Solicitud inválida",
                            Detail = "Indique un técnico válido y una lista de categorías."
                        });
                    }

                    if (!await antiforgery.IsRequestValidAsync(httpContext))
                    {
                        return TypedResults.BadRequest(new ProblemDetails
                        {
                            Status = StatusCodes.Status400BadRequest,
                            Title = "Token de seguridad inválido",
                            Detail = "Actualice la página e intente guardar de nuevo."
                        });
                    }

                    var resultado = await servicio.ActualizarEspecialidadesAsync(
                        empleadoId,
                        request,
                        cancellationToken);

                    return resultado switch
                    {
                        EstadoActualizarEspecialidades.Actualizada =>
                            TypedResults.Ok(new ActualizarEspecialidadesResponse(
                                "Las especialidades del técnico se actualizaron.")),
                        EstadoActualizarEspecialidades.TecnicoNoEncontrado =>
                            TypedResults.NotFound(new ProblemDetails
                            {
                                Status = StatusCodes.Status404NotFound,
                                Title = "Técnico no encontrado",
                                Detail = "El técnico no existe o no está activo."
                            }),
                        _ => TypedResults.BadRequest(new ProblemDetails
                        {
                            Status = StatusCodes.Status400BadRequest,
                            Title = "Categoría inválida",
                            Detail = "Seleccione categorías de servicio existentes."
                        })
                    };
                })
            .WithName("ActualizarEspecialidadesTecnico")
            .WithSummary("Reemplaza las especialidades de un técnico.")
            .WithDescription("Guarda las categorías de servicio que el técnico está habilitado para atender.")
            .Produces(StatusCodes.Status401Unauthorized)
            .Produces(StatusCodes.Status403Forbidden);

        agenda.MapGet(
                "/disponibilidad",
                async Task<Results<
                    Ok<ConsultaDisponibilidadResponse>,
                    BadRequest<ProblemDetails>>> (
                    [AsParameters] ConsultaDisponibilidadRequest request,
                    IAgendaService servicio,
                    CancellationToken cancellationToken) =>
                {
                    if (request.Fecha == default
                        || (request.HoraFin.HasValue && request.HoraFin.Value <= request.HoraInicio)
                        || request.CategoriaServicioId is <= 0)
                    {
                        return TypedResults.BadRequest(new ProblemDetails
                        {
                            Status = StatusCodes.Status400BadRequest,
                            Title = "Intervalo inválido",
                            Detail = "Si se indica hora de fin, debe ser posterior a la hora de inicio, y la especialidad debe ser válida."
                        });
                    }

                    var resultado = await servicio.ConsultarDisponibilidadAsync(
                        request,
                        cancellationToken);
                    return TypedResults.Ok(resultado);
                })
            .WithName("ConsultarDisponibilidadTecnicos")
            .WithSummary("Consulta la disponibilidad de técnicos por fecha, intervalo y especialidad.")
            .WithDescription("Sin filtro de especialidad devuelve técnicos activos disponibles y en conflicto. Con filtro muestra solo los que cumplen la especialidad y están disponibles.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .Produces(StatusCodes.Status401Unauthorized)
            .Produces(StatusCodes.Status403Forbidden);

        agenda.MapGet(
                "/calendario",
                async Task<Results<
                    Ok<CalendarioTecnicosResponse>,
                    BadRequest<ProblemDetails>>> (
                    DateOnly desde,
                    DateOnly hasta,
                    IAgendaService servicio,
                    CancellationToken cancellationToken) =>
                {
                    if (hasta < desde || hasta.DayNumber - desde.DayNumber > 41)
                    {
                        return TypedResults.BadRequest(new ProblemDetails
                        {
                            Status = StatusCodes.Status400BadRequest,
                            Title = "Rango inválido",
                            Detail = "La fecha final debe ser igual o posterior a la inicial y el rango no puede superar seis semanas."
                        });
                    }

                    var calendario = await servicio.ObtenerCalendarioAsync(desde, hasta, cancellationToken);
                    return TypedResults.Ok(calendario);
                })
            .WithName("ObtenerCalendarioTecnicos")
            .WithSummary("Lista las asignaciones de los técnicos activos entre dos fechas.")
            .WithDescription("Devuelve cada orden asignada con su técnico, día, hora de inicio y hora de fin estimada.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .Produces(StatusCodes.Status401Unauthorized)
            .Produces(StatusCodes.Status403Forbidden);
    }
}
