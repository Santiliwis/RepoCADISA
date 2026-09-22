using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Cliente")]
public class Cliente
{
    [Key]
    public int ClienteID { get; set; }

    public int TipoClienteID { get; set; }

    public string? Cedula { get; set; }

    public int? EmpresaID { get; set; }

    public int? DireccionID { get; set; }

    public int? EstadoID { get; set; }

    public int? TipoPagoID { get; set; }
}