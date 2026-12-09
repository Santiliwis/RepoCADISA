namespace SGO.CADISA.Application.Objetos;

// Feriados oficiales de Costa Rica (Código de Trabajo, art. 148) para validación en servidor.
public static class FeriadosCostaRica
{
    public static string? ObtenerFeriado(DateOnly fecha)
    {
        var fijo = (fecha.Month, fecha.Day) switch
        {
            (1, 1) => "Año Nuevo",
            (4, 11) => "Día de Juan Santamaría",
            (5, 1) => "Día Internacional del Trabajo",
            (7, 25) => "Anexión del Partido de Nicoya",
            (8, 2) => "Día de la Virgen de los Ángeles",
            (8, 15) => "Día de la Madre",
            (8, 31) => "Día de la Persona Negra y la Cultura Afrocostarricense",
            (9, 15) => "Día de la Independencia",
            (12, 1) => "Día de la Abolición del Ejército",
            (12, 25) => "Navidad",
            _ => null,
        };

        if (fijo is not null)
            return fijo;

        var pascua = CalcularDomingoPascua(fecha.Year);
        if (fecha == pascua.AddDays(-3))
            return "Jueves Santo";
        if (fecha == pascua.AddDays(-2))
            return "Viernes Santo";

        return null;
    }

    public static bool EsFeriado(DateOnly fecha) => ObtenerFeriado(fecha) is not null;

    // Algoritmo gregoriano anónimo para determinar el Domingo de Pascua.
    private static DateOnly CalcularDomingoPascua(int anio)
    {
        var a = anio % 19;
        var b = anio / 100;
        var c = anio % 100;
        var d = b / 4;
        var e = b % 4;
        var f = (b + 8) / 25;
        var g = (b - f + 1) / 3;
        var h = ((19 * a) + b - d - g + 15) % 30;
        var i = c / 4;
        var k = c % 4;
        var l = (32 + (2 * e) + (2 * i) - h - k) % 7;
        var m = (a + (11 * h) + (22 * l)) / 451;
        var mes = (h + l - (7 * m) + 114) / 31;
        var dia = ((h + l - (7 * m) + 114) % 31) + 1;
        return new DateOnly(anio, mes, dia);
    }
}
