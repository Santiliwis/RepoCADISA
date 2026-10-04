namespace SGO.CADISA.Application.Objetos;

public sealed class RegistrarServicioRequest
{
    public string Codigo { get; set; } = string.Empty;

    public string Nombre { get; set; } = string.Empty;

    public string Descripcion { get; set; } = string.Empty;

    public int CategoriaServicioID { get; set; }

    public string UnidadCobro { get; set; } = string.Empty;

    public decimal PrecioBase { get; set; }

    public decimal Impuesto { get; set; }

    public string Estado { get; set; } = "Activo";
}