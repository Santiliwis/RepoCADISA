using System.Globalization;
using System.Text.RegularExpressions;

namespace SGO.CADISA.Application.Agenda;

public static partial class DisponibilidadTecnicosCalculator
{
    [GeneratedRegex(
        @"(?<valor>\d+(?:[.,]\d+)?)\s*(?<unidad>minutos?|mins?|m|horas?|hrs?|h)\b",
        RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex DuracionRegex();

    public static bool TryParseDuracionMinutos(string? tiempoEstimado, out decimal minutos)
    {
        minutos = 0;
        if (string.IsNullOrWhiteSpace(tiempoEstimado))
        {
            return false;
        }

        var coincidencias = DuracionRegex().Matches(tiempoEstimado);
        if (coincidencias.Count == 0)
        {
            return false;
        }

        foreach (Match coincidencia in coincidencias)
        {
            if (!decimal.TryParse(
                coincidencia.Groups["valor"].Value.Replace(',', '.'),
                NumberStyles.AllowDecimalPoint,
                CultureInfo.InvariantCulture,
                out var valor)
                || valor <= 0)
            {
                minutos = 0;
                return false;
            }

            var unidad = coincidencia.Groups["unidad"].Value;
            minutos += unidad.StartsWith("h", StringComparison.OrdinalIgnoreCase)
                ? valor * 60
                : valor;
            if (minutos > 10080)
            {
                minutos = 0;
                return false;
            }
        }

        return true;
    }

    public const int MinutosExtraEntreServicios = 15;

    /// <summary>
    /// Suma el tiempo estimado de cada servicio por su cantidad y agrega
    /// 15 minutos entre un servicio y el siguiente. Devuelve null si algún
    /// servicio no tiene un tiempo estimado interpretable.
    /// </summary>
    public static TimeSpan? CalcularDuracionOrden(
        IReadOnlyCollection<(string? TiempoEstimado, decimal Cantidad)> servicios)
    {
        if (servicios.Count == 0)
        {
            return null;
        }

        decimal minutos = 0;
        foreach (var (tiempoEstimado, cantidad) in servicios)
        {
            if (cantidad <= 0
                || !TryParseDuracionMinutos(tiempoEstimado, out var minutosServicio))
            {
                return null;
            }

            minutos += minutosServicio * cantidad;
        }

        minutos += MinutosExtraEntreServicios * (servicios.Count - 1);
        return minutos > 10080m
            ? null
            : TimeSpan.FromMinutes((double)decimal.Ceiling(minutos));
    }

    public static bool SeSuperponen(
        DateTime inicioOcupacion,
        TimeSpan duracion,
        DateTime inicioConsulta,
        DateTime finConsulta) =>
        duracion > TimeSpan.Zero
        && inicioOcupacion < finConsulta
        && inicioOcupacion + duracion > inicioConsulta;
}
