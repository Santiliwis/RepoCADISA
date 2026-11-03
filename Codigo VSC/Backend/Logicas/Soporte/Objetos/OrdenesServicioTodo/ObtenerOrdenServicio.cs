
namespace SGO.CADISA.Application.Objetos;

public sealed class ObtenerOrdenServicioRequest
{
    public int Pagina { get; set; } = 1;
    public int TamanoPagina { get; set; } = 10;

    public DateTime? FechaInicio { get; set; }
    public DateTime? FechaFin { get; set; }
    public int? ClienteId { get; set; }
    public int? TecnicoId { get; set; }
    public string? Estado { get; set; }
    public string? NumeroOrden { get; set; }
    public int? OrdenCompletaID { get; set; }
}

public sealed class ObtenerOrdenServicioResponse
{
    public List<OrdenServicioResumenResponse> Ordenes { get; set; } = [];
    public int Pagina { get; set; }
    public int TamanoPagina { get; set; }
    public int TotalRegistros { get; set; }
    public int TotalPaginas { get; set; }
}

public sealed class OrdenServicioResumenResponse
{
    public int OrdenCompletaID { get; set; }
    public string NumeroOrden { get; set; } = string.Empty;
    public string ClienteNombre { get; set; } = string.Empty;
    public DateTime? FechaServicio { get; set; }
    public string? TecnicoNombre { get; set; }
    public decimal? MontoEstimado { get; set; }
    public string Estado { get; set; } = string.Empty;
}

public class OrdenServicioDetalleResponse
{
    public int OrdenCompletaID { get; set; }
    public string NumeroOrden { get; set; } = string.Empty;
    public int ClienteID { get; set; }
    public string ClienteNombre { get; set; } = string.Empty;
    public string? TelefonoContacto { get; set; }
    public string Estado { get; set; } = string.Empty;
    public int DireccionID { get; set; }
    public List<DireccionOrdenServicioResponse> Direcciones { get; set; } = [];
    public DateTime? FechaServicio { get; set; }
    public TimeSpan? HoraInicio { get; set; }
    public TimeSpan? HoraFinEstimada { get; set; }
    public string Prioridad { get; set; } = string.Empty;
    public string? Observaciones { get; set; }
    public decimal? MontoEstimado { get; set; }
    public List<ServicioOrdenResponse> Servicios { get; set; } = [];
}

public sealed class DetalleSeguimientoOrdenServicioResponse : OrdenServicioDetalleResponse
{
    public List<AsignacionOrdenServicioResponse> Asignaciones { get; set; } = [];
    public List<CambioEstadoOrdenServicioResponse> HistorialEstados { get; set; } = [];
    public List<DocumentoOrdenServicioResponse> Documentos { get; set; } = [];
}

public sealed class DireccionOrdenServicioResponse
{
    public int DireccionID { get; set; }
    public string Descripcion { get; set; } = string.Empty;
}

public sealed class ServicioOrdenResponse
{
    public int ServicioID { get; set; }
    public string NombreServicio { get; set; } = string.Empty;
    public string CodigoServicio { get; set; } = string.Empty;
    public decimal Cantidad { get; set; }
    public string? TiempoEstimado { get; set; }
}

public sealed class AsignacionOrdenServicioResponse
{
    public string TecnicoNombre { get; set; } = string.Empty;
    public string Estado { get; set; } = string.Empty;
    public DateTime? FechaAsignacion { get; set; }
}

public sealed class CambioEstadoOrdenServicioResponse
{
    public string? EstadoAnterior { get; set; }
    public string EstadoNuevo { get; set; } = string.Empty;
    public DateTime FechaCambio { get; set; }
    public string? Motivo { get; set; }
    public string Usuario { get; set; } = string.Empty;
}

public sealed class DocumentoOrdenServicioResponse
{
    public string Nombre { get; set; } = string.Empty;
    public string Url { get; set; } = string.Empty;
    public DateTime FechaRegistro { get; set; }
}

public sealed class ActualizarOrdenServicioRequest
{
    public int DireccionID { get; set; }
    public DateTime FechaServicio { get; set; }
    public TimeSpan HoraInicio { get; set; }
    public string Observaciones { get; set; } = string.Empty;
    public string? MotivoReprogramacion { get; set; }

    // Estado de la orden
    public string? Estado { get; set; }

    public List<CrearOrdenServicioDetalleRequest> Servicios { get; set; } = [];
}

public sealed class ActualizarOrdenServicioResponse
{
    public string Mensaje { get; set; } = string.Empty;
    public string Estado { get; set; } = string.Empty;
    public List<CambioOrdenServicioResponse> Cambios { get; set; } = [];
}

public sealed class CambioOrdenServicioResponse
{
    public string Campo { get; set; } = string.Empty;
    public string ValorAnterior { get; set; } = string.Empty;
    public string ValorNuevo { get; set; } = string.Empty;
}

public enum EstadoResultadoActualizarOrden
{
    Actualizada,
    NoEncontrada,
    NoEditable,
    Invalida
}

public sealed class ResultadoActualizarOrdenServicio
{
    public EstadoResultadoActualizarOrden EstadoResultado { get; set; }
    public string Mensaje { get; set; } = string.Empty;
    public Dictionary<string, string[]> Errores { get; set; } = [];
    public ActualizarOrdenServicioResponse? Respuesta { get; set; }
}
