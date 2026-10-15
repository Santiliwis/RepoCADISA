using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.Ordenes;

public sealed class CrearOrdenServicioLogica(
    ICrearOrdenServicioAD crearOrdenServicioAD)
{
    public async Task<ResultadoCrearOrdenServicio> CrearAsync(
        CrearOrdenServicioRequest request,
        CancellationToken cancellationToken = default)
    {
        var errores = new Dictionary<string, string[]>();

        if (request.ClienteID <= 0)
        {
            errores["clienteID"] = ["Debe seleccionar un cliente."];
        }

        if (request.DireccionID <= 0)
        {
            errores["direccionID"] = ["Debe seleccionar una dirección."];
        }

        if (request.FechaServicio == default)
        {
            errores["fechaServicio"] = ["Debe indicar la fecha del servicio."];
        }
        else if (request.FechaServicio.Date < DateTime.Today)
        {
            errores["fechaServicio"] =
                ["La fecha del servicio no puede ser anterior a la fecha actual."];
        }

        if (string.IsNullOrWhiteSpace(request.Prioridad))
        {
            errores["prioridad"] = ["Debe seleccionar la prioridad de la orden."];
        }


        if (request.Servicios is null || request.Servicios.Count == 0)

        if (request.Observaciones?.Length > 250)
        {
            errores["observaciones"] =
            [
                "Las notas no pueden superar 250 caracteres."
            ];
        }


        if (request.Servicios is null ||
            request.Servicios.Count == 0)

        {
            errores["servicios"] = ["Debe seleccionar al menos un servicio."];
        }
        else
        {
            for (var i = 0; i < request.Servicios.Count; i++)
            {
                var detalle = request.Servicios[i];

                if (detalle.ServicioID <= 0)
                {
                    errores[$"servicios[{i}].servicioID"] =
                        ["Debe seleccionar un servicio válido."];
                }

                if (detalle.Cantidad <= 0)
                {
                    errores[$"servicios[{i}].cantidad"] =
                        ["La cantidad debe ser mayor que cero."];
                }
            }
        }

        if (errores.Count > 0)
        {
            return new ResultadoCrearOrdenServicio
            {
                Exitoso = false,
                Mensaje = "No se pudo crear la orden. Revise los campos indicados.",
                Errores = errores
            };
        }

        return await crearOrdenServicioAD.CrearAsync(request, cancellationToken);
    }
}
