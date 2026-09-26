using System.Net.Mail;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.Clientes;

public sealed class ActualizarClienteLogica(
    IActualizarClienteAD actualizarClienteAD)
{
    public Task<ClienteBusquedaResultado?> ObtenerPorIdAsync(
        int clienteId,
        CancellationToken cancellationToken = default)
    {
        return actualizarClienteAD.ObtenerPorIdAsync(
            clienteId,
            cancellationToken);
    }

    public async Task<ResultadoActualizacionCliente> ActualizarAsync(
        int clienteId,
        ActualizarClienteRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        var clienteActual =
            await actualizarClienteAD.ObtenerPorIdAsync(
                clienteId,
                cancellationToken);

        if (clienteActual is null)
        {
            return new ResultadoActualizacionCliente
            {
                NoEncontrado = true,
                Mensaje = "El expediente del cliente no existe."
            };
        }

        request.Identificacion =
            (request.Identificacion ?? string.Empty).Trim();

        request.Telefono =
            (request.Telefono ?? string.Empty).Trim();

        request.Correo =
            (request.Correo ?? string.Empty).Trim();

        request.DireccionExacta =
            (request.DireccionExacta ?? string.Empty).Trim();

        var errores =
            Validar(
                clienteActual,
                request);

        if (errores.Count > 0)
        {
            return new ResultadoActualizacionCliente
            {
                Mensaje =
                    "Revise los datos indicados antes de guardar.",
                Errores = errores
            };
        }

        var cambios =
            await actualizarClienteAD.ActualizarAsync(
                clienteId,
                request,
                usuarioId,
                cancellationToken);

        if (cambios is null)
        {
            return new ResultadoActualizacionCliente
            {
                NoEncontrado = true,
                Mensaje =
                    "El expediente del cliente no existe."
            };
        }

        if (cambios.Count == 0)
        {
            return new ResultadoActualizacionCliente
            {
                EsExitoso = true,
                Mensaje =
                    "No se detectaron cambios en los datos del cliente.",
                Cambios = cambios
            };
        }

        return new ResultadoActualizacionCliente
        {
            EsExitoso = true,
            Mensaje =
                "Los datos del cliente se actualizaron correctamente.",
            Cambios = cambios
        };
    }

    private static Dictionary<string, string> Validar(
        ClienteBusquedaResultado clienteActual,
        ActualizarClienteRequest request)
    {
        var errores =
            new Dictionary<string, string>(
                StringComparer.OrdinalIgnoreCase);

        ValidarIdentificacion(
            clienteActual,
            request.Identificacion,
            errores);

        ValidarTelefono(
            request.Telefono,
            errores);

        ValidarCorreo(
            request.Correo,
            errores);

        if (request.DistritoID <= 0)
        {
            errores["distritoID"] =
                "Seleccione un distrito válido.";
        }

        if (string.IsNullOrWhiteSpace(
            request.DireccionExacta))
        {
            errores["direccionExacta"] =
                "Ingrese la dirección exacta del cliente.";
        }

        if (request.TipoPagoID <= 0)
        {
            errores["tipoPagoID"] =
                "Seleccione una condición de pago válida.";
        }

        return errores;
    }

    private static void ValidarIdentificacion(
        ClienteBusquedaResultado clienteActual,
        string identificacion,
        Dictionary<string, string> errores)
    {
        var soloDigitos =
            new string(
                identificacion
                    .Where(char.IsDigit)
                    .ToArray());

        var longitudEsperada =
            clienteActual.TipoClienteID == 1
                ? 9
                : 10;

        if (soloDigitos.Length != longitudEsperada)
        {
            errores["identificacion"] =
                clienteActual.TipoClienteID == 1
                    ? "La identificación de una persona física debe contener 9 dígitos."
                    : "La identificación de una persona jurídica debe contener 10 dígitos.";

            return;
        }

        var identificacionActual =
            new string(
                clienteActual.Identificacion
                    .Where(char.IsDigit)
                    .ToArray());

        if (!string.Equals(
            soloDigitos,
            identificacionActual,
            StringComparison.Ordinal))
        {
            errores["identificacion"] =
                "La identificación pertenece al expediente y no puede modificarse desde esta opción.";
        }
    }

    private static void ValidarTelefono(
        string telefono,
        Dictionary<string, string> errores)
    {
        var soloDigitos =
            new string(
                telefono
                    .Where(char.IsDigit)
                    .ToArray());

        if (soloDigitos.Length != 8)
        {
            errores["telefono"] =
                "Ingrese un teléfono válido de 8 dígitos, por ejemplo 8888-8888.";
        }
    }

    private static void ValidarCorreo(
        string correo,
        Dictionary<string, string> errores)
    {
        if (!MailAddress.TryCreate(
            correo,
            out var direccionCorreo)
            || !string.Equals(
                direccionCorreo.Address,
                correo,
                StringComparison.OrdinalIgnoreCase))
        {
            errores["correo"] =
                "Ingrese un correo válido, por ejemplo nombre@dominio.com.";
        }
    }
}