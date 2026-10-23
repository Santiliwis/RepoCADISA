namespace SGO.CADISA.Application.Objetos;

public class GenerarFacturaResponse
{
    public bool Exitoso { get; set; }
    public string Mensaje { get; set; } = string.Empty;
    public int? FacturaID { get; set; }
    public string? NumeroFactura { get; set; }
    public bool EsDuplicado { get; set; }
    public int? FacturaExistenteID { get; set; }
}
