using System.Diagnostics;
using System.Text;
using Microsoft.Extensions.Configuration;

namespace SGO.CADISA.Infrastructure.Servicios;

// Convierte una página HTML en PDF con Edge o Chrome sin ventana. La usan el PDF de
// órdenes y el de facturas, para que el diseño de ambos se edite como HTML y CSS.
public static class ConversorHtmlPdf
{
    private static readonly TimeSpan TiempoLimite = TimeSpan.FromSeconds(30);

    public static string? BuscarNavegador(IConfiguration configuration)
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

    public static byte[] Convertir(string navegador, string html)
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

            // En el contenedor de despliegue (Docker) Chromium no puede crear su sandbox sin
            // privilegios extra y /dev/shm es pequeño. Solo abre el HTML que genera el sistema.
            if (Environment.GetEnvironmentVariable("DOTNET_RUNNING_IN_CONTAINER") == "true")
            {
                inicio.ArgumentList.Insert(0, "--no-sandbox");
                inicio.ArgumentList.Insert(1, "--disable-dev-shm-usage");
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
