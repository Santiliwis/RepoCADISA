using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Direccion")]
public class Direccion
{
    [Key]
    public int DireccionID { get; set; }

    public int DistritoID { get; set; }

    public string? DireccionExacta { get; set; }
}