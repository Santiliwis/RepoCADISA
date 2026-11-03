
namespace SGO.CADISA.Application.Objetos;

public sealed class MiAgendaTecnicoResponse
{
    public List<MiOrdenTecnicoResponse> Ordenes { get; set; } = [];

    public int Pagina { get; set; }

    public int TamanoPagina { get; set; }

    public int TotalRegistros { get; set; }

    public int TotalPaginas { get; set; }
}

public sealed class MiOrdenTecnicoResponse
{
    public int OrdenCompletaID { get; set; }

    public string NumeroOrden { get; set; } = string.Empty;

    public DateTime? FechaServicio { get; set; }

    public TimeSpan? HoraInicio { get; set; }

    public string Estado { get; set; } = string.Empty;

    public string Direccion { get; set; } = string.Empty;

    public string ClienteNombre { get; set; } = string.Empty;

    public string? TelefonoContacto { get; set; }

    public string? Observaciones { get; set; }

    public List<ServicioOrdenResponse> Servicios { get; set; } = [];
}
