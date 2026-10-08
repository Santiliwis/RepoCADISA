using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("CategoriaServicio")]
public sealed class CategoriaServicio
{
    [Key]
    public int CategoriaServicioID { get; set; }

    public string DescripcionCategoriaServicio { get; set; } = string.Empty;

    public int? TipoOrden { get; set; }
}