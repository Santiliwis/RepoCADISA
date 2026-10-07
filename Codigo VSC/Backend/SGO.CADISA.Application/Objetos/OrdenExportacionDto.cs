namespace SGO.CADISA.Application.Objetos;

public sealed record OrdenExportacionDto(
    int OrdenId,
    string Numero,
    DateTimeOffset FechaCreacion,
    string ClienteNombre,
    string ClienteIdentificacion,
    string Direccion,
    string Estado,
    string Tecnico,
    string? Observaciones,
    IReadOnlyList<ServicioOrdenDto> Servicios);

public sealed record ServicioOrdenDto(
    string Codigo,
    string Nombre,
    decimal Cantidad,
    decimal PrecioUnitario,
    decimal Impuesto,
    decimal Total);
