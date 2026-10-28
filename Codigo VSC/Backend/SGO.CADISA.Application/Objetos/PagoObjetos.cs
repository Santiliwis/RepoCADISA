namespace SGO.CADISA.Application.Objetos;

public class RegistrarPagoRequest
{
    public decimal Monto { get; set; }
    public string MedioPago { get; set; } = string.Empty;
    public string Referencia { get; set; } = string.Empty;
}

public class RegistrarPagoResponse
{
    public bool Exitoso { get; set; }
    public string Mensaje { get; set; } = string.Empty;
    public decimal SaldoRestante { get; set; }
    public string EstadoFactura { get; set; } = string.Empty;
}
