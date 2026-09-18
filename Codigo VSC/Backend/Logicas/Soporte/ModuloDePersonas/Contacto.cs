
public class Correo 
{
    public int CorreoId { get; set; } // PK
    public int Cedula { get; set; } // FK a Persona
    public int EmpresaID { get; set; } // FK a Empresa
 
    public Persona? Persona { get; set; }

    public string TipoCorreo { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
}

public class Telefono
{
    public int TelefonoId { get; set; } // PK
    public int Cedula { get; set; } // FK a Persona
    public Persona? Persona { get; set; }

    public string Numero { get; set; } = string.Empty;
    public string TipoTelefono { get; set; } = string.Empty;
}