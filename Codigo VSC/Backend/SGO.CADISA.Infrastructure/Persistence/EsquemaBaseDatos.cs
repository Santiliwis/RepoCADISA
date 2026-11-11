using Microsoft.Data.SqlClient;

namespace SGO.CADISA.Infrastructure.Persistence;

// Detecta cuando la base no tiene una tabla o columna que el código espera, es decir,
// cuando falta ejecutar los scripts de Codigo BD\2-Actualizaciones.
public static class EsquemaBaseDatos
{
    public const string MensajeDesactualizada =
        "La base de datos no está actualizada. Ejecute Codigo BD\\Actualizar-BaseDatos.ps1 y reinicie la API.";

    // 207: columna inexistente. 208: tabla o vista inexistente.
    private static readonly int[] ErroresDeEsquema = [207, 208];

    public static bool EstaDesactualizada(Exception? error)
    {
        for (var actual = error; actual is not null; actual = actual.InnerException)
        {
            if (actual is SqlException sql
                && sql.Errors.Cast<SqlError>().Any(e => ErroresDeEsquema.Contains(e.Number)))
            {
                return true;
            }
        }

        return false;
    }
}
