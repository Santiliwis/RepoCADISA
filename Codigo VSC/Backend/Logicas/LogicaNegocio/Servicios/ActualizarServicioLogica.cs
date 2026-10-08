using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;
using System.Globalization;

namespace SGO.CADISA.Application.LogicaNegocio.Servicios;

public sealed class ActualizarServicioLogica(
    IActualizarServicioAD actualizarServicioAD)
{
    private static readonly decimal[] ImpuestosPermitidos =
        [0m, 1m, 2m, 4m, 13m];

    public Task<Servicio?> ObtenerPorIdAsync(
        int servicioId,
        CancellationToken cancellationToken = default)
    {
        return actualizarServicioAD.ObtenerPorIdAsync(
            servicioId,
            cancellationToken);
    }
    public Task<Servicio?> ObtenerPorCodigoAsync(
    string codigo,
    CancellationToken cancellationToken = default)
    {
        var codigoNormalizado = NormalizarCodigo(codigo);

        return actualizarServicioAD.ObtenerPorCodigoAsync(
            codigoNormalizado,
            cancellationToken);
    }

    private static string NormalizarCodigo(string codigo)
    {
        var valor = codigo.Trim();

        if (int.TryParse(valor, out var numero) && numero >= 0)
            return numero.ToString("D3", CultureInfo.InvariantCulture);

        return valor;
    }

    public async Task<ResultadoActualizacionServicio> ActualizarAsync(
        int servicioId,
        ActualizarServicioRequest request,
        int usuarioId,
        CancellationToken cancellationToken = default)
    {
        var servicioActual =
            await actualizarServicioAD.ObtenerPorIdAsync(
                servicioId,
                cancellationToken);

        if (servicioActual is null)
        {
            return new ResultadoActualizacionServicio
            {
                NoEncontrado = true,
                Mensaje = "El servicio no existe."
            };
        }

        request.Descripcion =
            (request.Descripcion ?? string.Empty).Trim();

        request.UnidadCobro =
            (request.UnidadCobro ?? string.Empty).Trim();

        request.Estado =
            NormalizarEstado(request.Estado);

        var errores = Validar(request);

        if (request.CategoriaServicioID > 0)
        {
            var categoriaExiste =
                await actualizarServicioAD.ExisteCategoriaAsync(
                    request.CategoriaServicioID,
                    cancellationToken);

            if (!categoriaExiste)
            {
                errores["categoriaServicioID"] =
                    "La categoría seleccionada no existe.";
            }
        }

        int? estadoId = null;

        if (!errores.ContainsKey("estado"))
        {
            estadoId =
                await actualizarServicioAD.ObtenerEstadoServicioAsync(
                    request.Estado,
                    cancellationToken);

            if (!estadoId.HasValue)
            {
                errores["estado"] =
                    "No existe una configuración válida para el estado seleccionado.";
            }
        }

        if (errores.Count > 0)
        {
            return new ResultadoActualizacionServicio
            {
                Mensaje =
                    "Revise los datos indicados antes de guardar.",

                Errores = errores
            };
        }

        var cambios =
            await actualizarServicioAD.ActualizarAsync(
                servicioId,
                request,
                estadoId!.Value,
                usuarioId,
                cancellationToken);

        if (cambios is null)
        {
            return new ResultadoActualizacionServicio
            {
                NoEncontrado = true,
                Mensaje = "El servicio no existe."
            };
        }

        if (cambios.Count == 0)
        {
            return new ResultadoActualizacionServicio
            {
                Actualizado = true,
                Mensaje =
                    "No se detectaron cambios en el servicio.",

                Cambios = cambios
            };
        }

        return new ResultadoActualizacionServicio
        {
            Actualizado = true,

            Mensaje =
                "El servicio se actualizó correctamente.",

            Cambios = cambios
        };
    }

    private static Dictionary<string, string> Validar(
        ActualizarServicioRequest request)
    {
        var errores =
            new Dictionary<string, string>(
                StringComparer.OrdinalIgnoreCase);

        if (string.IsNullOrWhiteSpace(request.Descripcion))
        {
            errores["descripcion"] =
                "La descripción es obligatoria.";
        }
        else if (request.Descripcion.Length > 250)
        {
            errores["descripcion"] =
                "La descripción no puede exceder 250 caracteres.";
        }

        if (request.CategoriaServicioID <= 0)
        {
            errores["categoriaServicioID"] =
                "Seleccione una categoría válida.";
        }

        if (string.IsNullOrWhiteSpace(request.UnidadCobro))
        {
            errores["unidadCobro"] =
                "La unidad de cobro es obligatoria.";
        }
        else if (request.UnidadCobro.Length > 50)
        {
            errores["unidadCobro"] =
                "La unidad de cobro no puede exceder 50 caracteres.";
        }

        if (request.PrecioBase < 0)
        {
            errores["precioBase"] =
                "El precio base no puede ser negativo.";
        }

        if (!ImpuestosPermitidos.Contains(request.Impuesto))
        {
            errores["impuesto"] =
                "El impuesto debe ser 0, 1, 2, 4 o 13.";
        }

        if (request.Estado != "Activo"
            && request.Estado != "Inactivo")
        {
            errores["estado"] =
                "El estado debe ser Activo o Inactivo.";
        }

        return errores;
    }

    private static string NormalizarEstado(
        string? estado)
    {
        var valor =
            (estado ?? string.Empty).Trim();

        if (valor.Equals(
            "Activo",
            StringComparison.OrdinalIgnoreCase))
        {
            return "Activo";
        }

        if (valor.Equals(
            "Inactivo",
            StringComparison.OrdinalIgnoreCase))
        {
            return "Inactivo";
        }

        return valor;
    }
}