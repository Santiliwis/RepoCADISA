using System.Diagnostics;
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
    private static readonly TimeSpan TiempoLimite = TimeSpan.FromSeconds(30);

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
        var navegador = BuscarNavegador();
        if (navegador is null)
        {
            LogRespaldo(logger, "no se encontró Edge ni Chrome (configure Pdf:Navegador).", null);
            return respaldo.Generar(orden);
        }

        try
        {
            return Convertir(navegador, CrearHtml(orden));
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

    private string? BuscarNavegador()
    {
        var configurado = configuration["Pdf:Navegador"];
        if (!string.IsNullOrWhiteSpace(configurado))
            return File.Exists(configurado) ? configurado : null;

        string[] candidatos =
        [
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), @"Microsoft\Edge\Application\msedge.exe"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Microsoft\Edge\Application\msedge.exe"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Google\Chrome\Application\chrome.exe"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), @"Google\Chrome\Application\chrome.exe"),
            "/usr/bin/microsoft-edge",
            "/usr/bin/google-chrome",
            "/usr/bin/chromium",
        ];
        return candidatos.FirstOrDefault(File.Exists);
    }

    private static byte[] EsperarPdf(string ruta, DateTime limite)
    {
        long anterior = -1;
        while (DateTime.UtcNow < limite)
        {
            if (File.Exists(ruta))
            {
                var tamano = new FileInfo(ruta).Length;
                if (tamano > 0 && tamano == anterior)
                {
                    try
                    {
                        using var archivo = new FileStream(ruta, FileMode.Open, FileAccess.Read, FileShare.None);
                        var bytes = new byte[archivo.Length];
                        archivo.ReadExactly(bytes);
                        return bytes;
                    }
                    catch (IOException)
                    {
                        // Todavía lo está escribiendo.
                    }
                }
                anterior = tamano;
            }
            Thread.Sleep(200);
        }
        throw new TimeoutException("El navegador no generó el PDF a tiempo.");
    }

    private static byte[] Convertir(string navegador, string html)
    {
        // Carpeta propia por conversión: perfil temporal (no choca con un Edge abierto) y archivos.
        var carpeta = Path.Combine(Path.GetTempPath(), "cadisa-pdf-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(carpeta);
        try
        {
            var entrada = Path.Combine(carpeta, "orden.html");
            var salida = Path.Combine(carpeta, "orden.pdf");
            File.WriteAllText(entrada, html, new UTF8Encoding(false));

            var inicio = new ProcessStartInfo(navegador)
            {
                UseShellExecute = false,
                CreateNoWindow = true,
                RedirectStandardError = true,
                RedirectStandardOutput = true,
            };
            foreach (var argumento in new[]
            {
                "--headless=new",
                "--disable-gpu",
                "--no-first-run",
                "--no-default-browser-check",
                "--disable-extensions",
                "--no-pdf-header-footer",
                $"--user-data-dir={Path.Combine(carpeta, "perfil")}",
                $"--print-to-pdf={salida}",
                new Uri(entrada).AbsoluteUri,
            })
            {
                inicio.ArgumentList.Add(argumento);
            }

            using var proceso = Process.Start(inicio)
                ?? throw new InvalidOperationException("No se pudo iniciar el navegador.");
            // Se leen las salidas para que el proceso no se bloquee si escribe mucho.
            var salidaError = proceso.StandardError.ReadToEndAsync();
            var salidaNormal = proceso.StandardOutput.ReadToEndAsync();
            if (!proceso.WaitForExit(TiempoLimite))
            {
                proceso.Kill(entireProcessTree: true);
                throw new TimeoutException("El navegador no terminó el PDF a tiempo.");
            }
            Task.WaitAll(salidaError, salidaNormal);

            // El proceso principal del navegador puede terminar antes que el proceso que
            // escribe el archivo: se espera a que el PDF exista y deje de crecer.
            return EsperarPdf(salida, DateTime.UtcNow + TiempoLimite);
        }
        finally
        {
            try { Directory.Delete(carpeta, recursive: true); }
            catch (IOException) { /* El navegador puede tardar en soltar el perfil; queda en Temp. */ }
            catch (UnauthorizedAccessException) { }
        }
    }
}
