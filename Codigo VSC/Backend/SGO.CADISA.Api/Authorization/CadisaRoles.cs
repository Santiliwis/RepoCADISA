namespace SGO.CADISA.Api.Authorization;

public static class CadisaRoles
{
    public const string Administrador = "Administrador";
    public const string Operaciones   = "Operaciones";
    public const string Tecnico       = "Técnico";
    public const string Gerente       = "Gerente";
    public const string Facturacion   = "Facturación";

    public static readonly string[] All =
    [
        Administrador, Operaciones, Tecnico, Gerente, Facturacion
    ];
}
