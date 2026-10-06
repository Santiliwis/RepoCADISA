namespace SGO.CADISA.Application.Objetos;

public sealed class ResultadoActualizacionServicio
{
    public bool Actualizado { get; set; }

    public bool NoEncontrado { get; set; }

    public string Mensaje { get; set; } = string.Empty;

    public Dictionary<string, string> Errores { get; set; } = [];

    public List<CambioServicio> Cambios { get; set; } = [];
}