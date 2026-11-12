using System.Globalization;
using System.Text;
using Microsoft.Extensions.Configuration;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Servicios;

// PDF de la factura interna a partir de Recursos/PlantillaFactura.html, con el mismo
// diseño de marca que el PDF de órdenes.
public sealed class HtmlFacturaPdfGenerator(IConfiguration configuration) : IFacturaPdfGenerator
{
    private static readonly CultureInfo Cultura = new("es-CR");

    private static readonly Lazy<string> Plantilla = new(() =>
    {
        using var recurso = typeof(HtmlFacturaPdfGenerator).Assembly
            .GetManifestResourceStream("SGO.CADISA.Infrastructure.PlantillaFactura.html")
            ?? throw new InvalidOperationException("Falta el recurso PlantillaFactura.html.");
        using var lector = new StreamReader(recurso, Encoding.UTF8);
        return lector.ReadToEnd();
    });

    public byte[] Generar(FacturaDetalleDto factura)
    {
        var navegador = ConversorHtmlPdf.BuscarNavegador(configuration)
            ?? throw new InvalidOperationException("No se encontró Edge ni Chrome para generar el PDF.");

        return ConversorHtmlPdf.Convertir(navegador, CrearHtml(factura));
    }

    public static string CrearHtml(FacturaDetalleDto factura)
    {
        static string E(string? texto) => (texto ?? string.Empty)
            .Replace("&", "&amp;", StringComparison.Ordinal)
            .Replace("<", "&lt;", StringComparison.Ordinal)
            .Replace(">", "&gt;", StringComparison.Ordinal)
            .Replace("\"", "&quot;", StringComparison.Ordinal)
            .Replace("'", "&#39;", StringComparison.Ordinal);
        static string Moneda(decimal v) => v.ToString("C2", Cultura);
        static string Dia(DateTime utc) =>
            ReglasFacturacion.FechaLocal(utc).ToString("dd/MM/yyyy", Cultura);

        var filas = new StringBuilder();
        foreach (var linea in factura.Detalles)
        {
            filas.Append("      <tr>")
                .Append("<td>").Append(E(linea.Descripcion)).Append("</td>")
                .Append("<td class=\"num\">").Append(linea.Cantidad.ToString("0.##", Cultura)).Append("</td>")
                .Append("<td class=\"num\">").Append(Moneda(linea.PrecioUnitario)).Append("</td>")
                .Append("<td class=\"num\">").Append(Moneda(linea.SubtotalLinea)).Append("</td>")
                .AppendLine("</tr>");
        }

        var pagos = new StringBuilder("  <section class=\"pagos\"><h2>Pagos y abonos</h2>");
        if (factura.Pagos.Count == 0)
        {
            pagos.Append("<p class=\"gris\">Todavía no hay pagos registrados.</p>");
        }
        else
        {
            pagos.Append("<table><thead><tr><th>Fecha</th><th>Medio</th><th>Referencia</th><th class=\"num\">Monto</th></tr></thead><tbody>");
            foreach (var pago in factura.Pagos)
            {
                pagos.Append("<tr>")
                    .Append("<td>").Append(Dia(pago.Fecha)).Append("</td>")
                    .Append("<td>").Append(E(pago.MedioPago)).Append("</td>")
                    .Append("<td>").Append(E(pago.Referencia)).Append("</td>")
                    .Append("<td class=\"num\">").Append(Moneda(pago.Monto)).Append("</td>")
                    .Append("</tr>");
            }
            pagos.Append("</tbody></table>");
        }
        pagos.Append("</section>");

        var logo = RecursosMarca.Logo is { } bytes
            ? "data:image/png;base64," + Convert.ToBase64String(bytes)
            : string.Empty;

        return Plantilla.Value
            .Replace("{{LOGO}}", logo, StringComparison.Ordinal)
            .Replace("{{NUMERO}}", E(factura.NumeroFactura), StringComparison.Ordinal)
            .Replace("{{ESTADO}}", E(factura.Estado), StringComparison.Ordinal)
            .Replace("{{CLIENTE}}", E(factura.ClienteNombre), StringComparison.Ordinal)
            .Replace("{{IDENTIFICACION}}", E(factura.ClienteIdentificacion), StringComparison.Ordinal)
            .Replace("{{ORDEN}}", E(factura.NumeroOrden), StringComparison.Ordinal)
            .Replace("{{EMISION}}", Dia(factura.FechaEmision), StringComparison.Ordinal)
            .Replace("{{VENCIMIENTO}}", factura.FechaVencimiento is { } v ? Dia(v) : "—", StringComparison.Ordinal)
            .Replace("{{FILAS}}", filas.ToString(), StringComparison.Ordinal)
            .Replace("{{SUBTOTAL}}", E(Moneda(factura.Subtotal)), StringComparison.Ordinal)
            .Replace("{{IMPUESTOS}}", E(Moneda(factura.Impuestos)), StringComparison.Ordinal)
            .Replace("{{TOTAL}}", E(Moneda(factura.Total)), StringComparison.Ordinal)
            .Replace("{{ABONADO}}", E(Moneda(factura.Abonado)), StringComparison.Ordinal)
            .Replace("{{SALDO}}", E(Moneda(factura.SaldoPendiente)), StringComparison.Ordinal)
            .Replace("{{PAGOS}}", pagos.ToString(), StringComparison.Ordinal)
            .Replace("{{GENERADO}}", E(DateTimeOffset.UtcNow.ToOffset(ReglasFacturacion.DesfaseCostaRica)
                .ToString("dd/MM/yyyy HH:mm", Cultura)), StringComparison.Ordinal);
    }
}
