using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Empresa")]
public class Empresa
{
    [Key]
    public int EmpresaID { get; set; }

    public int TipoClienteID { get; set; }

    public string? Cedula { get; set; }

    public string? RazonSocial { get; set; }

    public int? CantonID { get; set; }

    public string? NumeroTelefono { get; set; }

    public int? CorreoID { get; set; }

    public int? EstadoID { get; set; }

    public int? DireccionID { get; set; }
}