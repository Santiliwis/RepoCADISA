
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.Ordenes;

public sealed class CambiarEstadoOrdenTecnicoLogica(
    ICambiarEstadoOrdenTecnicoAD cambiarEstadoOrdenTecnicoAD)
{
    public async Task<CambiarEstadoOrdenTecnicoResponse> CambiarAsync(
        int ordenCompletaId,
        int usuarioId,
        CambiarEstadoOrdenTecnicoRequest request,
        CancellationToken cancellationToken = default)
    {
        // Validar el identificador de la orden.
        if (ordenCompletaId <= 0)
        {
            return new CambiarEstadoOrdenTecnicoResponse
            {
                Exitoso = false,
                OrdenCompletaID = ordenCompletaId,
                Resultado =
                    ResultadoCambioEstadoOrdenTecnico.OrdenNoEncontrada,
                Mensaje = "El identificador de la orden no es válido."
            };
        }

        // Validar el usuario autenticado.
        if (usuarioId <= 0)
        {
            return new CambiarEstadoOrdenTecnicoResponse
            {
                Exitoso = false,
                OrdenCompletaID = ordenCompletaId,
                Resultado =
                    ResultadoCambioEstadoOrdenTecnico.OrdenNoEncontrada,
                Mensaje = "No se pudo identificar al técnico."
            };
        }

        // Validar el estado solicitado.
        if (request is null ||
            string.IsNullOrWhiteSpace(request.Estado))
        {
            return new CambiarEstadoOrdenTecnicoResponse
            {
                Exitoso = false,
                OrdenCompletaID = ordenCompletaId,
                UsuarioID = usuarioId,
                Resultado =
                    ResultadoCambioEstadoOrdenTecnico.TransicionInvalida,
                Mensaje = "Debe seleccionar el nuevo estado de la orden."
            };
        }

        // Validar el motivo de reprogramación.
        if (TransicionesEstadoTecnico.RequiereMotivo(request.Estado)
            && string.IsNullOrWhiteSpace(request.Motivo))
        {
            return new CambiarEstadoOrdenTecnicoResponse
            {
                Exitoso = false,
                OrdenCompletaID = ordenCompletaId,
                UsuarioID = usuarioId,
                Resultado =
                    ResultadoCambioEstadoOrdenTecnico.MotivoRequerido,
                Mensaje = "Debe indicar el motivo de la reprogramación."
            };
        }

        // El acceso a datos verifica nuevamente:
        // 1. Que la orden pertenezca al técnico.
        // 2. Que la transición esté permitida.
        // 3. Que exista el estado en SQL Server.
        // 4. Que se registre el historial del cambio.

        return await cambiarEstadoOrdenTecnicoAD.CambiarAsync(
            ordenCompletaId,
            usuarioId,
            request,
            cancellationToken);
    }
}
