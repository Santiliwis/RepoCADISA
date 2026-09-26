namespace SGO.CADISA.Application.Objetos;

public class Usuario
{
    public int UsuarioId { get; set; }
    public int EstadoId { get; set; }
    public int? EmpleadoId { get; set; }
    public int RolId { get; set; }
    public string Nombre { get; set; } = string.Empty;
    public string Correo { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
  
}
