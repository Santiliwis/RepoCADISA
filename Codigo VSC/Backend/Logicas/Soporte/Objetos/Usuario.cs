namespace SGO.CADISA.Application.Objetos;

public class Usuario
{
    public int UsuarioId { get; set; }
    public int EstadoId { get; set; }
    public int EmpleadoId { get; set; }
    public string RolId { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
  
}