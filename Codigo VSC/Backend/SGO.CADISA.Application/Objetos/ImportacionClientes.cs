using System.Globalization;
using System.IO.Compression;
using System.Text;
using System.Xml;
using System.Xml.Linq;
using SGO.CADISA.Application.LogicaNegocio.Clientes.Validaciones;

namespace SGO.CADISA.Application.Objetos;

// RM-10-01: importación controlada de clientes históricos desde Excel (.xlsx).
public enum EstadoFilaImportacion
{
    Valida,
    Duplicada,
    Error,
    Advertencia,
}

public sealed record ErrorCampoImportacion(
    int Fila,
    string Campo,
    string Valor,
    string Mensaje);

public sealed record FilaImportacionCliente(
    int Fila,
    EstadoFilaImportacion Estado,
    string TipoCliente,
    string Identificacion,
    string Nombre,
    string Telefono,
    string Correo,
    string Ubicacion,
    string CondicionPago,
    string Detalle);

public sealed record ResumenImportacionClientes(
    string Usuario,
    DateTimeOffset Fecha,
    int TotalFilas,
    int Importadas,
    int DuplicadasOmitidas,
    int ConError);

public sealed record ResultadoImportacionClientes(
    string NombreArchivo,
    int TotalFilas,
    int FilasValidas,
    int FilasDuplicadas,
    int FilasConError,
    IReadOnlyList<string> ColumnasFaltantes,
    bool TieneErroresCriticos,
    bool PuedeImportar,
    string Mensaje,
    IReadOnlyList<FilaImportacionCliente> Filas,
    IReadOnlyList<ErrorCampoImportacion> Errores,
    string? ReporteErroresBase64,
    ResumenImportacionClientes? Resumen = null);

public sealed record DistritoCatalogoImportacion(
    int DistritoId,
    string Provincia,
    string Canton,
    string Distrito);

public sealed record TipoPagoCatalogoImportacion(
    int TipoPagoId,
    string Descripcion);

public sealed record CatalogosImportacionClientes(
    IReadOnlySet<string> IdentificacionesExistentes,
    IReadOnlyList<DistritoCatalogoImportacion> Distritos,
    IReadOnlyList<TipoPagoCatalogoImportacion> TiposPago);

public sealed record FilaClienteParaInsertar(
    int Fila,
    int TipoClienteId,
    string Identificacion,
    string Nombre,
    string Apellido1,
    string Apellido2,
    string RazonSocial,
    string Telefono,
    string Correo,
    int DistritoId,
    string DireccionExacta,
    int TipoPagoId);

public sealed record EvaluacionLoteClientes(
    ResultadoImportacionClientes Resultado,
    IReadOnlyList<FilaClienteParaInsertar> FilasParaInsertar);

public static class ReglasImportacionClientes
{
    public const int TamanoMaximoBytes = 5 * 1024 * 1024;
    public const int MaximoFilasPorLote = 2000;
    public const int LongitudMaxCorreoTabla = 150;

    public static readonly IReadOnlyList<string> ColumnasObligatorias =
    [
        "TipoCliente",
        "Identificacion",
        "Nombre",
        "PrimerApellido",
        "SegundoApellido",
        "RazonSocial",
        "Telefono",
        "Correo",
        "Provincia",
        "Canton",
        "Distrito",
        "DireccionExacta",
        "CondicionPago",
    ];

    private static readonly XNamespace NsMain = "http://schemas.openxmlformats.org/spreadsheetml/2006/main";
    private static readonly XNamespace NsRels = "http://schemas.openxmlformats.org/package/2006/relationships";
    private static readonly XNamespace NsContentTypes = "http://schemas.openxmlformats.org/package/2006/content-types";

    public static byte[] GenerarPlantillaExcel()
    {
        string[][] filas =
        [
            [.. ColumnasObligatorias],
            [
                "Persona física",
                "105550666",
                "Elena",
                "Mora",
                "Solís",
                "",
                "88112233",
                "elena.mora@ejemplo.cr",
                "San José",
                "San José",
                "Carmen",
                "Del parque Morazán 200 m norte, edificio azul",
                "Contado",
            ],
            [
                "Persona jurídica",
                "3101555666",
                "",
                "",
                "",
                "Inversiones del Valle S. A.",
                "22334455",
                "contacto@valle.cr",
                "Heredia",
                "Heredia",
                "Heredia",
                "Zona Franca Metropolitana, bodega 4",
                "Crédito",
            ],
        ];

        return ConstruirArchivoExcel("Clientes", filas);
    }

    public static byte[] GenerarReporteErroresExcel(
        IReadOnlyList<ErrorCampoImportacion> errores,
        IReadOnlyList<FilaImportacionCliente> filas)
    {
        List<string[]> tabla =
        [
            ["Fila", "Estado", "Campo", "Valor", "Detalle"],
        ];

        foreach (var error in errores)
        {
            tabla.Add([
                error.Fila.ToString(CultureInfo.InvariantCulture),
                "Error",
                error.Campo,
                error.Valor,
                error.Mensaje,
            ]);
        }

        foreach (var duplicada in filas.Where(f => f.Estado == EstadoFilaImportacion.Duplicada))
        {
            tabla.Add([
                duplicada.Fila.ToString(CultureInfo.InvariantCulture),
                "Duplicada",
                "Identificacion",
                duplicada.Identificacion,
                duplicada.Detalle,
            ]);
        }

        return ConstruirArchivoExcel("Reporte", tabla);
    }

    public static EvaluacionLoteClientes Evaluar(
        string nombreArchivo,
        ReadOnlySpan<byte> contenido,
        CatalogosImportacionClientes catalogos)
    {
        var nombreLimpio = string.IsNullOrWhiteSpace(nombreArchivo) ? "clientes.xlsx" : Path.GetFileName(nombreArchivo);

        if (!nombreLimpio.EndsWith(".xlsx", StringComparison.OrdinalIgnoreCase))
        {
            return ErrorArchivo(nombreLimpio, "Archivo", "El archivo debe tener extensión .xlsx.");
        }

        if (contenido.IsEmpty)
        {
            return ErrorArchivo(nombreLimpio, "Archivo", "El archivo está vacío.");
        }

        if (contenido.Length > TamanoMaximoBytes)
        {
            return ErrorArchivo(nombreLimpio, "Archivo", "El archivo supera el tamaño máximo permitido de 5 MB.");
        }

        List<(int NumeroFila, IReadOnlyList<string> Celdas)> filasCrudas;
        try
        {
            filasCrudas = LeerHojaExcel(contenido);
        }
        catch (InvalidDataException ex)
        {
            return ErrorArchivo(nombreLimpio, "Archivo", ex.Message);
        }

        if (filasCrudas.Count == 0)
        {
            return ErrorArchivo(nombreLimpio, "Encabezados", "El archivo Excel no contiene filas.");
        }

        var encabezado = filasCrudas[0].Celdas;
        var mapaColumnas = MapearColumnas(encabezado);
        var faltantes = ColumnasObligatorias
            .Where(col => !mapaColumnas.ContainsKey(col))
            .ToList();

        var errores = new List<ErrorCampoImportacion>();
        var filasResultado = new List<FilaImportacionCliente>();
        var filasParaInsertar = new List<FilaClienteParaInsertar>();

        if (faltantes.Count > 0)
        {
            foreach (var col in faltantes)
            {
                errores.Add(new ErrorCampoImportacion(
                    1,
                    col,
                    string.Empty,
                    $"Falta la columna obligatoria «{col}» en la plantilla autorizada."));
            }

            var reporteFaltantes = Convert.ToBase64String(GenerarReporteErroresExcel(errores, filasResultado));
            var mensajeFaltantes = $"Al archivo le faltan columnas obligatorias: {string.Join(", ", faltantes)}.";

            return new EvaluacionLoteClientes(
                new ResultadoImportacionClientes(
                    nombreLimpio,
                    0,
                    0,
                    0,
                    0,
                    faltantes,
                    TieneErroresCriticos: true,
                    PuedeImportar: false,
                    mensajeFaltantes,
                    filasResultado,
                    errores,
                    reporteFaltantes),
                filasParaInsertar);
        }

        var filasDatos = filasCrudas
            .Skip(1)
            .Where(f => f.Celdas.Any(c => !string.IsNullOrWhiteSpace(c)))
            .ToList();

        if (filasDatos.Count == 0)
        {
            return ErrorArchivo(nombreLimpio, "Datos", "El archivo no contiene filas de clientes para validar.");
        }

        if (filasDatos.Count > MaximoFilasPorLote)
        {
            return ErrorArchivo(
                nombreLimpio,
                "Datos",
                $"El archivo contiene {filasDatos.Count} filas; el máximo por lote es {MaximoFilasPorLote}.");
        }

        var vistasEnArchivo = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);

        foreach (var (numeroFila, celdas) in filasDatos)
        {
            string Celda(string columna)
            {
                var idx = mapaColumnas[columna];
                return idx >= 0 && idx < celdas.Count ? celdas[idx].Trim() : string.Empty;
            }

            var tipoTexto = Celda("TipoCliente");
            var identificacionTexto = Celda("Identificacion");
            var nombre = Celda("Nombre");
            var primerApellido = Celda("PrimerApellido");
            var segundoApellido = Celda("SegundoApellido");
            var razonSocial = Celda("RazonSocial");
            var telefonoTexto = Celda("Telefono");
            var correo = Celda("Correo");
            var provincia = Celda("Provincia");
            var canton = Celda("Canton");
            var distrito = Celda("Distrito");
            var direccionExacta = Celda("DireccionExacta");
            var condicionPago = Celda("CondicionPago");

            var erroresFila = new List<ErrorCampoImportacion>();
            var advertenciasFila = new List<string>();

            var tipoClienteId = InterpretarTipoCliente(tipoTexto);
            if (tipoClienteId is null)
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "TipoCliente",
                    tipoTexto,
                    "Indique «Persona física» o «Persona jurídica»."));
            }

            var identificacionLimpia = LimpiarGuionesYEspacios(identificacionTexto);
            if (string.IsNullOrEmpty(identificacionLimpia) || !identificacionLimpia.All(char.IsDigit))
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "Identificacion",
                    identificacionTexto,
                    "La identificación es obligatoria y debe contener únicamente dígitos."));
            }
            else if (tipoClienteId == 1 && identificacionLimpia.Length != ValidacionesCliente.LongitudCedulaFisica)
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "Identificacion",
                    identificacionTexto,
                    $"La cédula de persona física debe tener {ValidacionesCliente.LongitudCedulaFisica} dígitos."));
            }
            else if (tipoClienteId == 1 && (identificacionLimpia[0] == '0' || TodosDigitosIguales(identificacionLimpia)))
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "Identificacion",
                    identificacionTexto,
                    "La cédula de persona física no es válida (no puede iniciar con 0 ni repetir el mismo dígito)."));
            }
            else if (tipoClienteId == 2 && identificacionLimpia.Length != ValidacionesCliente.LongitudCedulaJuridica)
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "Identificacion",
                    identificacionTexto,
                    $"La cédula jurídica debe tener {ValidacionesCliente.LongitudCedulaJuridica} dígitos."));
            }
            else if (tipoClienteId == 2 && (identificacionLimpia[0] != '3' || TodosDigitosIguales(identificacionLimpia)))
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "Identificacion",
                    identificacionTexto,
                    "La cédula jurídica de Costa Rica debe iniciar con 3 y no repetir el mismo dígito."));
            }

            if (tipoClienteId == 1)
            {
                if (!ValidacionesCliente.EsTextoObligatorioValido(nombre, ValidacionesCliente.LongitudMaxNombre)
                    || !EsNombrePersonaValido(nombre))
                {
                    erroresFila.Add(new ErrorCampoImportacion(
                        numeroFila,
                        "Nombre",
                        nombre,
                        $"El nombre es obligatorio, no admite números ni fórmulas y no puede exceder {ValidacionesCliente.LongitudMaxNombre} caracteres."));
                }

                if (!ValidacionesCliente.EsTextoObligatorioValido(primerApellido, ValidacionesCliente.LongitudMaxApellido)
                    || !EsNombrePersonaValido(primerApellido))
                {
                    erroresFila.Add(new ErrorCampoImportacion(
                        numeroFila,
                        "PrimerApellido",
                        primerApellido,
                        $"El primer apellido es obligatorio, no admite números ni fórmulas y no puede exceder {ValidacionesCliente.LongitudMaxApellido} caracteres."));
                }

                if (!ValidacionesCliente.EsTextoOpcionalValido(segundoApellido, ValidacionesCliente.LongitudMaxApellido)
                    || (!string.IsNullOrWhiteSpace(segundoApellido) && !EsNombrePersonaValido(segundoApellido)))
                {
                    erroresFila.Add(new ErrorCampoImportacion(
                        numeroFila,
                        "SegundoApellido",
                        segundoApellido,
                        $"El segundo apellido no admite números ni fórmulas y no puede exceder {ValidacionesCliente.LongitudMaxApellido} caracteres."));
                }

                if (!string.IsNullOrWhiteSpace(razonSocial))
                {
                    erroresFila.Add(new ErrorCampoImportacion(
                        numeroFila,
                        "RazonSocial",
                        razonSocial,
                        "Una persona física no debe incluir razón social."));
                }
            }
            else if (tipoClienteId == 2)
            {
                if (!ValidacionesCliente.EsTextoObligatorioValido(razonSocial, ValidacionesCliente.LongitudMaxRazonSocial)
                    || IniciaConFormula(razonSocial))
                {
                    erroresFila.Add(new ErrorCampoImportacion(
                        numeroFila,
                        "RazonSocial",
                        razonSocial,
                        $"La razón social es obligatoria, no puede iniciar con caracteres de fórmula y no puede exceder {ValidacionesCliente.LongitudMaxRazonSocial} caracteres."));
                }

                if (!string.IsNullOrWhiteSpace(nombre)
                    || !string.IsNullOrWhiteSpace(primerApellido)
                    || !string.IsNullOrWhiteSpace(segundoApellido))
                {
                    erroresFila.Add(new ErrorCampoImportacion(
                        numeroFila,
                        "Nombre",
                        string.Join(" ", new[] { nombre, primerApellido, segundoApellido }.Where(s => !string.IsNullOrWhiteSpace(s))),
                        "Una persona jurídica no debe incluir nombre ni apellidos personales; use únicamente Razón Social."));
                }
            }

            var telefonoLimpio = LimpiarGuionesYEspacios(telefonoTexto);
            if (string.IsNullOrEmpty(telefonoLimpio)
                || !telefonoLimpio.All(char.IsDigit)
                || telefonoLimpio.Length != ValidacionesCliente.LongitudTelefono
                || !EsTelefonoCostaRicaValido(telefonoLimpio))
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "Telefono",
                    telefonoTexto,
                    $"El teléfono debe tener {ValidacionesCliente.LongitudTelefono} dígitos e iniciar con 2, 4, 5, 6, 7 u 8."));
            }

            if (!ValidacionesCliente.EsCorreoValido(correo) || correo.Length > LongitudMaxCorreoTabla)
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "Correo",
                    correo,
                    "Ingrese un correo electrónico válido (máximo 150 caracteres)."));
            }

            var distritoId = ResolverDistrito(provincia, canton, distrito, catalogos.Distritos, numeroFila, erroresFila, advertenciasFila);

            if (!ValidacionesCliente.EsTextoObligatorioValido(direccionExacta, ValidacionesCliente.LongitudMaxDireccion)
                || IniciaConFormula(direccionExacta))
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "DireccionExacta",
                    direccionExacta,
                    $"La dirección exacta es obligatoria, no puede iniciar con caracteres de fórmula y no puede exceder {ValidacionesCliente.LongitudMaxDireccion} caracteres."));
            }

            var tipoPagoMatch = ResolverTipoPago(condicionPago, catalogos.TiposPago);
            if (tipoPagoMatch is null)
            {
                erroresFila.Add(new ErrorCampoImportacion(
                    numeroFila,
                    "CondicionPago",
                    condicionPago,
                    "Condición de pago no válida. Use Contado o Crédito."));
            }

            var nombreMostrar = tipoClienteId == 2
                ? razonSocial
                : string.Join(" ", new[] { nombre, primerApellido, segundoApellido }.Where(s => !string.IsNullOrWhiteSpace(s)));
            var tipoMostrar = tipoClienteId == 2 ? "Persona jurídica" : tipoClienteId == 1 ? "Persona física" : tipoTexto;
            var ubicacionMostrar = string.Join(", ", new[] { provincia, canton, distrito }.Where(s => !string.IsNullOrWhiteSpace(s)));

            if (erroresFila.Count > 0)
            {
                errores.AddRange(erroresFila);
                filasResultado.Add(new FilaImportacionCliente(
                    numeroFila,
                    EstadoFilaImportacion.Error,
                    tipoMostrar,
                    identificacionTexto,
                    nombreMostrar,
                    telefonoTexto,
                    correo,
                    ubicacionMostrar,
                    condicionPago,
                    string.Join(" ", erroresFila.Select(e => $"{e.Campo}: {e.Mensaje}"))));
                continue;
            }

            if (catalogos.IdentificacionesExistentes.Contains(identificacionLimpia))
            {
                filasResultado.Add(new FilaImportacionCliente(
                    numeroFila,
                    EstadoFilaImportacion.Duplicada,
                    tipoMostrar,
                    identificacionLimpia,
                    nombreMostrar,
                    telefonoLimpio,
                    correo,
                    ubicacionMostrar,
                    tipoPagoMatch!.Descripcion,
                    "Ya existe un cliente con esta identificación en el sistema."));
                continue;
            }

            if (vistasEnArchivo.TryGetValue(identificacionLimpia, out var filaPrevia))
            {
                filasResultado.Add(new FilaImportacionCliente(
                    numeroFila,
                    EstadoFilaImportacion.Duplicada,
                    tipoMostrar,
                    identificacionLimpia,
                    nombreMostrar,
                    telefonoLimpio,
                    correo,
                    ubicacionMostrar,
                    tipoPagoMatch!.Descripcion,
                    $"Identificación repetida dentro del mismo archivo (fila {filaPrevia})."));
                continue;
            }

            vistasEnArchivo[identificacionLimpia] = numeroFila;

            var estadoFinal = advertenciasFila.Count > 0
                ? EstadoFilaImportacion.Advertencia
                : EstadoFilaImportacion.Valida;
            var detalleFinal = advertenciasFila.Count > 0
                ? string.Join(" ", advertenciasFila)
                : "Lista para importar.";

            filasResultado.Add(new FilaImportacionCliente(
                numeroFila,
                estadoFinal,
                tipoMostrar,
                identificacionLimpia,
                nombreMostrar,
                telefonoLimpio,
                correo,
                ubicacionMostrar,
                tipoPagoMatch!.Descripcion,
                detalleFinal));

            filasParaInsertar.Add(new FilaClienteParaInsertar(
                numeroFila,
                tipoClienteId!.Value,
                identificacionLimpia,
                tipoClienteId == 1 ? nombre : string.Empty,
                tipoClienteId == 1 ? primerApellido : string.Empty,
                tipoClienteId == 1 ? segundoApellido : string.Empty,
                tipoClienteId == 2 ? razonSocial : string.Empty,
                telefonoLimpio,
                correo,
                distritoId!.Value,
                direccionExacta,
                tipoPagoMatch.TipoPagoId));
        }

        var validas = filasResultado.Count(f =>
            f.Estado is EstadoFilaImportacion.Valida or EstadoFilaImportacion.Advertencia);
        var duplicadas = filasResultado.Count(f => f.Estado == EstadoFilaImportacion.Duplicada);
        var conError = filasResultado.Count(f => f.Estado == EstadoFilaImportacion.Error);
        var tieneErroresCriticos = conError > 0;
        var puedeImportar = !tieneErroresCriticos && validas > 0;

        var reporteBase64 = (errores.Count > 0 || duplicadas > 0)
            ? Convert.ToBase64String(GenerarReporteErroresExcel(errores, filasResultado))
            : null;

        var mensaje = tieneErroresCriticos
            ? $"El archivo tiene {conError} fila(s) con error. Corríjalas antes de importar."
            : validas == 0
                ? "No hay filas nuevas para importar (todas están duplicadas)."
                : $"Prevalidación lista: {validas} fila(s) válida(s) y {duplicadas} duplicada(s).";

        return new EvaluacionLoteClientes(
            new ResultadoImportacionClientes(
                nombreLimpio,
                filasResultado.Count,
                validas,
                duplicadas,
                conError,
                faltantes,
                tieneErroresCriticos,
                puedeImportar,
                mensaje,
                filasResultado,
                errores,
                reporteBase64),
            filasParaInsertar);
    }

    private static EvaluacionLoteClientes ErrorArchivo(string nombreArchivo, string campo, string mensaje)
    {
        ErrorCampoImportacion[] errores = [new(1, campo, string.Empty, mensaje)];
        var reporte = Convert.ToBase64String(GenerarReporteErroresExcel(errores, []));
        return new EvaluacionLoteClientes(
            new ResultadoImportacionClientes(
                nombreArchivo,
                0,
                0,
                0,
                0,
                [],
                TieneErroresCriticos: true,
                PuedeImportar: false,
                mensaje,
                [],
                errores,
                reporte),
            []);
    }

    private static int? ResolverDistrito(
        string provincia,
        string canton,
        string distrito,
        IReadOnlyList<DistritoCatalogoImportacion> catalogo,
        int numeroFila,
        List<ErrorCampoImportacion> erroresFila,
        List<string> advertenciasFila)
    {
        if (string.IsNullOrWhiteSpace(provincia))
        {
            erroresFila.Add(new ErrorCampoImportacion(numeroFila, "Provincia", provincia, "La provincia es obligatoria."));
            return null;
        }

        if (string.IsNullOrWhiteSpace(canton))
        {
            erroresFila.Add(new ErrorCampoImportacion(numeroFila, "Canton", canton, "El cantón es obligatorio."));
            return null;
        }

        if (string.IsNullOrWhiteSpace(distrito))
        {
            erroresFila.Add(new ErrorCampoImportacion(numeroFila, "Distrito", distrito, "El distrito es obligatorio."));
            return null;
        }

        var provNorm = NormalizarClave(provincia);
        var enProvincia = catalogo.Where(d => NormalizarClave(d.Provincia) == provNorm).ToList();
        if (enProvincia.Count == 0)
        {
            erroresFila.Add(new ErrorCampoImportacion(
                numeroFila,
                "Provincia",
                provincia,
                $"La provincia «{provincia}» no existe en el catálogo."));
            return null;
        }

        var cantonNorm = NormalizarClave(canton);
        var enCanton = enProvincia
            .Where(d => NormalizarClave(d.Canton) == cantonNorm
                     || (cantonNorm == "central" && NormalizarClave(d.Canton) == provNorm))
            .ToList();
        if (enCanton.Count == 0)
        {
            var cantonFallback = enProvincia[0].Canton;
            enCanton = enProvincia.Where(d => d.Canton == cantonFallback).ToList();
            advertenciasFila.Add(
                $"El cantón «{canton}» no pertenece a la provincia «{provincia}»; se asignó «{cantonFallback}».");
        }

        var distNorm = NormalizarClave(distrito);
        var encontrado = enCanton.FirstOrDefault(d => NormalizarClave(d.Distrito) == distNorm);
        if (encontrado is null)
        {
            encontrado = enCanton[0];
            advertenciasFila.Add(
                $"El distrito «{distrito}» no pertenece al cantón «{encontrado.Canton}»; se asignó «{encontrado.Distrito}».");
        }

        return encontrado.DistritoId;
    }

    private static TipoPagoCatalogoImportacion? ResolverTipoPago(
        string condicionPago,
        IReadOnlyList<TipoPagoCatalogoImportacion> tiposPago)
    {
        if (string.IsNullOrWhiteSpace(condicionPago))
            return null;

        var clave = NormalizarClave(condicionPago);
        return tiposPago.FirstOrDefault(t => NormalizarClave(t.Descripcion) == clave);
    }

    private static int? InterpretarTipoCliente(string valor)
    {
        var clave = NormalizarClave(valor);
        return clave switch
        {
            "1" or "fisica" or "personafisica" => 1,
            "2" or "juridica" or "personajuridica" or "empresa" => 2,
            _ => null,
        };
    }

    private static string LimpiarGuionesYEspacios(string valor)
        => valor.Replace("-", string.Empty, StringComparison.Ordinal)
                .Replace(" ", string.Empty, StringComparison.Ordinal)
                .Trim();

    private static bool TodosDigitosIguales(string digitos)
        => digitos.Length > 0 && digitos.All(ch => ch == digitos[0]);

    private static bool EsTelefonoCostaRicaValido(string telefono)
        => telefono.Length == ValidacionesCliente.LongitudTelefono
           && telefono[0] is '2' or '4' or '5' or '6' or '7' or '8'
           && !TodosDigitosIguales(telefono);

    private static bool IniciaConFormula(string valor)
        => valor.Length > 0 && valor[0] is '=' or '+' or '-' or '@';

    private static bool EsNombrePersonaValido(string valor)
        => !string.IsNullOrWhiteSpace(valor)
           && !IniciaConFormula(valor)
           && valor.All(ch => char.IsLetter(ch) || ch is ' ' or '-' or '\'' or '.' or '’');

    private static Dictionary<string, int> MapearColumnas(IReadOnlyList<string> encabezados)
    {
        var mapa = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);

        for (var i = 0; i < encabezados.Count; i++)
        {
            var canonico = NombreCanonicoColumna(encabezados[i]);
            if (canonico is not null && !mapa.ContainsKey(canonico))
            {
                mapa[canonico] = i;
            }
        }

        return mapa;
    }

    private static string? NombreCanonicoColumna(string encabezado) => NormalizarClave(encabezado) switch
    {
        "tipocliente" or "tipodecliente" or "tipo" => "TipoCliente",
        "identificacion" or "cedula" or "cedulajuridica" => "Identificacion",
        "nombre" or "nombres" => "Nombre",
        "primerapellido" or "apellido1" => "PrimerApellido",
        "segundoapellido" or "apellido2" => "SegundoApellido",
        "razonsocial" or "empresa" => "RazonSocial",
        "telefono" or "numerotelefono" or "celular" => "Telefono",
        "correo" or "correoelectronico" or "email" => "Correo",
        "provincia" => "Provincia",
        "canton" => "Canton",
        "distrito" => "Distrito",
        "direccionexacta" or "direccion" or "senas" => "DireccionExacta",
        "condicionpago" or "condiciondepago" or "tipopago" => "CondicionPago",
        _ => null,
    };

    public static string NormalizarClave(string? texto)
    {
        if (string.IsNullOrWhiteSpace(texto))
            return string.Empty;

        var descompuesto = texto.Trim().Normalize(NormalizationForm.FormD);
        var sb = new StringBuilder(descompuesto.Length);

        foreach (var ch in descompuesto)
        {
            var cat = CharUnicodeInfo.GetUnicodeCategory(ch);
            if (cat == UnicodeCategory.NonSpacingMark)
                continue;

            if (char.IsLetterOrDigit(ch))
                sb.Append(char.ToLowerInvariant(ch));
        }

        return sb.ToString();
    }

    private static List<(int NumeroFila, IReadOnlyList<string> Celdas)> LeerHojaExcel(ReadOnlySpan<byte> contenido)
    {
        using var memoria = new MemoryStream(contenido.ToArray(), writable: false);
        ZipArchive archivo;
        try
        {
            archivo = new ZipArchive(memoria, ZipArchiveMode.Read, leaveOpen: true);
        }
        catch (Exception)
        {
            throw new InvalidDataException("El archivo no es un libro de Excel (.xlsx) válido.");
        }

        using (archivo)
        {
            var textosCompartidos = LeerTextosCompartidos(archivo);
            var entradaHoja = archivo.GetEntry("xl/worksheets/sheet1.xml")
                ?? archivo.Entries
                    .Where(e => e.FullName.StartsWith("xl/worksheets/sheet", StringComparison.OrdinalIgnoreCase)
                             && e.FullName.EndsWith(".xml", StringComparison.OrdinalIgnoreCase))
                    .OrderBy(e => e.FullName, StringComparer.OrdinalIgnoreCase)
                    .FirstOrDefault()
                ?? throw new InvalidDataException("El archivo Excel no contiene hojas de trabajo.");

            var docHoja = CargarXmlSeguro(entradaHoja);
            var filasXml = docHoja.Descendants(NsMain + "row");
            var resultado = new List<(int NumeroFila, IReadOnlyList<string> Celdas)>();
            var indiceFilaSecuencial = 0;

            foreach (var filaXml in filasXml)
            {
                indiceFilaSecuencial++;
                var numFila = int.TryParse(filaXml.Attribute("r")?.Value, NumberStyles.None, CultureInfo.InvariantCulture, out var r)
                    ? r
                    : indiceFilaSecuencial;

                var celdasPorColumna = new Dictionary<int, string>();
                var colSecuencial = 0;
                var maxCol = -1;

                foreach (var celdaXml in filaXml.Elements(NsMain + "c"))
                {
                    var refCelda = celdaXml.Attribute("r")?.Value;
                    var indiceCol = IndiceColumnaDesdeReferencia(refCelda) ?? colSecuencial;
                    colSecuencial = indiceCol + 1;
                    if (indiceCol > maxCol)
                        maxCol = indiceCol;

                    celdasPorColumna[indiceCol] = ExtraerValorCelda(celdaXml, textosCompartidos);
                }

                if (maxCol < 0)
                    continue;

                var arregloCeldas = new string[Math.Min(maxCol + 1, 64)];
                for (var c = 0; c < arregloCeldas.Length; c++)
                {
                    arregloCeldas[c] = celdasPorColumna.TryGetValue(c, out var val) ? val : string.Empty;
                }

                resultado.Add((numFila, arregloCeldas));
            }

            return resultado;
        }
    }

    private static List<string> LeerTextosCompartidos(ZipArchive archivo)
    {
        var entrada = archivo.GetEntry("xl/sharedStrings.xml");
        if (entrada is null)
            return [];

        var doc = CargarXmlSeguro(entrada);
        var lista = new List<string>();

        foreach (var si in doc.Descendants(NsMain + "si"))
        {
            var sb = new StringBuilder();
            foreach (var t in si.Descendants(NsMain + "t"))
            {
                if (t.Parent?.Name.LocalName != "rPh")
                    sb.Append(t.Value);
            }
            lista.Add(sb.ToString());
        }

        return lista;
    }

    private static string ExtraerValorCelda(XElement celdaXml, List<string> textosCompartidos)
    {
        var tipo = celdaXml.Attribute("t")?.Value;
        if (tipo == "inlineStr")
        {
            var sb = new StringBuilder();
            foreach (var t in celdaXml.Descendants(NsMain + "t"))
            {
                if (t.Parent?.Name.LocalName != "rPh")
                    sb.Append(t.Value);
            }
            return sb.ToString();
        }

        var valorBruto = celdaXml.Element(NsMain + "v")?.Value ?? string.Empty;
        if (tipo == "s")
        {
            return int.TryParse(valorBruto, NumberStyles.None, CultureInfo.InvariantCulture, out var idx)
                && idx >= 0 && idx < textosCompartidos.Count
                ? textosCompartidos[idx]
                : string.Empty;
        }

        if ((tipo is null or "n")
            && decimal.TryParse(valorBruto, NumberStyles.Float, CultureInfo.InvariantCulture, out var numero)
            && numero == decimal.Truncate(numero))
        {
            return decimal.Truncate(numero).ToString(CultureInfo.InvariantCulture);
        }

        return valorBruto;
    }

    private static int? IndiceColumnaDesdeReferencia(string? referencia)
    {
        if (string.IsNullOrWhiteSpace(referencia))
            return null;

        var resultado = 0;
        var tieneLetras = false;

        foreach (var ch in referencia)
        {
            if (ch is >= 'A' and <= 'Z')
            {
                tieneLetras = true;
                resultado = (resultado * 26) + (ch - 'A' + 1);
            }
            else if (ch is >= 'a' and <= 'z')
            {
                tieneLetras = true;
                resultado = (resultado * 26) + (ch - 'a' + 1);
            }
            else
            {
                break;
            }
        }

        return tieneLetras ? resultado - 1 : null;
    }

    private static string NombreColumnaExcel(int indiceCero)
    {
        var n = indiceCero + 1;
        var sb = new StringBuilder();
        while (n > 0)
        {
            var resto = (n - 1) % 26;
            sb.Insert(0, (char)('A' + resto));
            n = (n - 1) / 26;
        }
        return sb.ToString();
    }

    private static XDocument CargarXmlSeguro(ZipArchiveEntry entrada)
    {
        if (entrada.Length > 10 * 1024 * 1024)
            throw new InvalidDataException("El contenido interno del archivo Excel excede el límite permitido.");

        using var stream = entrada.Open();
        using var lector = XmlReader.Create(stream, new XmlReaderSettings
        {
            DtdProcessing = DtdProcessing.Prohibit,
            XmlResolver = null,
            MaxCharactersFromEntities = 1024,
        });
        return XDocument.Load(lector);
    }

    private static byte[] ConstruirArchivoExcel(string nombreHoja, IReadOnlyList<string[]> filas)
    {
        using var salida = new MemoryStream();
        using (var zip = new ZipArchive(salida, ZipArchiveMode.Create, leaveOpen: true))
        {
            EscribirXmlEnZip(zip, "[Content_Types].xml", new XDocument(
                new XElement(NsContentTypes + "Types",
                    new XElement(NsContentTypes + "Default",
                        new XAttribute("Extension", "rels"),
                        new XAttribute("ContentType", "application/vnd.openxmlformats-package.relationships+xml")),
                    new XElement(NsContentTypes + "Default",
                        new XAttribute("Extension", "xml"),
                        new XAttribute("ContentType", "application/xml")),
                    new XElement(NsContentTypes + "Override",
                        new XAttribute("PartName", "/xl/workbook.xml"),
                        new XAttribute("ContentType", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml")),
                    new XElement(NsContentTypes + "Override",
                        new XAttribute("PartName", "/xl/worksheets/sheet1.xml"),
                        new XAttribute("ContentType", "application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml")))));

            EscribirXmlEnZip(zip, "_rels/.rels", new XDocument(
                new XElement(NsRels + "Relationships",
                    new XElement(NsRels + "Relationship",
                        new XAttribute("Id", "rId1"),
                        new XAttribute("Type", "http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument"),
                        new XAttribute("Target", "xl/workbook.xml")))));

            XNamespace rNs = "http://schemas.openxmlformats.org/officeDocument/2006/relationships";
            EscribirXmlEnZip(zip, "xl/workbook.xml", new XDocument(
                new XElement(NsMain + "workbook",
                    new XAttribute(XNamespace.Xmlns + "r", rNs.NamespaceName),
                    new XElement(NsMain + "sheets",
                        new XElement(NsMain + "sheet",
                            new XAttribute("name", nombreHoja),
                            new XAttribute("sheetId", "1"),
                            new XAttribute(rNs + "id", "rId1"))))));

            EscribirXmlEnZip(zip, "xl/_rels/workbook.xml.rels", new XDocument(
                new XElement(NsRels + "Relationships",
                    new XElement(NsRels + "Relationship",
                        new XAttribute("Id", "rId1"),
                        new XAttribute("Type", "http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet"),
                        new XAttribute("Target", "worksheets/sheet1.xml")))));

            var sheetData = new XElement(NsMain + "sheetData");
            for (var r = 0; r < filas.Count; r++)
            {
                var numFila = r + 1;
                var rowEl = new XElement(NsMain + "row", new XAttribute("r", numFila));
                var celdas = filas[r];

                for (var c = 0; c < celdas.Length; c++)
                {
                    var refCelda = $"{NombreColumnaExcel(c)}{numFila}";
                    var texto = celdas[c] ?? string.Empty;
                    rowEl.Add(new XElement(NsMain + "c",
                        new XAttribute("r", refCelda),
                        new XAttribute("t", "inlineStr"),
                        new XElement(NsMain + "is",
                            new XElement(NsMain + "t", texto))));
                }

                sheetData.Add(rowEl);
            }

            EscribirXmlEnZip(zip, "xl/worksheets/sheet1.xml", new XDocument(
                new XElement(NsMain + "worksheet", sheetData)));
        }

        return salida.ToArray();
    }

    private static void EscribirXmlEnZip(ZipArchive zip, string ruta, XDocument documento)
    {
        var entrada = zip.CreateEntry(ruta, CompressionLevel.Optimal);
        using var stream = entrada.Open();
        using var writer = XmlWriter.Create(stream, new XmlWriterSettings
        {
            Encoding = new UTF8Encoding(encoderShouldEmitUTF8Identifier: false),
            Indent = false,
        });
        documento.Save(writer);
    }
}
