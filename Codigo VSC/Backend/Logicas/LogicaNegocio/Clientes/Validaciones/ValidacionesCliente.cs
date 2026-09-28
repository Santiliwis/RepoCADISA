using System.Net.Mail;

namespace SGO.CADISA.Application.LogicaNegocio.Clientes.Validaciones;

/// <summary>
/// Reglas de validación de datos del cliente (RQNF-015).
/// Se aplican antes de persistir tanto en registro como en actualización.
/// </summary>
public static class ValidacionesCliente
{
    public const int LongitudMaxNombre = 100;
    public const int LongitudMaxApellido = 100;
    public const int LongitudMaxRazonSocial = 200;
    public const int LongitudMaxDireccion = 300;
    public const int LongitudMaxCorreo = 254;
    public const int LongitudCedulaFisica = 9;
    public const int LongitudCedulaJuridica = 10;
    public const int LongitudTelefono = 8;

    public static bool EsCedulaFisicaValida(string? cedula)
        => SoloDigitos(cedula).Length == LongitudCedulaFisica;

    public static bool EsCedulaJuridicaValida(string? cedula)
        => SoloDigitos(cedula).Length == LongitudCedulaJuridica;

    public static bool EsTelefonoValido(string? telefono)
        => SoloDigitos(telefono).Length == LongitudTelefono;

    public static bool EsCorreoValido(string? correo)
    {
        if (string.IsNullOrWhiteSpace(correo)) return false;
        if (correo.Length > LongitudMaxCorreo) return false;
        if (!MailAddress.TryCreate(correo, out var dir)) return false;
        if (!string.Equals(dir.Address, correo, StringComparison.OrdinalIgnoreCase)) return false;

        // El dominio debe contener al menos un punto (TLD obligatorio).
        var host = dir.Host;
        if (string.IsNullOrEmpty(host)) return false;
        if (!host.Contains('.')) return false;

        // El TLD debe tener al menos 2 caracteres.
        var tldIndex = host.LastIndexOf('.');
        if (tldIndex < 0 || host.Length - tldIndex - 1 < 2) return false;

        return true;
    }

    public static bool EsTextoObligatorioValido(string? valor, int longitudMax)
        => !string.IsNullOrWhiteSpace(valor) && valor.Trim().Length <= longitudMax;

    public static bool EsTextoOpcionalValido(string? valor, int longitudMax)
        => string.IsNullOrEmpty(valor) || valor.Trim().Length <= longitudMax;

    private static string SoloDigitos(string? valor)
        => new((valor ?? string.Empty).Where(char.IsDigit).ToArray());
}

/// <summary>
/// Reglas de validación para cuentas de usuario (RQNF-015).
/// Cubre nombre, correo, rol, contraseña y token de activación.
/// </summary>
public static class ValidacionesUsuario
{
    public const int LongitudMaxNombre = 150;
    public const int LongitudMinPassword = 12;
    public const int LongitudToken = 64;

    public static bool EsNombreValido(string? nombre)
        => !string.IsNullOrWhiteSpace(nombre)
           && nombre.Trim().Length <= LongitudMaxNombre;

    public static bool EsCorreoValido(string? correo)
        => ValidacionesCliente.EsCorreoValido(correo);

    public static bool EsRolValido(string? rol, string[] rolesPermitidos)
        => !string.IsNullOrWhiteSpace(rol) && rolesPermitidos.Contains(rol);

    public static bool EsPasswordValido(string? password)
        => password is { Length: >= LongitudMinPassword }
           && password.Any(char.IsUpper)
           && password.Any(char.IsLower)
           && password.Any(char.IsDigit);

    public static bool EsTokenValido(string? token)
        => !string.IsNullOrEmpty(token)
           && token.Length == LongitudToken
           && token.All(c => Uri.IsHexDigit(c));
}
