using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.Servicios;

public sealed class RegistroServicioLogica(
    IRegistroServicioAD registroServicioAD)
{
    private static readonly decimal[] ImpuestosPermitidos =
        [0m, 1m, 2m, 4m, 13m];

    public async Task<ResultadoRegistroServicio> RegistrarAsync(
        RegistrarServicioRequest request,
        CancellationToken cancellationToken = default)
    {
        var errores = Validar(request);

        if (errores.Count == 0)
        {
            var categoriaExiste =
                await registroServicioAD.ExisteCategoriaAsync(
                    request.CategoriaServicioID,
                    cancellationToken);

            if (!categoriaExiste)
            {
                errores["categoriaServicioID"] =
                    "La categoría seleccionada no existe.";
            }
        }

        if (errores.Count > 0)
        {
            return ResultadoRegistroServicio.ErrorConCampos(
                "Revise los datos indicados antes de guardar.",
                errores);
        }

        var codigo = request.Codigo
            .Trim()
            .ToUpperInvariant();

        var existeCodigo =
            await registroServicioAD.ExisteCodigoAsync(
                codigo,
                cancellationToken);

        if (existeCodigo)
        {
            return ResultadoRegistroServicio.Conflicto(
                "Ya existe un servicio con este código.",
                new Dictionary<string, string>
                {
                    ["codigo"] =
                        "Ya existe un servicio con este código."
                });
        }

        var estadoActivoId =
            await registroServicioAD.ObtenerEstadoActivoServicioAsync(
                cancellationToken);

        if (!estadoActivoId.HasValue)
        {
            return ResultadoRegistroServicio.ErrorConCampos(
                "No se encontró el estado Activo para Servicios.",
                new Dictionary<string, string>
                {
                    ["estado"] =
                        "No existe una configuración válida del estado Activo para Servicios."
                });
        }

        var servicio = new Servicio
        {
            Codigo = codigo,

            Nombre =
                request.Nombre.Trim(),

            Descripcion =
                request.Descripcion.Trim(),

            CategoriaServicioID =
                request.CategoriaServicioID,

            UnidadCobro =
                request.UnidadCobro.Trim(),

            PrecioBase =
                request.PrecioBase,

            Impuesto =
                request.Impuesto,

            EstadoID =
                estadoActivoId.Value
        };

        var servicioId =
            await registroServicioAD.RegistrarAsync(
                servicio,
                cancellationToken);

        return ResultadoRegistroServicio.Exito(
            servicioId);
    }

    private static Dictionary<string, string> Validar(
        RegistrarServicioRequest request)
    {
        var errores =
            new Dictionary<string, string>(
                StringComparer.OrdinalIgnoreCase);

        if (string.IsNullOrWhiteSpace(request.Codigo))
        {
            errores["codigo"] =
                "El código es obligatorio.";
        }
        else if (request.Codigo.Trim().Length > 30)
        {
            errores["codigo"] =
                "El código no puede exceder 30 caracteres.";
        }

        if (string.IsNullOrWhiteSpace(request.Nombre))
        {
            errores["nombre"] =
                "El nombre es obligatorio.";
        }
        else if (request.Nombre.Trim().Length > 100)
        {
            errores["nombre"] =
                "El nombre no puede exceder 100 caracteres.";
        }

        if (string.IsNullOrWhiteSpace(request.Descripcion))
        {
            errores["descripcion"] =
                "La descripción es obligatoria.";
        }
        else if (request.Descripcion.Trim().Length > 250)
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
        else if (request.UnidadCobro.Trim().Length > 50)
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

        return errores;
    }
}

public sealed class ResultadoRegistroServicio
{
    public bool EsExitoso { get; init; }

    public bool EsConflicto { get; init; }

    public int? ServicioId { get; init; }

    public string Mensaje { get; init; } =
        string.Empty;

    public Dictionary<string, string> Errores { get; init; } =
        new();

    public static ResultadoRegistroServicio Exito(
        int servicioId)
    {
        return new ResultadoRegistroServicio
        {
            EsExitoso = true,
            ServicioId = servicioId,
            Mensaje =
                "Servicio registrado correctamente y habilitado para nuevas órdenes."
        };
    }

    public static ResultadoRegistroServicio ErrorConCampos(
        string mensaje,
        Dictionary<string, string> errores)
    {
        return new ResultadoRegistroServicio
        {
            Mensaje = mensaje,
            Errores = errores
        };
    }

    public static ResultadoRegistroServicio Conflicto(
        string mensaje,
        Dictionary<string, string> errores)
    {
        return new ResultadoRegistroServicio
        {
            EsConflicto = true,
            Mensaje = mensaje,
            Errores = errores
        };
    }
}