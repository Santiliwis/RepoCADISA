using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.Clientes.Validaciones;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.Logicas;

public sealed class RegistroClienteLogica(
    IRegistroClienteAD registroClienteAD)
{
    public async Task<ResultadoRegistroCliente> RegistrarAsync(
        RegistrarClienteRequest request,
        CancellationToken cancellationToken = default)
    {
        var errores = Validar(request);

        if (errores.Count == 0)
        {
            var distritoExiste = await registroClienteAD.ExisteDistritoAsync(
                request.DistritoID, cancellationToken);

            if (!distritoExiste)
                errores["distritoID"] = "El distrito seleccionado no existe.";

            var tipoPagoExiste = await registroClienteAD.ExisteTipoPagoAsync(
                request.TipoPagoID, cancellationToken);

            if (!tipoPagoExiste)
                errores["tipoPagoID"] = "La condición de pago seleccionada no existe.";
        }

        if (errores.Count > 0)
        {
            return ResultadoRegistroCliente.ErrorConCampos(
                "Revise los datos indicados antes de guardar.",
                errores);
        }

        var identificacion = (request.Cedula ?? string.Empty).Trim();

        var existe = await registroClienteAD.ExisteClientePorIdentificacionAsync(
            identificacion,
            request.TipoClienteID,
            cancellationToken);

        if (existe)
        {
            return ResultadoRegistroCliente.Conflicto(
                "Ya existe un cliente con esta identificación.");
        }

        // Un cliente nuevo queda Activo (categoría Cliente). El estado no lo decide el formulario.
        var estadoActivoId = await registroClienteAD.ObtenerEstadoActivoClienteAsync(cancellationToken);
        if (estadoActivoId is null)
        {
            return ResultadoRegistroCliente.Error(
                "No se encontró el estado Activo de clientes. Ejecute Codigo BD\\Actualizar-BaseDatos.ps1.");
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
            EstadoID = estadoActivoId.Value,
            TipoPagoID = request.TipoPagoID
        };

        int clienteId;

        if (request.TipoClienteID == 1)
        {
            var persona = new Persona
            {
                Cedula = identificacion,
                Nombre = request.Nombre.Trim(),
                Apellido1 = request.Apellido1.Trim(),
                Apellido2 = (request.Apellido2 ?? string.Empty).Trim(),
                EstadoID = estadoActivoId.Value
            };

            clienteId = await registroClienteAD.RegistrarPersonaFisicaAsync(
                persona, telefono, correo, direccion, cliente, cancellationToken);
        }
        else
        {
            var empresa = new Empresa
            {
                Cedula = identificacion,
                RazonSocial = request.RazonSocial.Trim(),
                TipoClienteID = request.TipoClienteID,
                EstadoID = estadoActivoId.Value
            };

            clienteId = await registroClienteAD.RegistrarPersonaJuridicaAsync(
                empresa, telefono, correo, direccion, cliente, cancellationToken);
        }

        return ResultadoRegistroCliente.Exito(clienteId);
    }

    private static Dictionary<string, string> Validar(RegistrarClienteRequest request)
    {
        var errores = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);

        if (request.TipoClienteID is not 1 and not 2)
            errores["tipoClienteID"] = "Seleccione un tipo de cliente válido.";

        if (request.TipoClienteID == 1 && !ValidacionesCliente.EsCedulaFisicaValida(request.Cedula))
            errores["cedula"] = $"La cédula de persona física debe tener {ValidacionesCliente.LongitudCedulaFisica} dígitos.";
        else if (request.TipoClienteID == 2 && !ValidacionesCliente.EsCedulaJuridicaValida(request.Cedula))
            errores["cedula"] = $"La cédula jurídica debe tener {ValidacionesCliente.LongitudCedulaJuridica} dígitos.";

        if (request.TipoClienteID == 1)
        {
            if (!ValidacionesCliente.EsTextoObligatorioValido(request.Nombre, ValidacionesCliente.LongitudMaxNombre))
                errores["nombre"] = $"El nombre es obligatorio y no puede exceder {ValidacionesCliente.LongitudMaxNombre} caracteres.";

            if (!ValidacionesCliente.EsTextoObligatorioValido(request.Apellido1, ValidacionesCliente.LongitudMaxApellido))
                errores["apellido1"] = $"El primer apellido es obligatorio y no puede exceder {ValidacionesCliente.LongitudMaxApellido} caracteres.";

            if (!ValidacionesCliente.EsTextoOpcionalValido(request.Apellido2, ValidacionesCliente.LongitudMaxApellido))
                errores["apellido2"] = $"El segundo apellido no puede exceder {ValidacionesCliente.LongitudMaxApellido} caracteres.";
        }
        else
        {
            if (!ValidacionesCliente.EsTextoObligatorioValido(request.RazonSocial, ValidacionesCliente.LongitudMaxRazonSocial))
                errores["razonSocial"] = $"La razón social es obligatoria y no puede exceder {ValidacionesCliente.LongitudMaxRazonSocial} caracteres.";
        }

        if (!ValidacionesCliente.EsTelefonoValido(request.Telefono))
            errores["telefono"] = $"El teléfono debe tener {ValidacionesCliente.LongitudTelefono} dígitos.";

        if (!ValidacionesCliente.EsCorreoValido(request.Correo))
            errores["correo"] = "Ingrese un correo válido, por ejemplo nombre@dominio.com.";

        if (request.DistritoID <= 0)
            errores["distritoID"] = "Seleccione un distrito válido.";

        if (!ValidacionesCliente.EsTextoObligatorioValido(request.DireccionExacta, ValidacionesCliente.LongitudMaxDireccion))
            errores["direccionExacta"] = $"La dirección es obligatoria y no puede exceder {ValidacionesCliente.LongitudMaxDireccion} caracteres.";

        if (request.TipoPagoID <= 0)
            errores["tipoPagoID"] = "Seleccione una condición de pago válida.";

        return errores;
    }
}

public sealed class ResultadoRegistroCliente
{
    public bool EsExitoso { get; init; }
    public bool EsConflicto { get; init; }
    public int? ClienteId { get; init; }
    public string Mensaje { get; init; } = string.Empty;
    public Dictionary<string, string> Errores { get; init; } = new();

    public static ResultadoRegistroCliente Exito(int clienteId) =>
        new() { EsExitoso = true, ClienteId = clienteId, Mensaje = "Cliente registrado correctamente." };

    public static ResultadoRegistroCliente Error(string mensaje) =>
        new() { Mensaje = mensaje };

    public static ResultadoRegistroCliente ErrorConCampos(string mensaje, Dictionary<string, string> errores) =>
        new() { Mensaje = mensaje, Errores = errores };

    public static ResultadoRegistroCliente Conflicto(string mensaje) =>
        new() { EsConflicto = true, Mensaje = mensaje };
}
