namespace SGO.CADISA.Application.Objetos;

public sealed class ObservacionOrden
{
    public int Id { get; set; }

    public int OrdenCompletaId { get; set; }

    public int EmpleadoId { get; set; }

    public int UsuarioId { get; set; }

    public string Texto { get; set; } = string.Empty;

    public DateOnly FechaObservacion { get; set; }

    public DateTime FechaRegistroUtc { get; set; }

    public List<FotoObservacionOrden> Fotos { get; set; } = [];
}

public sealed class FotoObservacionOrden
{
    public int Id { get; set; }

    public int ObservacionOrdenId { get; set; }

    public string NombreArchivo { get; set; } = string.Empty;

    public string TipoContenido { get; set; } = string.Empty;

    public byte[] Contenido { get; set; } = [];
}

public sealed class ObservacionOrdenResponse
{
    public int Id { get; set; }

    public string Texto { get; set; } = string.Empty;

    public string Autor { get; set; } = string.Empty;

    public DateOnly FechaObservacion { get; set; }

    public DateTime FechaRegistroUtc { get; set; }

    public List<FotoObservacionOrdenResponse> Fotografias
        { get; set; } = [];
}

public sealed class FotoObservacionOrdenResponse
{
    public int Id { get; set; }

    public string Nombre { get; set; } = string.Empty;

    public string Url { get; set; } = string.Empty;
}




