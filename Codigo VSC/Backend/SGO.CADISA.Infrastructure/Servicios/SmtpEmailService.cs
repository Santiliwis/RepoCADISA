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
            LogLevel.Information,
            new EventId(1, nameof(SmtpEmailService)),
            "Correo simulado a {Destinatario} - {Asunto} (SMTP no configurado). Cuerpo: {CuerpoHtml}");

    public async Task EnviarAsync(
        string destinatario,
        string asunto,
        string cuerpoHtml,
        CancellationToken cancellationToken = default)
    {
        var host = configuration["Smtp:Host"];
        var from = configuration["Smtp:From"] ?? "no-reply@cadisa.local";

        if (string.IsNullOrWhiteSpace(host))
        {
            // Sin SMTP configurado (p. ej. desarrollo local): se registra el cuerpo (con el enlace) en el log en vez de enviar.
            LogCorreoSimulado(logger, destinatario, asunto, cuerpoHtml, null);
            return;
        }

        var port = int.TryParse(configuration["Smtp:Port"], out var parsedPort) ? parsedPort : 587;
        var enableSsl = !bool.TryParse(configuration["Smtp:EnableSsl"], out var parsedSsl) || parsedSsl;
        var user = configuration["Smtp:User"];
        var password = configuration["Smtp:Password"]?.Replace(" ", string.Empty, StringComparison.Ordinal);

        var mensaje = new MimeMessage();
        mensaje.From.Add(MailboxAddress.Parse(from));
        mensaje.To.Add(MailboxAddress.Parse(destinatario));
        mensaje.Subject = asunto;
        mensaje.Body = new TextPart("html") { Text = cuerpoHtml };

        using var client = new SmtpClient();
        var socketOptions = enableSsl ? SecureSocketOptions.StartTls : SecureSocketOptions.None;
        await client.ConnectAsync(host, port, socketOptions, cancellationToken);
        if (!string.IsNullOrWhiteSpace(user))
            await client.AuthenticateAsync(user, password ?? string.Empty, cancellationToken);
        await client.SendAsync(mensaje, cancellationToken);
        await client.DisconnectAsync(true, cancellationToken);
    }
}

