using System.Globalization;

namespace SGO.CADISA.Application.Objetos;

// Reglas de RM-07-01 (generar factura) y RM-08-01 (registrar pagos y abonos).
// Se separan del acceso a datos para probarlas sin base de datos.
public static class ReglasFacturacion
{
    public const string EstadoPendiente = "Pendiente";
    public const string EstadoAbonada = "Abonada";
    public const string EstadoPagada = "Pagada";
    public const string EstadoAnulada = "Anulada";

    // Plazo de crédito para calcular el vencimiento. Propuesta del equipo:
    // confirmar con CADISA antes de producción.
    public const int DiasCredito = 30;

    public const int LargoMaximoReferencia = 100;

    // Costa Rica no cambia de horario: siempre UTC-6. La base guarda instantes UTC
    // y las reglas de fechas (vencimiento, fecha del pago) usan el día en Costa Rica.
    public static readonly TimeSpan DesfaseCostaRica = TimeSpan.FromHours(-6);

    public static readonly string[] MediosPago = ["Efectivo", "Transferencia", "Tarjeta"];

    private const string PrefijoNumero = "F-";

    public static string SiguienteNumero(string? ultimoNumero)
    {
        var siguiente = 1;

        if (!string.IsNullOrWhiteSpace(ultimoNumero)
            && ultimoNumero.StartsWith(PrefijoNumero, StringComparison.Ordinal)
            && int.TryParse(
                ultimoNumero.AsSpan(PrefijoNumero.Length),
                NumberStyles.None,
                CultureInfo.InvariantCulture,
                out var actual))
        {
            siguiente = actual + 1;
        }

        return $"{PrefijoNumero}{siguiente.ToString("D8", CultureInfo.InvariantCulture)}";
    }

    public static TotalesFactura CalcularTotales(IEnumerable<LineaFactura> lineas)
    {
        var calculadas = new List<LineaFacturaCalculada>();
        decimal subtotal = 0;
        decimal impuestos = 0;

        foreach (var linea in lineas)
        {
            var subtotalLinea = Math.Round(linea.Cantidad * linea.PrecioUnitario, 2);
            var impuestoLinea = Math.Round(subtotalLinea * (linea.PorcentajeImpuesto / 100m), 2);

            subtotal += subtotalLinea;
            impuestos += impuestoLinea;
            calculadas.Add(new LineaFacturaCalculada(
                linea.Descripcion, linea.Cantidad, linea.PrecioUnitario, subtotalLinea));
        }

        return new TotalesFactura(subtotal, impuestos, subtotal + impuestos, calculadas);
    }

    // Una orden se factura solo si tiene al menos una línea con cantidad y precio.
    public static string? ValidarDetalle(TotalesFactura totales) =>
        totales.Lineas.Count == 0 || totales.Total <= 0
            ? "La orden no tiene servicios con cantidad y precio para facturar."
            : null;

    public static DateOnly FechaLocal(DateTime instanteUtc) =>
        DateOnly.FromDateTime(instanteUtc + DesfaseCostaRica);

    // Medianoche de Costa Rica de ese día, expresada en UTC.
    public static DateTime InicioDelDiaUtc(DateOnly fecha) =>
        fecha.ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc) - DesfaseCostaRica;

    public static DateTime CalcularVencimiento(DateTime fechaEmisionUtc) =>
        InicioDelDiaUtc(FechaLocal(fechaEmisionUtc).AddDays(DiasCredito));

    // Devuelve el mensaje de error, o null si el pago se puede registrar.
    public static string? ValidarPago(
        string estadoFactura,
        decimal saldoPendiente,
        RegistrarPagoRequest pago,
        DateOnly fechaEmision,
        DateOnly hoy)
    {
        if (estadoFactura == EstadoAnulada)
            return "La factura está anulada y no admite pagos.";

        if (estadoFactura == EstadoPagada || saldoPendiente <= 0)
            return "Esta factura ya está pagada en su totalidad.";

        if (pago.Monto <= 0)
            return "El monto debe ser mayor a cero.";

        if (decimal.Round(pago.Monto, 2) != pago.Monto)
            return "El monto admite como máximo dos decimales.";

        if (pago.Monto > saldoPendiente)
            return $"El monto excede el saldo pendiente ({saldoPendiente.ToString("N2", CultureInfo.GetCultureInfo("es-CR"))} colones).";

        if (!MediosPago.Contains(pago.MedioPago?.Trim(), StringComparer.Ordinal))
            return $"Seleccione un medio de pago válido: {string.Join(", ", MediosPago)}.";

        var referencia = pago.Referencia?.Trim() ?? string.Empty;
        if (referencia.Length == 0)
            return "Indique la referencia o comprobante del pago.";

        if (referencia.Length > LargoMaximoReferencia)
            return $"La referencia admite como máximo {LargoMaximoReferencia} caracteres.";

        if (pago.Fecha is { } fecha && fecha > hoy)
            return "La fecha del pago no puede ser posterior a hoy.";

        // Un pago anterior a la factura dejaría el estado de cuenta con saldo negativo.
        if (pago.Fecha is { } fechaPago && fechaPago < fechaEmision)
            return $"La fecha del pago no puede ser anterior a la emisión de la factura ({fechaEmision:dd/MM/yyyy}).";

        return null;
    }

    public static string EstadoTrasPago(decimal saldoRestante) =>
        saldoRestante == 0 ? EstadoPagada : EstadoAbonada;
}

public sealed record LineaFactura(
    string Descripcion,
    decimal Cantidad,
    decimal PrecioUnitario,
    decimal PorcentajeImpuesto);

public sealed record LineaFacturaCalculada(
    string Descripcion,
    decimal Cantidad,
    decimal PrecioUnitario,
    decimal SubtotalLinea);

public sealed record TotalesFactura(
    decimal Subtotal,
    decimal Impuestos,
    decimal Total,
    IReadOnlyList<LineaFacturaCalculada> Lineas);
