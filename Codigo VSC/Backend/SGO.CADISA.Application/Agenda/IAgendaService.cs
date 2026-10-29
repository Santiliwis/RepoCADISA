namespace SGO.CADISA.Application.Agenda;

public interface IAgendaService
{
    Task<AgendaOpcionesResponse> ObtenerOpcionesAsync(CancellationToken cancellationToken);

    Task<EstadoActualizarEspecialidades> ActualizarEspecialidadesAsync(
        int empleadoId,
        ActualizarEspecialidadesRequest request,
        CancellationToken cancellationToken);

    Task<ConsultaDisponibilidadResponse> ConsultarDisponibilidadAsync(
        ConsultaDisponibilidadRequest request,
        CancellationToken cancellationToken);

    Task<CalendarioTecnicosResponse> ObtenerCalendarioAsync(
        DateOnly desde,
        DateOnly hasta,
        CancellationToken cancellationToken);
}
