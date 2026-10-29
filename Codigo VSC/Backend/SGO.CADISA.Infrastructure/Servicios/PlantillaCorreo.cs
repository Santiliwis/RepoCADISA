using System.Net;

namespace SGO.CADISA.Infrastructure.Servicios;

// HTML de los correos con la imagen de CADISA. Usa tablas y estilos en línea porque
// Gmail y Outlook ignoran las hojas de estilo y el diseño con flex o grid.
public static class PlantillaCorreo
{
    // SmtpEmailService adjunta el logo como imagen incrustada cuando el cuerpo usa este identificador.
    public const string LogoCid = "cadisa-logo";

    public static string Crear(
        string titulo,
        string nombre,
        string mensaje,
        string textoBoton,
        string enlace,
        string codigo,
        string vigencia,
        string notaFinal)
    {
        var e = (string texto) => WebUtility.HtmlEncode(texto);
        var saludo = string.IsNullOrWhiteSpace(nombre) ? "Hola:" : $"Hola, {e(nombre.Trim())}:";

        return $"""
<!doctype html>
<html lang="es">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>{e(titulo)}</title></head>
<body style="margin:0;padding:0;background:{RecursosMarca.Fondo};font-family:Calibri,'Segoe UI',Arial,sans-serif;color:{RecursosMarca.Tinta};">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:{RecursosMarca.Fondo};padding:24px 12px;">
<tr><td align="center">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:560px;background:#ffffff;border:1px solid {RecursosMarca.Linea};border-radius:10px;overflow:hidden;">
    <tr><td style="padding:24px 32px 18px;" align="left">
      <img src="cid:{LogoCid}" width="150" alt="CADISA, Calidad y Distinción" style="display:block;border:0;width:150px;max-width:100%;height:auto;">
    </td></tr>
    <tr><td style="font-size:0;line-height:0;">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0"><tr>
        <td width="60%" height="4" style="background:{RecursosMarca.Azul};height:4px;"></td>
        <td width="30%" height="4" style="background:{RecursosMarca.Verde};height:4px;"></td>
        <td width="10%" height="4" style="background:{RecursosMarca.Dorado};height:4px;"></td>
      </tr></table>
    </td></tr>
    <tr><td style="padding:28px 32px 8px;">
      <h1 style="margin:0 0 16px;font-size:22px;line-height:1.3;color:{RecursosMarca.Azul};">{e(titulo)}</h1>
      <p style="margin:0 0 12px;font-size:15px;line-height:1.55;">{saludo}</p>
      <p style="margin:0 0 24px;font-size:15px;line-height:1.55;">{e(mensaje)}</p>
      <table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 24px;"><tr>
        <td style="border-radius:6px;background:{RecursosMarca.Verde};">
          <a href="{e(enlace)}" style="display:inline-block;padding:13px 26px;font-size:15px;font-weight:bold;color:#ffffff;text-decoration:none;border-radius:6px;">{e(textoBoton)}</a>
        </td>
      </tr></table>
      <p style="margin:0 0 6px;font-size:13px;color:{RecursosMarca.Gris};">Si el botón no funciona, ingrese este código en la pantalla correspondiente:</p>
      <p style="margin:0 0 20px;padding:10px 12px;background:{RecursosMarca.Fondo};border-left:3px solid {RecursosMarca.Azul};font-family:Consolas,'Courier New',monospace;font-size:13px;word-break:break-all;">{e(codigo)}</p>
      <p style="margin:0 0 8px;font-size:13px;color:{RecursosMarca.Gris};">{e(vigencia)}</p>
      <p style="margin:0 0 24px;font-size:13px;color:{RecursosMarca.Gris};">{e(notaFinal)}</p>
    </td></tr>
    <tr><td style="padding:16px 32px;background:{RecursosMarca.Fondo};border-top:1px solid {RecursosMarca.Linea};font-size:12px;color:{RecursosMarca.Gris};">
      <strong style="color:{RecursosMarca.Verde};">Grupo Empresarial CADISA</strong> · Calidad y Distinción<br>
      Este es un mensaje automático del Sistema de Gestión Operativa; por favor no lo responda.
    </td></tr>
  </table>
</td></tr>
</table>
</body>
</html>
""";
    }
}
