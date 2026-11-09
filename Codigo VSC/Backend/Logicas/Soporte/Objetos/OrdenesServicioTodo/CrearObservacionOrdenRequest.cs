
using System;
using System.ComponentModel.DataAnnotations;

namespace SGO.CADISA.Application.Objetos;

public sealed class CrearObservacionOrdenRequest
{
    [Required(ErrorMessage = "La observación es obligatoria.")]
    [StringLength(350, ErrorMessage =
        "La observación no puede superar los 350 caracteres.")]
    public string Detalles { get; set; } = string.Empty;

    [Required(ErrorMessage = "La fecha es obligatoria.")]
    public DateTime? FechaObservacion { get; set; }
}
