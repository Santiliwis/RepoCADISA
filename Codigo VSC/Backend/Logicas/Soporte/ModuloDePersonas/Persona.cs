public class Persona
{
    public string Cedula { get; set; } // PK
    public string Nombre { get; set; } = string.Empty;
    public string Apellido1 { get; set; } = string.Empty;
    public string Apellido2 { get; set; } = string.Empty;

    public int EstadoId { get; set; } // FK a Estado
    public Estado? Estado { get; set; }
}
