namespace SGO.CADISA.Application.Objetos;

// RM-10-02: activar o desactivar usuarios, clientes y técnicos sin borrar su historial.
public enum TipoRegistro
{
    Usuario,
    Cliente,
    Tecnico,
}

public sealed record CambiarEstadoRegistroRequest(bool Activo, string? Motivo);

public enum ResultadoEstadoRegistro
{
    Correcto,
    Invalido,
    NoExiste,
    Conflicto,
}

public sealed record CambioEstadoRegistroResponse(ResultadoEstadoRegistro Resultado, string Mensaje)
{
    public static CambioEstadoRegistroResponse Correcto(string mensaje) => new(ResultadoEstadoRegistro.Correcto, mensaje);
    public static CambioEstadoRegistroResponse Invalido(string mensaje) => new(ResultadoEstadoRegistro.Invalido, mensaje);
    public static CambioEstadoRegistroResponse NoExiste(string mensaje) => new(ResultadoEstadoRegistro.NoExiste, mensaje);
    public static CambioEstadoRegistroResponse Conflicto(string mensaje) => new(ResultadoEstadoRegistro.Conflicto, mensaje);
}

public static class ReglasEstadoRegistro
{
    public const int LargoMinimoMotivo = 5;

    // La bitácora guarda el detalle en 200 caracteres; el resto del texto ocupa unos 30.
    public const int LargoMaximoMotivo = 150;

    public static TipoRegistro? Tipo(string? texto) => texto?.Trim().ToLowerInvariant() switch
    {
        "usuario" or "usuarios" => TipoRegistro.Usuario,
        "cliente" or "clientes" => TipoRegistro.Cliente,
        "tecnico" or "tecnicos" or "técnico" or "técnicos" => TipoRegistro.Tecnico,
        _ => null,
    };

    // Categoría de la tabla Estado que usa cada tipo de registro.
    public static string Categoria(TipoRegistro tipo) => tipo switch
    {
        TipoRegistro.Usuario => "Acceso",
        TipoRegistro.Cliente => "Cliente",
        _ => "Empleados",
    };

    public static string Nombre(TipoRegistro tipo) => tipo switch
    {
        TipoRegistro.Usuario => "usuario",
        TipoRegistro.Cliente => "cliente",
        _ => "técnico",
    };

    // Devuelve el mensaje de error, o null si el cambio se puede intentar.
    public static string? Validar(TipoRegistro tipo, int id, CambiarEstadoRegistroRequest request, int actorUsuarioId)
    {
        if (id <= 0)
            return "El registro indicado no es válido.";

        // RM-10-02, escenario 3: la administración no puede quedarse sin acceso.
        if (tipo == TipoRegistro.Usuario && id == actorUsuarioId && !request.Activo)
            return "No puede desactivar su propia cuenta mientras tiene la sesión abierta.";

        var motivo = request.Motivo?.Trim() ?? string.Empty;

        if (!request.Activo && motivo.Length < LargoMinimoMotivo)
            return $"Indique el motivo de la desactivación (al menos {LargoMinimoMotivo} caracteres).";

        if (motivo.Length > LargoMaximoMotivo)
            return $"El motivo admite como máximo {LargoMaximoMotivo} caracteres.";

        return null;
    }

    public static string Detalle(TipoRegistro tipo, int id, string? motivo)
    {
        var texto = $"Tipo={tipo};Id={id}";
        var limpio = motivo?.Trim();
        return string.IsNullOrEmpty(limpio) ? texto : $"{texto};Motivo={limpio}";
    }
}
