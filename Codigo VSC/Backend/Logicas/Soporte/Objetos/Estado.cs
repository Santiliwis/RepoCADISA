using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Estado")]
public class Estado
{
    [Key]
    public int EstadoID { get; set; }

    public int CategoriaEstadoID { get; set; }

    public string NombreEstado { get; set; } = string.Empty;

    public string? Descripcion { get; set; }
}