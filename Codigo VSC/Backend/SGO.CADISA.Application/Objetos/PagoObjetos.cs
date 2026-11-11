namespace SGO.CADISA.Application.Objetos;

public class RegistrarPagoRequest
{
    public decimal Monto { get; set; }
    public string MedioPago { get; set; } = string.Empty;
    public string Referencia { get; set; } = string.Empty;

    // Fecha en que el cliente pagó. Si no se indica, se usa la fecha actual.
    public DateOnly? Fecha { get; set; }
}

public class RegistrarPagoResponse
{
    public bool Exitoso { get; set; }
    public string Mensaje { get; set; } = string.Empty;
    public decimal SaldoRestante { get; set; }
    public string EstadoFactura { get; set; } = string.Empty;
}
