
using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("EvidenciaObservacion")]
public sealed class EvidenciaObservacion
{
    [Key]
    public int EvidenciaID { get; set; }

    [Required]
    public int ObservacionID { get; set; }

    [Required]
    [MaxLength(255)]
    public string NombreArchivo { get; set; } = string.Empty;

    [Required]
    [MaxLength(500)]
    public string RutaArchivo { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string TipoContenido { get; set; } = string.Empty;

    public long TamanoBytes { get; set; }

    public DateTime FechaRegistroUtc { get; set; }
        = DateTime.UtcNow;
}
