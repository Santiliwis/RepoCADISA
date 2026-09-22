
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Correo")]
public class Correo
{
    [Key]
    [Column("CorreoID")]
    public int CorreoId { get; set; }

    public string? TipoCorreo { get; set; }

    [Column("Correo")]
    public string Email { get; set; } = string.Empty;
}

[Table("Telefono")]
public class Telefono
{
    [Key]
    [Column("NumeroTelefono")]
    public string Numero { get; set; } = string.Empty;

    [Column("TipoNumero")]
    public string? TipoNumero { get; set; }
}