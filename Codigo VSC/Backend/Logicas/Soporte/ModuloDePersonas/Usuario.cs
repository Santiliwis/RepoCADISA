public class Usuario
{
    public int UsuarioId { get; set; }
    public int EmpleadoId { get; set; }
    public string NombreUsuario { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public int EstadoId { get; set; }
}