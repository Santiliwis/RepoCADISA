namespace SGO.CADISA.Application.Personas;
public class Empleado
{
    public int EmpleadoId { get; set; }
    public string Cedula { get; set; } = string.Empty;
    public int EstadoId { get; set; }
    public decimal? Salario { get; set; }
}