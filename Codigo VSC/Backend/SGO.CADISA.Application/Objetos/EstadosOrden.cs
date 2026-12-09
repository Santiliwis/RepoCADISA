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

    // Estados con los que una orden se puede facturar (RM-07-01).
    public static readonly string[] Facturables = ["Finalizada", "Terminada"];

    // Estados operativos aún abiertos (pendientes de concluir).
    public static readonly string[] Pendientes =
    [
        "Pendiente",
        "Asignada",
        "En Proceso",
        "En progreso",
        "Reprogramada",
    ];

    public static bool EsFacturable(string? estado) =>
        Facturables.Contains(estado?.Trim(), StringComparer.OrdinalIgnoreCase);

    public static bool EsPendiente(string? estado) =>
        !string.IsNullOrWhiteSpace(estado)
        && Pendientes.Contains(estado.Trim(), StringComparer.OrdinalIgnoreCase);

    public static bool EsFinal(string? estado) =>
        !string.IsNullOrWhiteSpace(estado)
        && Finales.Contains(
            estado.Trim(),
            StringComparer.OrdinalIgnoreCase);
}
