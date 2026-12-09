namespace SGO.CADISA.Application.Objetos;

// Costa Rica no usa horario de verano (UTC-6 todo el año).
// Evita desfases cuando el servidor corre en contenedores Linux con reloj UTC.
public static class RelojCostaRica
{
    private static readonly TimeSpan DesfaseCostaRica = TimeSpan.FromHours(-6);

    public static DateTime Ahora() => DateTime.UtcNow.Add(DesfaseCostaRica);

    public static DateTime Hoy() => Ahora().Date;

    public static DateOnly FechaHoy() => DateOnly.FromDateTime(Hoy());
}
