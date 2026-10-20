namespace SGO.CADISA.Application.Objetos;

public sealed class CrearOrdenServicioRequest
{
    public int ClienteID { get; set; }

    public int DireccionID { get; set; }

    public DateTime FechaServicio { get; set; }

    public TimeSpan HoraInicio { get; set; }

    public string Prioridad { get; set; } = string.Empty;

    public string? Observaciones { get; set; }

    public List<CrearOrdenServicioDetalleRequest> Servicios { get; set; } = [];
}


public sealed class CrearOrdenServicioDetalleRequest
{
    public int ServicioID { get; set; }

    public decimal Cantidad { get; set; }
}


public sealed class ResultadoCrearOrdenServicio
{
    public bool Exitoso { get; set; }

    public int? OrdenCompletaID { get; set; }

    public string? NumeroOrden { get; set; }

    public decimal? MontoEstimado { get; set; }

    public string? Estado { get; set; }

    public string? Mensaje { get; set; }

    public Dictionary<string, string[]> Errores { get; set; } = [];
}

public sealed class ModificarOrdenServicioRequest
{
    public bool Exitoso { get; set; }
    public int OrdenCompletaID { get; set; }

    public int ClienteID { get; set; }

    public int DireccionID { get; set; }

    public DateTime FechaServicio { get; set; }

    public TimeSpan HoraInicio { get; set; }

    public string Prioridad { get; set; } = string.Empty;

    public string? Observaciones { get; set; }

    public List<CrearOrdenServicioDetalleRequest> Servicios { get; set; } = [];
}