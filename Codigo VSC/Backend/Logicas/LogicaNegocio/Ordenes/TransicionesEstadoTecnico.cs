
using System;
using System.Collections.Generic;

namespace SGO.CADISA.Application.LogicaNegocio.Ordenes;

public static class TransicionesEstadoTecnico
{
    // Estados permitidos para el técnico.
    public const string Asignada = "Asignada";
    public const string EnProceso = "En proceso";
    public const string Finalizada = "Finalizada";
    public const string Reprogramada = "Reprogramada";

    // Obtener los estados a los que puede avanzar.
    public static List<string> ObtenerSiguientesEstadosPermitidos(
        string? estadoActual)
    {
        if (EsIgual(estadoActual, Asignada))
        {
            return new List<string>
            {
                EnProceso,
                Reprogramada
            };
        }

        if (EsIgual(estadoActual, EnProceso))
        {
            return new List<string>
            {
                Finalizada,
                Reprogramada
            };
        }

        // Una orden Finalizada o Reprogramada
        // no puede cambiarse desde la agenda del técnico.
        return new List<string>();
    }

    // Verificar si la transición solicitada es válida.
    public static bool EsTransicionPermitida(
        string? estadoActual,
        string? estadoSolicitado)
    {
        if (string.IsNullOrWhiteSpace(estadoSolicitado))
            return false;

        var permitidos =
            ObtenerSiguientesEstadosPermitidos(estadoActual);

        foreach (var estado in permitidos)
        {
            if (EsIgual(estado, estadoSolicitado))
                return true;
        }

        return false;
    }

    // Verificar si el cambio requiere justificación.
    public static bool RequiereMotivo(
        string? estadoSolicitado)
    {
        return EsIgual(estadoSolicitado, Reprogramada);
    }

    // Generar un mensaje claro para el técnico.
    public static string ObtenerMensajeTransicionInvalida(
        string? estadoActual,
        string? estadoSolicitado)
    {
        var permitidos =
            ObtenerSiguientesEstadosPermitidos(estadoActual);

        if (permitidos.Count == 0)
        {
            return $"La orden se encuentra en estado " +
                   $"'{estadoActual}'. No tiene transiciones " +
                   $"permitidas para el técnico.";
        }

        return $"No se permite cambiar de '{estadoActual}' " +
               $"a '{estadoSolicitado}'. " +
               $"Las transiciones permitidas son: " +
               string.Join(" o ", permitidos) + ".";
    }

    // Comparación sin distinguir mayúsculas/minúsculas.
    private static bool EsIgual(
        string? valor1,
        string? valor2)
    {
        return string.Equals(
            valor1?.Trim(),
            valor2?.Trim(),
            StringComparison.OrdinalIgnoreCase);
    }
}
