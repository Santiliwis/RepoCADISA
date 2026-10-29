namespace SGO.CADISA.Infrastructure.Servicios;

// Logo y colores del libro de marca, compartidos por el PDF de órdenes y los correos.
public static class RecursosMarca
{
    public const string Azul = "#2d6bb4";
    public const string Verde = "#638300";
    public const string Dorado = "#bcb131";
    public const string Tinta = "#2d3233";
    public const string Gris = "#647071";
    public const string Linea = "#d9dedb";
    public const string Fondo = "#f4f6f2";

    private static readonly Lazy<byte[]?> LogoPng = new(() =>
    {
        using var recurso = typeof(RecursosMarca).Assembly
            .GetManifestResourceStream("SGO.CADISA.Infrastructure.cadisa-logo.png");
        if (recurso is null) return null;
        using var memoria = new MemoryStream();
        recurso.CopyTo(memoria);
        return memoria.ToArray();
    });

    public static byte[]? Logo => LogoPng.Value;
}
