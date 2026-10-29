namespace SGO.CADISA.Application.Objetos;

public class FacturaResumenDto
{
    public int FacturaID { get; set; }
    public string NumeroFactura { get; set; } = string.Empty;
    public int ClienteID { get; set; }
    public string ClienteNombre { get; set; } = string.Empty;
    public DateTime FechaEmision { get; set; }
    public DateTime? FechaVencimiento { get; set; }
    public decimal Total { get; set; }
    public decimal Abonado { get; set; }
    public decimal SaldoPendiente { get; set; }
    public string Estado { get; set; } = string.Empty;
}

public class MovimientoEstadoCuentaDto
{
    public DateTime Fecha { get; set; }
    public string Documento { get; set; } = string.Empty;
    public string Tipo { get; set; } = string.Empty;
    public decimal Cargo { get; set; }
    public decimal Abono { get; set; }
    public decimal SaldoAcumulado { get; set; }
}

public class EstadoCuentaResponse
{
    public int ClienteID { get; set; }
    public string ClienteNombre { get; set; } = string.Empty;
    public decimal SaldoTotal { get; set; }
    public List<MovimientoEstadoCuentaDto> Movimientos { get; set; } = new();
}
