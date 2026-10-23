namespace SGO.CADISA.Infrastructure.Persistence;

public class Factura
{
    public int FacturaID { get; set; }
    public int OrdenCompletaID { get; set; }
    public int ClienteID { get; set; }
    public string NumeroFactura { get; set; } = string.Empty;
    public DateTime FechaEmision { get; set; }

    // 👇 NUEVA PROPIEDAD PARA EL VENCIMIENTO 👇
    public DateTime? FechaVencimiento { get; set; }

    public decimal Subtotal { get; set; }
    public decimal Impuestos { get; set; }
    public decimal Total { get; set; }

    public decimal SaldoPendiente { get; set; }

    public string Estado { get; set; } = "Pendiente";
    public int CreadoPorUsuarioID { get; set; }
    public DateTime CreadoEn { get; set; }

    public virtual ICollection<FacturaDetalle> Detalles { get; set; } = new List<FacturaDetalle>();
}

public class FacturaDetalle
{
    public int FacturaDetalleID { get; set; }
    public int FacturaID { get; set; }
    public string Descripcion { get; set; } = string.Empty;
    public decimal Cantidad { get; set; }
    public decimal PrecioUnitario { get; set; }
    public decimal SubtotalLinea { get; set; }

    public virtual Factura Factura { get; set; } = null!;
}

// 👇 NUEVA CLASE PARA LOS PAGOS 👇
public class Pago
{
    public int PagoID { get; set; }
    public int FacturaID { get; set; }
    public DateTime Fecha { get; set; }
    public decimal Monto { get; set; }
    public string MedioPago { get; set; } = string.Empty;
    public string Referencia { get; set; } = string.Empty;
    public int UsuarioID { get; set; }
}
