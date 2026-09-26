namespace SGO.CADISA.Application.Objetos;

public sealed class ResultadoActualizacionCliente
{
    public bool EsExitoso { get; set; }
    public bool NoEncontrado { get; set; }
    public string Mensaje { get; set; } = string.Empty;
    public Dictionary<string, string> Errores { get; set; } = [];
    public List<CambioCliente> Cambios { get; set; } = [];
}