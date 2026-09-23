using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.Logicas;

public sealed class RegistroClienteLogica(
    IRegistroClienteAD registroClienteAD)
{
    public async Task<ResultadoRegistroCliente> RegistrarAsync(
        RegistrarClienteRequest request,
        CancellationToken cancellationToken = default)
    {
        var identificacion = request.Cedula.Trim();

        if (request.TipoClienteID is not 1 and not 2)
        {
            return ResultadoRegistroCliente.Error(
                "El tipo de cliente no es válido.");
        }

        if (string.IsNullOrWhiteSpace(identificacion))
        {
            return ResultadoRegistroCliente.Error(
                "La identificación es obligatoria.");
        }

        if (string.IsNullOrWhiteSpace(request.Telefono))
        {
            return ResultadoRegistroCliente.Error(
                "El teléfono es obligatorio.");
        }

        if (string.IsNullOrWhiteSpace(request.Correo))
        {
            return ResultadoRegistroCliente.Error(
                "El correo electrónico es obligatorio.");
        }

        if (request.DistritoID <= 0)
        {
            return ResultadoRegistroCliente.Error(
                "Debe seleccionar un distrito.");
        }

        if (request.TipoPagoID <= 0)
        {
            return ResultadoRegistroCliente.Error(
                "Debe seleccionar una condición de pago.");
        }

        var existe =
            await registroClienteAD.ExisteClientePorIdentificacionAsync(
                identificacion,
                request.TipoClienteID,
                cancellationToken);

        if (existe)
        {
            return ResultadoRegistroCliente.Conflicto(
                "Ya existe un cliente con esta identificación.");
        }

        var telefono = new Telefono
        {
            Numero = request.Telefono.Trim(),
            TipoNumero = "Principal"
        };

        var correo = new Correo
        {
            Email = request.Correo.Trim(),
            TipoCorreo = "Principal"
        };

        var direccion = new Direccion
        {
            DistritoID = request.DistritoID,
            DireccionExacta = request.DireccionExacta.Trim()
        };

        var cliente = new Cliente
        {
            TipoClienteID = request.TipoClienteID,
            EstadoID = request.EstadoID ?? 1,
            TipoPagoID = request.TipoPagoID
        };

        int clienteId;

        if (request.TipoClienteID == 1)
        {
            if (string.IsNullOrWhiteSpace(request.Nombre) ||
                string.IsNullOrWhiteSpace(request.Apellido1))
            {
                return ResultadoRegistroCliente.Error(
                    "El nombre y el primer apellido son obligatorios.");
            }

            var persona = new Persona
            {
                Cedula = identificacion,
                Nombre = request.Nombre.Trim(),
                Apellido1 = request.Apellido1.Trim(),
                Apellido2 = request.Apellido2.Trim(),
                EstadoID = request.EstadoID ?? 1
            };

            clienteId =
                await registroClienteAD.RegistrarPersonaFisicaAsync(
                    persona,
                    telefono,
                    correo,
                    direccion,
                    cliente,
                    cancellationToken);
        }
        else
        {
            if (string.IsNullOrWhiteSpace(request.RazonSocial))
            {
                return ResultadoRegistroCliente.Error(
                    "La razón social es obligatoria.");
            }

            var empresa = new Empresa
            {
                Cedula = identificacion,
                RazonSocial = request.RazonSocial.Trim(),
                TipoClienteID = request.TipoClienteID,
                EstadoID = request.EstadoID ?? 1
            };

            clienteId =
                await registroClienteAD.RegistrarPersonaJuridicaAsync(
                    empresa,
                    telefono,
                    correo,
                    direccion,
                    cliente,
                    cancellationToken);
        }

        return ResultadoRegistroCliente.Exito(clienteId);
    }
}

public sealed class ResultadoRegistroCliente
{
    public bool EsExitoso { get; init; }

    public bool EsConflicto { get; init; }

    public int? ClienteId { get; init; }

    public string Mensaje { get; init; } = string.Empty;

    public static ResultadoRegistroCliente Exito(int clienteId) =>
        new()
        {
            EsExitoso = true,
            ClienteId = clienteId,
            Mensaje = "Cliente registrado correctamente."
        };

    public static ResultadoRegistroCliente Error(string mensaje) =>
        new()
        {
            Mensaje = mensaje
        };

    public static ResultadoRegistroCliente Conflicto(string mensaje) =>
        new()
        {
            EsConflicto = true,
            Mensaje = mensaje
        };
}