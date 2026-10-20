namespace SGO.CADISA.Application.Objetos;

public sealed class ActualizarClienteRequest
{
    public string Identificacion { get; set; } = string.Empty;
    public string Telefono { get; set; } = string.Empty;
    public string Correo { get; set; } = string.Empty;
    public int DistritoID { get; set; }
    public string DireccionExacta { get; set; } = string.Empty;
    public int TipoPagoID { get; set; }
}