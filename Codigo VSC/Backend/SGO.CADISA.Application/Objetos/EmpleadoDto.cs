
namespace SGO.CADISA.Application.Objetos;

public sealed class EmpleadoDto
{
    public int EmpleadoId { get; set; }

    public string Cedula { get; set; } = string.Empty;

    public string Nombre { get; set; } = string.Empty;

    public string Apellido1 { get; set; } = string.Empty;

    public string Apellido2 { get; set; } = string.Empty;

    public string? Correo { get; set; }

    public decimal? Salario { get; set; }

    public int EstadoId { get; set; }

    public string? EstadoNombre { get; set; }
}
