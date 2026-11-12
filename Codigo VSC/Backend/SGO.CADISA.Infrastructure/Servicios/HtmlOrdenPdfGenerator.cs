using System.Globalization;
using System.Text;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Servicios;

// PDF de la orden a partir de una plantilla HTML (Recursos/PlantillaOrden.html), convertida
// con Edge o Chrome en modo sin ventana. El diseño se cambia editando HTML y CSS. Si no hay
// navegador o la conversión falla, se usa QuestPdfOrdenGenerator para no dejar sin PDF.
public sealed class HtmlOrdenPdfGenerator(
    QuestPdfOrdenGenerator respaldo,
    IConfiguration configuration,
    ILogger<HtmlOrdenPdfGenerator> logger) : IOrdenPdfGenerator
{
    private static readonly CultureInfo Cultura = new("es-CR");
    private static readonly TimeSpan HoraCostaRica = TimeSpan.FromHours(-6);

    private static readonly Action<ILogger, string, Exception?> LogRespaldo =
        LoggerMessage.Define<string>(
            LogLevel.Warning,
            new EventId(1, nameof(HtmlOrdenPdfGenerator)),
            "PDF de orden con el generador de respaldo: {Motivo}");

    private static readonly Lazy<string> Plantilla = new(() =>
    {
        using var recurso = typeof(HtmlOrdenPdfGenerator).Assembly
            .GetManifestResourceStream("SGO.CADISA.Infrastructure.PlantillaOrden.html")
            ?? throw new InvalidOperationException("Falta el recurso PlantillaOrden.html.");
        using var lector = new StreamReader(recurso, Encoding.UTF8);
        return lector.ReadToEnd();
    });

    public byte[] Generar(OrdenExportacionDto orden)
    {
        var navegador = ConversorHtmlPdf.BuscarNavegador(configuration);
        if (navegador is null)
        {
            LogRespaldo(logger, "no se encontró Edge ni Chrome (configure Pdf:Navegador).", null);
            return respaldo.Generar(orden);
        }

        try
        {
            return ConversorHtmlPdf.Convertir(navegador, CrearHtml(orden));
        }
        catch (Exception ex) when (ex is IOException or InvalidOperationException or System.ComponentModel.Win32Exception or TimeoutException)
        {
            LogRespaldo(logger, ex.Message, ex);
            return respaldo.Generar(orden);
        }
    }

    public static string CrearHtml(OrdenExportacionDto orden)
    {
        // Solo se escapan los caracteres especiales de HTML; las tildes quedan legibles.
        static string E(string? texto) => (texto ?? string.Empty)
            .Replace("&", "&amp;", StringComparison.Ordinal)
            .Replace("<", "&lt;", StringComparison.Ordinal)
            .Replace(">", "&gt;", StringComparison.Ordinal)
            .Replace("\"", "&quot;", StringComparison.Ordinal)
            .Replace("'", "&#39;", StringComparison.Ordinal);
        static string Moneda(decimal v) => v.ToString("C2", Cultura);

        var filas = new StringBuilder();
        foreach (var s in orden.Servicios)
        {
            filas.Append("      <tr>")
                .Append("<td>").Append(E(s.Codigo)).Append("</td>")
                .Append("<td>").Append(E(s.Nombre)).Append("</td>")
                .Append("<td class=\"num\">").Append(s.Cantidad.ToString("0.##", Cultura)).Append("</td>")
                .Append("<td class=\"num\">").Append(Moneda(s.PrecioUnitario)).Append("</td>")
                .Append("<td class=\"num\">").Append(s.Impuesto.ToString("0.##", Cultura)).Append(" %</td>")
                .Append("<td class=\"num\">").Append(Moneda(s.Total)).Append("</td>")
                .AppendLine("</tr>");
        }

        var observaciones = string.IsNullOrWhiteSpace(orden.Observaciones)
            ? string.Empty
            : $"  <section class=\"observaciones\"><h2>Observaciones</h2><p>{E(orden.Observaciones)}</p></section>";

        var logo = RecursosMarca.Logo is { } bytes
            ? "data:image/png;base64," + Convert.ToBase64String(bytes)
            : string.Empty;

        return Plantilla.Value
            .Replace("{{LOGO}}", logo, StringComparison.Ordinal)
            .Replace("{{NUMERO}}", E(orden.Numero), StringComparison.Ordinal)
            .Replace("{{ESTADO}}", E(orden.Estado), StringComparison.Ordinal)
            .Replace("{{CLIENTE}}", E(orden.ClienteNombre), StringComparison.Ordinal)
            .Replace("{{IDENTIFICACION}}", E(orden.ClienteIdentificacion), StringComparison.Ordinal)
            .Replace("{{DIRECCION}}", E(orden.Direccion), StringComparison.Ordinal)
            .Replace("{{FECHA}}", E(orden.FechaCreacion.ToString("dd/MM/yyyy · HH:mm", Cultura)), StringComparison.Ordinal)
            .Replace("{{TECNICO}}", E(string.IsNullOrWhiteSpace(orden.Tecnico) ? "Sin asignar" : orden.Tecnico), StringComparison.Ordinal)
            .Replace("{{FILAS_SERVICIOS}}", filas.ToString(), StringComparison.Ordinal)
            .Replace("{{TOTAL}}", E(Moneda(orden.Servicios.Sum(s => s.Total))), StringComparison.Ordinal)
            .Replace("{{OBSERVACIONES}}", observaciones, StringComparison.Ordinal)
            .Replace("{{GENERADO}}", E(DateTimeOffset.UtcNow.ToOffset(HoraCostaRica).ToString("dd/MM/yyyy HH:mm", Cultura)), StringComparison.Ordinal);
    }
}
