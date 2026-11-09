
namespace SGO.CADISA.Application.Objetos;

// Datos enviados por el técnico.
public sealed class CambiarEstadoOrdenTecnicoRequest
{
    public string Estado { get; set; } = string.Empty;

    // Obligatorio cuando solicita Reprogramada.
    public string? Motivo { get; set; }
}

// Posibles resultados de la operación.
public enum ResultadoCambioEstadoOrdenTecnico
{
    Actualizada,
    OrdenNoEncontrada,
    TransicionInvalida,
    MotivoRequerido,
    EstadoNoConfigurado,
    Conflicto
}

// Respuesta enviada al frontend.
public sealed class CambiarEstadoOrdenTecnicoResponse
{
    public bool Exitoso { get; set; }

    public ResultadoCambioEstadoOrdenTecnico Resultado
        { get; set; }

    public string Mensaje { get; set; } = string.Empty;

    public int OrdenCompletaID { get; set; }

    public string NumeroOrden { get; set; } = string.Empty;

    public string? EstadoAnterior { get; set; }

    public string? EstadoNuevo { get; set; }

    // Fecha real del cambio, registrada por el servidor.
    public DateTime? FechaCambioUtc { get; set; }

    // Usuario autenticado que realizó el cambio.
    public int? UsuarioID { get; set; }

    // Motivo registrado en el historial.
    public string? Motivo { get; set; }

    // Estados que puede seleccionar el técnico.
    public List<string> SiguientesEstadosPermitidos
        { get; set; } = [];

    // Indica que Operaciones debe gestionar la orden.
    public bool PendienteDeOperaciones { get; set; }
}
