namespace SGO.CADISA.Application.Objetos;

public sealed class BuscarClientesFiltro
{
    public string Termino { get; set; } = string.Empty;

    public int Pagina { get; set; } = 1;

    public int TamanoPagina { get; set; } = 10;

    // Filtros del listado: 1 = persona física, 2 = persona jurídica; estado por nombre ("Activo").
    public int? TipoClienteId { get; set; }

    public string? Estado { get; set; }
}

public sealed class ClienteBusquedaResultado
{
    public int ClienteID { get; set; }

    public int TipoClienteID { get; set; }

    public string TipoCliente { get; set; } = string.Empty;

    public string Identificacion { get; set; } = string.Empty;

    public string Nombre { get; set; } = string.Empty;

    public string Telefono { get; set; } = string.Empty;

    public string Correo { get; set; } = string.Empty;

    public int? EstadoID { get; set; }

    public string Estado { get; set; } = string.Empty;

    public int? TipoPagoID { get; set; }

    public string TipoPago { get; set; } = string.Empty;

    public List<DireccionClienteBusqueda> Direcciones { get; set; } = [];
}

public sealed class DireccionClienteBusqueda
{
    public int DireccionID { get; set; }

    public int ProvinciaID { get; set; }

    public string Provincia { get; set; } = string.Empty;

    public int CantonID { get; set; }

    public string Canton { get; set; } = string.Empty;

    public int DistritoID { get; set; }

    public string Distrito { get; set; } = string.Empty;

    public string DireccionExacta { get; set; } = string.Empty;
}

public sealed class ResultadoBusquedaClientes
{
    public List<ClienteBusquedaResultado> Clientes { get; set; } = [];

    public int Pagina { get; set; }

    public int TamanoPagina { get; set; }

    public int TotalRegistros { get; set; }

    public int TotalPaginas { get; set; }

    public bool CoincidenciaExacta { get; set; }
}