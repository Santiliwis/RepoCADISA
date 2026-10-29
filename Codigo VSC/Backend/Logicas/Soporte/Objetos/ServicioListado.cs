namespace SGO.CADISA.Application.Objetos;

// Fila del listado de servicios: incluye los nombres de categoría y estado para no consultarlos uno por uno.
public sealed record ServicioListado(
    int ServicioId,
    string Codigo,
    string Nombre,
    int CategoriaServicioID,
    string Categoria,
    string UnidadCobro,
    decimal PrecioBase,
    decimal Impuesto,
    string? TiempoEstimado,
    string Estado);
