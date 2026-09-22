using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SGO.CADISA.Application.Objetos;

[Table("Provincia")]
public class Provincia
{
    [Key]
    public int ProvinciaID { get; set; }

    public string NombreProvincia { get; set; } = string.Empty;
}

[Table("Canton")]
public class Canton
{
    [Key]
    public int CantonID { get; set; }

    public int ProvinciaID { get; set; }

    public string NombreCanton { get; set; } = string.Empty;
}

[Table("Distrito")]
public class Distrito
{
    [Key]
    public int DistritoID { get; set; }

    public int CantonID { get; set; }

    public string NombreDistrito { get; set; } = string.Empty;
}

[Table("TipoPago")]
public class TipoPago
{
    [Key]
    public int TipoPagoID { get; set; }

    public string Descripcion { get; set; } = string.Empty;
}