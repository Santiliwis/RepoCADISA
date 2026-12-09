using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.Ordenes;

public sealed class ModificarOrdenServicioLogica(
    IActualizarOrdenServicioAD actualizarOrdenServicioAD)
{
    public async Task<ResultadoActualizarOrdenServicio> ActualizarAsync(
        int ordenCompletaId,
        ActualizarOrdenServicioRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        var errores = new Dictionary<string, string[]>();

        if (ordenCompletaId <= 0)
        {
            errores["ordenCompletaID"] = ["La orden indicada no es válida."];
        }

        if (request.DireccionID <= 0)
        {
            errores["direccionID"] = ["Seleccione una dirección válida."];
        }

        if (request.FechaServicio == default)
        {
            errores["fechaServicio"] = ["Indique la fecha del servicio."];
        }
        else if (request.FechaServicio.Date < RelojCostaRica.Hoy())
        {
            errores["fechaServicio"] = ["La fecha no puede ser anterior a hoy."];
        }

        if (request.HoraInicio == default)
        {
            errores["horaInicio"] = ["Indique la hora de inicio."];
        }

        if (string.IsNullOrWhiteSpace(request.Observaciones))
        {
            errores["observaciones"] = ["Las notas del trabajo son obligatorias."];
        }
        else if (request.Observaciones.Length > 250)
        {
            errores["observaciones"] = ["Las notas no pueden superar 250 caracteres."];
        }

        if (request.Servicios is null || request.Servicios.Count == 0)
        {
            errores["servicios"] = ["Agregue al menos un servicio."];
        }
        else
        {
            for (var index = 0; index < request.Servicios.Count; index++)
            {
                var detalle = request.Servicios[index];
                if (detalle.ServicioID <= 0)
                {
                    errores[$"servicios[{index}].servicioID"] =
                        ["Seleccione un servicio válido."];
                }

                if (detalle.Cantidad <= 0)
                {
                    errores[$"servicios[{index}].cantidad"] =
                        ["La cantidad debe ser mayor que cero."];
                }
            }
        }

        if (errores.Count > 0)
        {
            return new ResultadoActualizarOrdenServicio
            {
                EstadoResultado = EstadoResultadoActualizarOrden.Invalida,
                Mensaje = "Revise los datos indicados.",
                Errores = errores
            };
        }

        return await actualizarOrdenServicioAD.ActualizarAsync(
            ordenCompletaId,
            request,
            usuarioId,
            cancellationToken);
    }
}