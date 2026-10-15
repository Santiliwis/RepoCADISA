using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("OrdenUnitaria")]
public sealed class OrdenUnitaria
{
    [Key]
    public int OrdenUnitariaID { get; set; }

    public int? ServicioID { get; set; }

    public int? ProductoVenta { get; set; }

    public DateTime? Fecha { get; set; }

    public decimal? PrecioUnitarioAplicado { get; set; }

    public decimal? ImpuestoAplicado { get; set; }

    public decimal? Cantidad { get; set; }
}