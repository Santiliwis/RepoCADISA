using MailKit.Net.Smtp;
using MailKit.Security;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using MimeKit;
using SGO.CADISA.Application.InterfazServicios;

namespace SGO.CADISA.Infrastructure.Servicios;

public sealed class SmtpEmailService(
    IConfiguration configuration,
    ILogger<SmtpEmailService> logger) : IEmailService
{
    private static readonly Action<ILogger, string, string, string, Exception?> LogCorreoSimulado =
        LoggerMessage.Define<string, string, string>(
            LogLevel.Warning,
            new EventId(1, nameof(SmtpEmailService)),
            "SMTP no configurado: el correo a {Destinatario} ({Asunto}) NO se envió. Ejecute Herramientas/configurar-correo.ps1. Cuerpo: {CuerpoHtml}");

    private static readonly Action<ILogger, Exception?> LogSmtpNoConfigurado =
        LoggerMessage.Define(
            LogLevel.Warning,
            new EventId(2, nameof(SmtpEmailService)),
            "SMTP no configurado: los correos de recuperación y activación NO se envían; el enlace queda en esta consola. Ejecute Herramientas/configurar-correo.ps1.");

    public static void AdvertirSiNoConfigurado(IConfiguration configuration, ILogger logger)
    {
        if (string.IsNullOrWhiteSpace(configuration["Smtp:Host"]))
            LogSmtpNoConfigurado(logger, null);
    }

    public async Task EnviarAsync(
        string destinatario,
        string asunto,
        string cuerpoHtml,
        CancellationToken cancellationToken = default)
    {
        var host = configuration["Smtp:Host"];
        var user = configuration["Smtp:User"];
        // Gmail y Outlook rechazan o reescriben un remitente distinto de la cuenta autenticada.
        var from = configuration["Smtp:From"];
        if (string.IsNullOrWhiteSpace(from) || from.EndsWith(".local", StringComparison.OrdinalIgnoreCase))
            from = string.IsNullOrWhiteSpace(user) ? "no-reply@cadisa.local" : user;

        if (string.IsNullOrWhiteSpace(host))
        {
            // Sin SMTP configurado (p. ej. desarrollo local): se registra el cuerpo (con el enlace) en el log en vez de enviar.
            LogCorreoSimulado(logger, destinatario, asunto, cuerpoHtml, null);
            return;
        }

        var port = int.TryParse(configuration["Smtp:Port"], out var parsedPort) ? parsedPort : 587;
        var enableSsl = !bool.TryParse(configuration["Smtp:EnableSsl"], out var parsedSsl) || parsedSsl;
        var password = configuration["Smtp:Password"]?.Replace(" ", string.Empty, StringComparison.Ordinal);

        var mensaje = new MimeMessage();
        mensaje.From.Add(MailboxAddress.Parse(from));
        mensaje.To.Add(MailboxAddress.Parse(destinatario));
        mensaje.Subject = asunto;
        var cuerpo = new BodyBuilder { HtmlBody = cuerpoHtml };
        // Logo incrustado (cid): se ve aunque el cliente de correo bloquee imágenes externas.
        if (RecursosMarca.Logo is { } logo
            && cuerpoHtml.Contains($"cid:{PlantillaCorreo.LogoCid}", StringComparison.Ordinal))
        {
            var imagen = cuerpo.LinkedResources.Add("cadisa-logo.png", logo, new ContentType("image", "png"));
            imagen.ContentId = PlantillaCorreo.LogoCid;
        }
        mensaje.Body = cuerpo.ToMessageBody();

        // Sin límite, una configuración errónea deja la pantalla en "Enviando…" hasta dos minutos.
        // La revocación del certificado se consulta en línea y falla en redes que bloquean ese servicio
        // (antivirus, proxy o red universitaria). Se sigue validando la cadena y el nombre del servidor.
        using var client = new SmtpClient { Timeout = 15000, CheckCertificateRevocation = false };
        var socketOptions = enableSsl ? SecureSocketOptions.StartTls : SecureSocketOptions.None;
        await client.ConnectAsync(host, port, socketOptions, cancellationToken);
        if (!string.IsNullOrWhiteSpace(user))
            await client.AuthenticateAsync(user, password ?? string.Empty, cancellationToken);
        await client.SendAsync(mensaje, cancellationToken);
        await client.DisconnectAsync(true, cancellationToken);
    }
}

