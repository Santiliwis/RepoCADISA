using Microsoft.EntityFrameworkCore;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Persistence.AccesoDatos;

public sealed class ObservacionOrdenAD(CadisaDbContext dbContext)
    : IObservacionOrdenAD
{
    private const int MaximoCaracteres = 3000;
    private const int MaximoNombreArchivo = 255;
    private const int MaximoBytes = 5 * 1024 * 1024;

    // Verificar que la orden pertenece al técnico.
    private async Task<int?> ObtenerEmpleadoAsignadoAsync(
        int ordenCompletaId,
        int usuarioId,
        CancellationToken cancellationToken)
    {
        int? empleadoId = await dbContext.Users
            .AsNoTracking()
            .Where(u => u.Id == usuarioId)
            .Select(u => u.EmployeeId)
            .FirstOrDefaultAsync(cancellationToken);

        if (!empleadoId.HasValue)
            return null;

        bool asignado = await dbContext.TechnicianOrders
            .AsNoTracking()
            .AnyAsync(a =>
                a.OrderId == ordenCompletaId &&
                a.EmployeeId == empleadoId.Value,
                cancellationToken);

        return asignado ? empleadoId : null;
    }

    // Registrar observación con fotografías opcionales.
    public async Task<ObservacionOrdenResponse?> RegistrarAsync(
        int ordenCompletaId,
        int usuarioId,
        string texto,
        DateOnly fechaObservacion,
        IReadOnlyList<FotoObservacionOrden> fotografias,
        CancellationToken cancellationToken = default)
    {
        string contenido = texto?.Trim() ?? string.Empty;

        if (contenido.Length == 0 ||
            contenido.Length > MaximoCaracteres)
        {
            throw new ArgumentException(
                "La observación debe tener entre 1 y 3000 caracteres.",
                nameof(texto));
        }

        if (fechaObservacion == default)
        {
            throw new ArgumentException(
                "Debe indicar una fecha válida.",
                nameof(fechaObservacion));
        }

       ArgumentNullException.ThrowIfNull(fotografias);
       
        // Validar todas las fotos antes de guardar.
        foreach (var foto in fotografias)
        {
            if (!FotografiaValida(foto))
            {
                throw new ArgumentException(
                    "Fotografía no permitida. Formatos: JPG, JPEG, " +
                    "PNG o WEBP; tamaño máximo: 5 MB por archivo.",
                    nameof(fotografias));
            }
        }

        int? empleadoId = await ObtenerEmpleadoAsignadoAsync(
            ordenCompletaId,
            usuarioId,
            cancellationToken);

        if (!empleadoId.HasValue)
            return null;

        var observacion = new ObservacionOrden
        {
            OrdenCompletaId = ordenCompletaId,
            EmpleadoId = empleadoId.Value,
            UsuarioId = usuarioId,
            Texto = contenido,
            FechaObservacion = fechaObservacion,
            FechaRegistroUtc = DateTime.UtcNow,

            Fotos = fotografias.Select(f =>
                new FotoObservacionOrden
                {
                    NombreArchivo = NombreSeguro(f.NombreArchivo),
                    TipoContenido =
                        f.TipoContenido.Trim().ToLowerInvariant(),
                    Contenido = f.Contenido
                }).ToList()
        };

        // Guardar observación, fotografías y rastro en bitácora (RQNF-013).
        dbContext.OrderObservations.Add(observacion);
        dbContext.SecurityAudits.Add(new SecurityAudit
        {
            ActorUserId = usuarioId,
            Event = "ObservacionOrdenRegistrada",
            Detail = ReglasBitacoraAuditoria.NormalizarDetalle(
                $"OrdenId={ordenCompletaId};Fotos={observacion.Fotos.Count}"),
        });

        await dbContext.SaveChangesAsync(cancellationToken);

        string autor = await dbContext.Users
            .AsNoTracking()
            .Where(u => u.Id == usuarioId)
            .Select(u => u.Name)
            .FirstOrDefaultAsync(cancellationToken) ?? "Técnico";

        return CrearRespuesta(observacion, autor);
    }

    // Consultar el historial de observaciones.
    public async Task<IReadOnlyList<ObservacionOrdenResponse>?>
        ListarAsync(
            int ordenCompletaId,
            int usuarioId,
            CancellationToken cancellationToken = default)
    {
        if (!(await ObtenerEmpleadoAsignadoAsync(
                ordenCompletaId,
                usuarioId,
                cancellationToken)).HasValue)
        {
            return null;
        }

        // Consultar sin cargar los binarios de las fotos.
        var observaciones = await dbContext.OrderObservations
            .AsNoTracking()
            .Where(o => o.OrdenCompletaId == ordenCompletaId)
            .OrderByDescending(o => o.FechaRegistroUtc)
            .ThenByDescending(o => o.Id)
            .Select(o => new
            {
                o.Id,
                o.Texto,
                o.FechaObservacion,
                o.FechaRegistroUtc,

                Autor = dbContext.Users
                    .Where(u => u.Id == o.UsuarioId)
                    .Select(u => u.Name)
                    .FirstOrDefault()
            })
            .ToListAsync(cancellationToken);

        if (observaciones.Count == 0)
            return [];

        var ids = observaciones.Select(o => o.Id).ToArray();

        var fotos = await dbContext.ObservationPhotos
            .AsNoTracking()
            .Where(f => ids.Contains(f.ObservacionOrdenId))
            .Select(f => new
            {
                f.Id,
                f.ObservacionOrdenId,
                f.NombreArchivo
            })
            .ToListAsync(cancellationToken);

        var fotosPorObservacion = fotos
            .GroupBy(f => f.ObservacionOrdenId)
            .ToDictionary(
                g => g.Key,
                g => g.Select(f =>
                    new FotoObservacionOrdenResponse
                    {
                        Id = f.Id,
                        Nombre = f.NombreArchivo,
                        Url = UrlFoto(ordenCompletaId, f.Id)
                    }).ToList());

        return observaciones.Select(o =>
            new ObservacionOrdenResponse
            {
                Id = o.Id,
                Texto = o.Texto,
                Autor = o.Autor ?? "Usuario no disponible",
                FechaObservacion = o.FechaObservacion,
                FechaRegistroUtc = o.FechaRegistroUtc,

                Fotografias =
                    fotosPorObservacion.GetValueOrDefault(o.Id) ?? []
            }).ToList();
    }

    // Obtener fotografía con verificación de permisos.
    public async Task<FotoObservacionOrden?> ObtenerFotoAsync(
        int ordenCompletaId,
        int fotoId,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        if (!(await ObtenerEmpleadoAsignadoAsync(
                ordenCompletaId,
                usuarioId,
                cancellationToken)).HasValue)
        {
            return null;
        }

        return await dbContext.ObservationPhotos
            .AsNoTracking()
            .Where(f =>
                f.Id == fotoId &&
                dbContext.OrderObservations.Any(o =>
                    o.Id == f.ObservacionOrdenId &&
                    o.OrdenCompletaId == ordenCompletaId))
            .FirstOrDefaultAsync(cancellationToken);
    }

    // Ruta que implementaremos en los endpoints.
    private static string UrlFoto(int ordenId, int fotoId) =>
        $"/api/ordenes/{ordenId}/observaciones/fotos/{fotoId}";

    private static ObservacionOrdenResponse CrearRespuesta(
        ObservacionOrden observacion,
        string autor) => new()
    {
        Id = observacion.Id,
        Texto = observacion.Texto,
        Autor = autor,
        FechaObservacion = observacion.FechaObservacion,
        FechaRegistroUtc = observacion.FechaRegistroUtc,

        Fotografias = observacion.Fotos.Select(f =>
            new FotoObservacionOrdenResponse
            {
                Id = f.Id,
                Nombre = f.NombreArchivo,
                Url = UrlFoto(observacion.OrdenCompletaId, f.Id)
            }).ToList()
    };

    private static string NombreSeguro(string nombre) =>
        Path.GetFileName(nombre.Replace('\\', '/').Trim());

    // Validación de las fotografías.
    private static bool FotografiaValida(
        FotoObservacionOrden? foto)
    {
        if (foto is null ||
            foto.Contenido is null ||
            foto.Contenido.Length == 0 ||
            foto.Contenido.Length > MaximoBytes ||
            string.IsNullOrWhiteSpace(foto.NombreArchivo) ||
            string.IsNullOrWhiteSpace(foto.TipoContenido))
        {
            return false;
        }

        string nombre = NombreSeguro(foto.NombreArchivo);

        if (nombre.Length == 0 ||
            nombre.Length > MaximoNombreArchivo)
        {
            return false;
        }

        string extension =
            Path.GetExtension(nombre).ToLowerInvariant();

        string tipo =
            foto.TipoContenido.Trim().ToLowerInvariant();

        byte[] b = foto.Contenido;

        return extension switch
        {
            ".jpg" or ".jpeg" =>
                tipo == "image/jpeg" &&
                b.Length >= 3 &&
                b[0] == 0xFF &&
                b[1] == 0xD8 &&
                b[2] == 0xFF,

            ".png" =>
                tipo == "image/png" &&
                b.AsSpan().StartsWith(
                    new byte[] { 137, 80, 78, 71, 13, 10, 26, 10 }),

            ".webp" =>
                tipo == "image/webp" &&
                b.Length >= 12 &&
                b.AsSpan(0, 4).SequenceEqual("RIFF"u8) &&
                b.AsSpan(8, 4).SequenceEqual("WEBP"u8),

            _ => false
        };
    }
}
