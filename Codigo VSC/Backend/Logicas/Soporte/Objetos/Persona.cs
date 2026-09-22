using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Persona")]
public class Persona
{
    [Key]
    public string Cedula { get; set; } = string.Empty;

    public string Nombre { get; set; } = string.Empty;

    public string Apellido1 { get; set; } = string.Empty;

    public string Apellido2 { get; set; } = string.Empty;

    public string? NumeroTelefono { get; set; }

    public int? CorreoID { get; set; }

    public int? EstadoID { get; set; }
}
