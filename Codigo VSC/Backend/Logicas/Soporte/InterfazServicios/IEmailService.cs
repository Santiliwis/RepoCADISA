namespace SGO.CADISA.Application.InterfazServicios;

public interface IEmailService
{
    Task EnviarAsync(
        string destinatario,
        string asunto,
        string cuerpoHtml,
        CancellationToken cancellationToken = default);
}
