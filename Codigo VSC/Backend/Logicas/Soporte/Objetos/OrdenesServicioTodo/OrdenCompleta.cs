using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("OrdenCompleta")]
public sealed class OrdenCompleta
{
    [Key]
    public int OrdenCompletaID { get; set; }

    public int? EstadoID { get; set; }

    public DateTime? Fecha { get; set; }

    public TimeSpan? HoraInicio { get; set; }

    public string? Descripcion { get; set; }

    public int? ClienteID { get; set; }

    public int? EmpresaID { get; set; }

    public string? NumeroOrden { get; set; }

    public int? DireccionID { get; set; }

    public string? Prioridad { get; set; }

    public decimal? MontoEstimado { get; set; }
}