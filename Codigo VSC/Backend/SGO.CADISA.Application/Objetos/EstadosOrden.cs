
namespace SGO.CADISA.Application.Objetos;
public static class EstadosOrden
{
    // Arreglo (no lista) para que EF Core lo traduzca
    // a IN (...) dentro de una consulta.
    public static readonly string[] Finales =
    [
        "Finalizada", "Finalizado",
        "Terminada", "Terminado",
        "Completada", "Completado",
        "Cancelada", "Cancelado",
        "Anulada", "Anulado",
    ];
    public static bool EsFacturable(string? estado) =>
        string.Equals(
            estado?.Trim(),
            "Finalizada",
            StringComparison.OrdinalIgnoreCase)
        || string.Equals(
            estado?.Trim(),
            "Terminada",
            StringComparison.OrdinalIgnoreCase);

    public static bool EsFinal(string? estado) =>
        !string.IsNullOrWhiteSpace(estado)
        && Finales.Contains(
            estado.Trim(),
            StringComparer.OrdinalIgnoreCase);
}
