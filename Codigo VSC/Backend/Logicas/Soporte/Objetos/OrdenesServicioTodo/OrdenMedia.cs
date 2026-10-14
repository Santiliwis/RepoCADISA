using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("OrdenMedia")]
public sealed class OrdenMedia
{
    public int OrdenUnitariaID { get; set; }

    public int OrdenCompletaID { get; set; }
}