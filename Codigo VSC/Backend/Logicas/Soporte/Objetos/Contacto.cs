
namespace SGO.CADISA.Application.Objetos;

public class Correo 
{
    public int CorreoId { get; set; } // PK
    public int Cedula { get; set; } // FK a Persona
    public int EmpresaID { get; set; } // FK a Empresa
    public string TipoCorreo { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
}

public class Telefono
{
    public string Numero { get; set; } = string.Empty;
    public string Cedula { get; set; } = string.Empty; // FK a Persona
    public int EmpresaID { get; set; } // FK a Empresa
    public string TipoTelefono { get; set; } = string.Empty;
}