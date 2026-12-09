using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

// RQNF-013: acceso a datos para consultar la bitácora de auditoría con usuario, fecha, entidad, operación y valores relevantes.
public sealed class BitacoraAuditoriaAD(CadisaDbContext dbContext) : IBitacoraAuditoriaAD
{
    public async Task<BitacoraAuditoriaResponse> ConsultarAsync(
        FiltroBitacoraAuditoria filtro,
        CancellationToken cancellationToken = default)
    {
        var limite = Math.Clamp(
            filtro.Limite,
            ReglasBitacoraAuditoria.LimiteMinimo,
            ReglasBitacoraAuditoria.LimiteMaximo);

        var consulta =
            from bitacora in dbContext.SecurityAudits.AsNoTracking()
            join actor in dbContext.Users.AsNoTracking()
                on bitacora.ActorUserId equals (int?)actor.Id into actores
            from actor in actores.DefaultIfEmpty()
            join afectado in dbContext.Users.AsNoTracking()
                on bitacora.UserId equals (int?)afectado.Id into afectados
            from afectado in afectados.DefaultIfEmpty()
            orderby bitacora.AtUtc descending, bitacora.Id descending
            select new
            {
                bitacora.Id,
                bitacora.AtUtc,
                bitacora.ActorUserId,
                ActorNombre = actor != null ? actor.Name : null,
                ActorCorreo = actor != null ? actor.Email : null,
                bitacora.UserId,
                AfectadoNombre = afectado != null ? afectado.Name : null,
                AfectadoCorreo = afectado != null ? afectado.Email : null,
                bitacora.AttemptedEmail,
                bitacora.Event,
                bitacora.Detail,
            };

        if (!string.IsNullOrWhiteSpace(filtro.Evento))
        {
            var evento = filtro.Evento.Trim();
            consulta = consulta.Where(item => item.Event == evento);
        }

        var categoriaFiltro = filtro.Categoria?.Trim();
        var busquedaFiltro = filtro.Busqueda?.Trim();

        // Sin filtros adicionales, SQL Server limita la lectura a los registros solicitados.
        // Con categoría o búsqueda, no se corta la consulta antes de filtrar:
        // una coincidencia antigua debe encontrarse aunque haya más de 250 eventos recientes.
        // AsAsyncEnumerable evita cargar todo el historial en memoria y permite detener
        // la lectura al alcanzar el límite de coincidencias.
        if (string.IsNullOrWhiteSpace(categoriaFiltro) && string.IsNullOrWhiteSpace(busquedaFiltro))
            consulta = consulta.Take(limite);

        var registros = new List<RegistroBitacoraAuditoria>(limite);

        await foreach (var fila in consulta.AsAsyncEnumerable().WithCancellation(cancellationToken))
        {
            var categoria = ReglasBitacoraAuditoria.ResolverCategoria(fila.Event, fila.Detail);
            if (!string.IsNullOrWhiteSpace(categoriaFiltro)
                && !string.Equals(categoria, categoriaFiltro, StringComparison.OrdinalIgnoreCase))
            {
                continue;
            }

            var entidad = ReglasBitacoraAuditoria.ResolverEntidad(fila.Event, fila.Detail);
            var usuario = ReglasBitacoraAuditoria.ResolverActor(
                fila.ActorNombre,
                fila.ActorCorreo,
                fila.AfectadoNombre,
                fila.AfectadoCorreo,
                fila.AttemptedEmail,
                fila.ActorUserId,
                fila.UserId);
            var detalle = fila.Detail ?? string.Empty;

            if (!string.IsNullOrWhiteSpace(busquedaFiltro))
            {
                var coincide =
                    usuario.Contains(busquedaFiltro, StringComparison.OrdinalIgnoreCase)
                    || fila.Event.Contains(busquedaFiltro, StringComparison.OrdinalIgnoreCase)
                    || entidad.Contains(busquedaFiltro, StringComparison.OrdinalIgnoreCase)
                    || categoria.Contains(busquedaFiltro, StringComparison.OrdinalIgnoreCase)
                    || detalle.Contains(busquedaFiltro, StringComparison.OrdinalIgnoreCase);

                if (!coincide)
                    continue;
            }

            registros.Add(new RegistroBitacoraAuditoria
            {
                BitacoraId = fila.Id,
                FechaUtc = DateTime.SpecifyKind(fila.AtUtc, DateTimeKind.Utc),
                ActorUsuarioId = fila.ActorUserId ?? fila.UserId,
                Usuario = usuario,
                UsuarioAfectadoId = fila.UserId,
                CorreoIntentado = fila.AttemptedEmail,
                Categoria = categoria,
                Entidad = entidad,
                Operacion = fila.Event,
                ValoresRelevantes = detalle,
            });

            if (registros.Count >= limite)
                break;
        }

        return new BitacoraAuditoriaResponse
        {
            Registros = registros,
            CategoriasDisponibles = ReglasBitacoraAuditoria.Categorias,
            TotalMostrado = registros.Count,
        };
    }
}
