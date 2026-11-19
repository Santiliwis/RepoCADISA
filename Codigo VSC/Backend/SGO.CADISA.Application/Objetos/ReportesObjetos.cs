namespace SGO.CADISA.Application.Objetos;

public enum TipoReporte { Operativo, Financiero }

public sealed class ReporteFiltro
{
    public DateOnly FechaInicio { get; init; }
    public DateOnly FechaFin { get; init; }
    public TipoReporte Tipo { get; init; }
}

public sealed class IndicadorReporte
{
    public string Codigo { get; init; } = "";
    public string Nombre { get; init; } = "";
    public decimal Valor { get; init; }
    public int CantidadRegistros { get; init; }
    public bool TieneDesglose { get; init; }
}

public sealed class ReporteResponse
{
    public TipoReporte Tipo { get; init; }
    public DateOnly FechaInicio { get; init; }
    public DateOnly FechaFin { get; init; }
    public DateTime GeneradoUtc { get; init; }
    public bool SinDatos { get; init; }
    public IReadOnlyList<IndicadorReporte> Indicadores { get; init; } = [];
}

public sealed record OrdenDesgloseItem(
    int OrdenCompletaID, string? NumeroOrden, DateTime Fecha,
    int? ClienteID, string? ClienteNombre, decimal Monto);

public sealed record FacturaDesgloseItem(
    int FacturaID, string NumeroFactura, DateTime FechaEmision,
    int ClienteID, string? ClienteNombre, string Estado,
    decimal Total, decimal SaldoPendiente);

public sealed record PagoDesgloseItem(
    int PagoID, int FacturaID, string NumeroFactura, DateTime Fecha,
    string MedioPago, string Referencia, decimal Monto);

public sealed class DesgloseResponse
{
    public string IndicadorCodigo { get; init; } = "";
    public decimal Total { get; init; }
    public IReadOnlyList<object> Registros { get; init; } = [];
}
