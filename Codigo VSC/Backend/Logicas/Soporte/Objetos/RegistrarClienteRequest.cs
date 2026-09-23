namespace SGO.CADISA.Application.Objetos;

public sealed class RegistrarClienteRequest
{
    public int TipoClienteID { get; set; }

    public string Cedula { get; set; } = string.Empty;

    public string Nombre { get; set; } = string.Empty;

    public string Apellido1 { get; set; } = string.Empty;

    public string Apellido2 { get; set; } = string.Empty;

    public string RazonSocial { get; set; } = string.Empty;

    public string Telefono { get; set; } = string.Empty;

    public string Correo { get; set; } = string.Empty;

    public int DistritoID { get; set; }

    public string DireccionExacta { get; set; } = string.Empty;

    public int TipoPagoID { get; set; }

    public int? EstadoID { get; set; }
}