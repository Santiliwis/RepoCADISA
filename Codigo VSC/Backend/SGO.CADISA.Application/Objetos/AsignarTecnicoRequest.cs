namespace SGO.CADISA.Application.Objetos;

public sealed class AsignarTecnicoRequest
{
    public int TecnicoId { get; set; }
    public string? Motivo { get; set; }
}

public sealed class AsignarTecnicoResponse
{
    public bool Exitoso { get; set; }
    public string Mensaje { get; set; } = string.Empty;
    public int OrdenCompletaID { get; set; }
    public string NumeroOrden { get; set; } = string.Empty;
    public string Estado { get; set; } = string.Empty;
    public string TecnicoNombre { get; set; } = string.Empty;
    public DateTime FechaAsignacion { get; set; }
    public string? TecnicoAnterior { get; set; }
}

public enum EstadoResultadoAsignar
{
    Asignada,
    Reasignada,
    OrdenNoEncontrada,
    OrdenFinalizada,
    TecnicoNoDisponible,
    TecnicoNoExiste,
    ChoqueHorario,
    MotivoRequerido,
    NoAutorizado
}
