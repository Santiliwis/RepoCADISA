namespace SGO.CADISA.Application.Objetos;

/// <summary>
/// Regla única para saber si una orden ya está cerrada (Codigo BD/2-Actualizaciones/06_EstadosOrdenes.sql).
/// La usan la agenda y la asignación de técnicos.
/// </summary>
public static class EstadosOrden
{
    // Arreglo (no lista) para que EF Core lo traduzca a IN (...) dentro de una consulta.
    public static readonly string[] Finales =
    [
        "Finalizada", "Finalizado",
        "Terminada", "Terminado",
        "Completada", "Completado",
        "Cancelada", "Cancelado",
        "Anulada", "Anulado",
    ];

    public static bool EsFinal(string? estado) =>
        !string.IsNullOrWhiteSpace(estado)
        && Finales.Contains(estado.Trim(), StringComparer.OrdinalIgnoreCase);
}
