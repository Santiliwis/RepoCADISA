namespace SGO.CADISA.Application.Objetos;

public sealed record FiltroBitacoraAuditoria
{
    public string? Categoria { get; init; }
    public string? Evento { get; init; }
    public string? Busqueda { get; init; }

    public int Limite { get; init; } =
        ReglasBitacoraAuditoria.LimitePredeterminado;
}

public sealed record RegistroBitacoraAuditoria
{
    public long BitacoraId { get; init; }
    public DateTime FechaUtc { get; init; }
    public int? ActorUsuarioId { get; init; }
    public string Usuario { get; init; } = string.Empty;
    public int? UsuarioAfectadoId { get; init; }
    public string? CorreoIntentado { get; init; }
    public string Categoria { get; init; } = string.Empty;
    public string Entidad { get; init; } = string.Empty;
    public string Operacion { get; init; } = string.Empty;
    public string ValoresRelevantes { get; init; } = string.Empty;
}

public sealed record BitacoraAuditoriaResponse
{
    public IReadOnlyList<RegistroBitacoraAuditoria> Registros
        { get; init; } = [];

    public IReadOnlyList<string> CategoriasDisponibles
        { get; init; } = ReglasBitacoraAuditoria.Categorias;

    public int TotalMostrado { get; init; }
}

public static class ReglasBitacoraAuditoria
{
    public const int LimiteMinimo = 1;
    public const int LimiteMaximo = 200;
    public const int LimitePredeterminado = 50;
    public const int LargoMaximoDetalle = 200;

    public static readonly IReadOnlyList<string> Categorias =
    [
        "Acceso y seguridad",
        "Clientes",
        "Servicios",
        "Órdenes",
        "Facturación y pagos",
        "Administración",
    ];

    public static string? ValidarFiltro(
        FiltroBitacoraAuditoria? filtro)
    {
        if (filtro is null)
            return "Indique los parámetros de consulta de la bitácora.";

        if (filtro.Limite is < LimiteMinimo or > LimiteMaximo)
            return $"El límite de registros debe estar entre " +
                   $"{LimiteMinimo} y {LimiteMaximo}.";

        if (!string.IsNullOrWhiteSpace(filtro.Categoria)
            && !Categorias.Any(c =>
                string.Equals(
                    c,
                    filtro.Categoria.Trim(),
                    StringComparison.OrdinalIgnoreCase)))
        {
            return "La categoría de auditoría indicada no es válida.";
        }

        return null;
    }

    public static (string Categoria, string Entidad)
        ClasificarEvento(string? evento) =>
        (evento?.Trim() ?? string.Empty) switch
        {
            "InicioSesion" or "AccesoRechazado" or "CierreSesion" =>
                ("Acceso y seguridad", "Sesión"),

            "CuentaCreada"
                or "CuentaActivada"
                or "ActivacionRenovada"
                or "SolicitudResetContrasena"
                or "SolicitudResetContrasenaRechazada"
                or "ResetContrasenaExitoso"
                or "ResetContrasenaFracaso"
                or "ContrasenaCambiada"
                or "UsuarioActualizado"
                or "RolCambiado" =>
                ("Acceso y seguridad", "Usuario"),

            // Exportaciones de órdenes existentes.
            "ExportacionDenegadaNoAutenticado"
                or "ExportacionDenegadaPermiso" =>
                ("Acceso y seguridad", "Orden"),

            // RM-09-02: Eventos específicos de reportes.
            "ReporteExportacionDenegadaNoAutenticado"
                or "ReporteExportacionDenegadaPermiso" =>
                ("Acceso y seguridad", "Reporte"),

            "ClienteRegistrado" or "ClienteActualizado" =>
                ("Clientes", "Cliente"),

            "ServicioRegistrado" or "ServicioActualizado" =>
                ("Servicios", "Servicio"),

            "OrdenCreada"
                or "OrdenActualizada"
                or "TecnicoAsignado"
                or "TecnicoReasignado"
                or "EstadoOrdenCambiado"
                or "ObservacionOrdenRegistrada"
                or "OrdenExportada" =>
                ("Órdenes", "Orden"),

            "ReporteExportado" =>
                ("Administración", "Reporte"),

            "FacturaGenerada" =>
                ("Facturación y pagos", "Factura"),

            "PagoRegistrado" =>
                ("Facturación y pagos", "Pago"),

            "ImportacionClientes" =>
                ("Administración", "Cliente"),

            "RegistroDesactivado" or "RegistroReactivado" =>
                ("Administración", "Registro"),

            "EmpleadoActualizado" =>
                ("Administración", "Empleado"),

            _ => ("Administración", "Sistema"),
        };

    public static string ResolverCategoria(
        string? evento,
        string? detalle)
    {
        var (categoriaBase, _) = ClasificarEvento(evento);

        if ((evento is "RegistroDesactivado" or "RegistroReactivado")
            && !string.IsNullOrWhiteSpace(detalle))
        {
            if (detalle.Contains("Tipo=Cliente", StringComparison.OrdinalIgnoreCase))
                return "Clientes";

            if (detalle.Contains("Tipo=Usuario", StringComparison.OrdinalIgnoreCase))
                return "Acceso y seguridad";
        }

        return categoriaBase;
    }

    public static string ResolverEntidad(
        string? evento,
        string? detalle)
    {
        var (_, entidadBase) = ClasificarEvento(evento);

        // RM-09-02:
        // Permite identificar exportaciones de reportes
        // cuando Program.cs utiliza los eventos
        // generales de exportación denegada.
        if ((evento is
                "ExportacionDenegadaNoAutenticado"
                or "ExportacionDenegadaPermiso")
            && detalle?.StartsWith(
                "Entidad=Reporte;",
                StringComparison.OrdinalIgnoreCase) == true)
        {
            return "Reporte";
        }

        if (entidadBase != "Registro"
            || string.IsNullOrWhiteSpace(detalle))
        {
            return entidadBase;
        }

        if (detalle.Contains(
            "Tipo=Usuario",
            StringComparison.OrdinalIgnoreCase))
        {
            return "Usuario";
        }

        if (detalle.Contains(
            "Tipo=Cliente",
            StringComparison.OrdinalIgnoreCase))
        {
            return "Cliente";
        }

        if (detalle.Contains(
            "Tipo=Tecnico",
            StringComparison.OrdinalIgnoreCase))
        {
            return "Empleado";
        }

        return entidadBase;
    }

    public static string NormalizarDetalle(string? detalle)
    {
        if (string.IsNullOrWhiteSpace(detalle))
            return string.Empty;

        var limpio = detalle.Trim();

        return limpio.Length <= LargoMaximoDetalle
            ? limpio
            : limpio[..LargoMaximoDetalle];
    }

    public static string ResolverActor(
        string? actorNombre,
        string? actorCorreo,
        string? afectadoNombre,
        string? afectadoCorreo,
        string? correoIntentado,
        int? actorUsuarioId,
        int? usuarioAfectadoId)
    {
        if (!string.IsNullOrWhiteSpace(actorNombre))
        {
            return !string.IsNullOrWhiteSpace(actorCorreo)
                ? $"{actorNombre.Trim()} ({actorCorreo.Trim()})"
                : actorNombre.Trim();
        }

        if (!string.IsNullOrWhiteSpace(afectadoNombre))
        {
            return !string.IsNullOrWhiteSpace(afectadoCorreo)
                ? $"{afectadoNombre.Trim()} ({afectadoCorreo.Trim()})"
                : afectadoNombre.Trim();
        }

        if (!string.IsNullOrWhiteSpace(correoIntentado))
            return correoIntentado.Trim();

        if (actorUsuarioId.HasValue)
            return $"Usuario #{actorUsuarioId.Value}";

        if (usuarioAfectadoId.HasValue)
            return $"Usuario #{usuarioAfectadoId.Value}";

        return "Anónimo / Sistema";
    }
}
