using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Servicio")]
public sealed class Servicio
{
    [Key]
    [Column("ServicoID")]
    public int ServicioID { get; set; }

    public int CategoriaServicioID { get; set; }

    public int EstadoID { get; set; }

    public string Codigo { get; set; } = string.Empty;

    [Column("NombreServicio")]
    public string Nombre { get; set; } = string.Empty;

    [Column("DescripcionServicio")]
    public string Descripcion { get; set; } = string.Empty;

    public string UnidadCobro { get; set; } = string.Empty;

    [Column("PrecioUnitarioEstimado")]
    public decimal PrecioBase { get; set; }

    public decimal Impuesto { get; set; }

    public string? TiempoEstimado { get; set; }
}