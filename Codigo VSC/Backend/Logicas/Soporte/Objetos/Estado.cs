namespace SGO.CADISA.Application.Objetos;

public class Estado
{
    public int EstadoID { get; set; }
    public string CategoriaEstadoID  { get; set; } = null!; //Este es el FK a CategoriaEstado
    public string NombreEstado  {get; set; } = null!; //en la base hay un NVARCHAR(100)
    public string Descripcion  { get; set; } = null!; //en la base hay un NVARCHAR(200)
}