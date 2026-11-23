using System.Globalization;
using System.IO.Compression;
using System.Text;
using System.Xml;
using System.Xml.Linq;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Servicios;

// RM-09-02: Exportación PDF y Excel de reportes.
public sealed class ReporteExportador : IReporteExportador
{
    private static readonly CultureInfo Cultura = new("es-CR");
    private static readonly TimeSpan DesfaseCR = TimeSpan.FromHours(-6);

    private static readonly XNamespace X =
        "http://schemas.openxmlformats.org/spreadsheetml/2006/main";

    private static readonly XNamespace P =
        "http://schemas.openxmlformats.org/package/2006/relationships";

    private static readonly XNamespace C =
        "http://schemas.openxmlformats.org/package/2006/content-types";

    private static readonly XNamespace R =
        "http://schemas.openxmlformats.org/officeDocument/2006/relationships";

    static ReporteExportador()
    {
        QuestPDF.Settings.License = LicenseType.Community;
    }

    private static string Tipo(TipoReporte tipo) =>
        tipo == TipoReporte.Financiero ? "Financiero" : "Operativo";

    private static string Periodo(ReporteResponse r) =>
        $"{r.FechaInicio:dd/MM/yyyy} al {r.FechaFin:dd/MM/yyyy}";

    private static DateTime FechaLocal(DateTime fechaUtc) =>
        new DateTimeOffset(DateTime.SpecifyKind(fechaUtc, DateTimeKind.Utc))
            .ToOffset(DesfaseCR)
            .DateTime;

    // ==================================================
    // EXPORTACIÓN PDF
    // ==================================================

    public byte[] GenerarPdf(DatosExportacionReporte datos)
    {
        ArgumentNullException.ThrowIfNull(datos);

        var reporte = datos.Reporte;

        return Document.Create(documento =>
        {
            documento.Page(pagina =>
            {
                pagina.Size(PageSizes.A4.Landscape());
                pagina.Margin(30);

                pagina.DefaultTextStyle(t => t.FontSize(8));

                pagina.Header().Column(col =>
                {
                    col.Item()
                        .Text($"CADISA · Reporte {Tipo(reporte.Tipo)}")
                        .Bold()
                        .FontSize(18)
                        .FontColor("#173452");

                    col.Item().Text(
                        $"Período: {Periodo(reporte)}  |  " +
                        $"Filtros: tipo={Tipo(reporte.Tipo).ToLowerInvariant()}, " +
                        $"desde={reporte.FechaInicio:yyyy-MM-dd}, " +
                        $"hasta={reporte.FechaFin:yyyy-MM-dd}");

                    col.Item().Text(
                        $"Generado: {FechaLocal(reporte.GeneradoUtc):dd/MM/yyyy HH:mm} " +
                        "(Costa Rica)");
                });

                pagina.Content()
                    .PaddingVertical(16)
                    .Column(col =>
                    {
                        col.Spacing(9);

                        col.Item()
                            .Text("Indicadores")
                            .Bold()
                            .FontSize(12);

                        col.Item().Table(tabla =>
                        {
                            tabla.ColumnsDefinition(cols =>
                            {
                                cols.RelativeColumn(5);
                                cols.RelativeColumn(2);
                                cols.RelativeColumn(2);
                            });

                            tabla.Header(cab =>
                            {
                                Encabezado(cab.Cell(), "Indicador");
                                Encabezado(cab.Cell(), "Valor", true);
                                Encabezado(cab.Cell(), "Registros", true);
                            });

                            foreach (var ind in reporte.Indicadores)
                            {
                                Celda(tabla.Cell(), ind.Nombre);

                                Celda(
                                    tabla.Cell(),
                                    ValorIndicador(reporte.Tipo, ind.Valor),
                                    true);

                                Celda(
                                    tabla.Cell(),
                                    ind.CantidadRegistros.ToString(Cultura),
                                    true);
                            }
                        });

                        if (reporte.SinDatos)
                        {
                            col.Item()
                                .Text("No hay datos para el período seleccionado.")
                                .Italic();
                        }

                        foreach (var detalle in datos.Detalles)
                        {
                            var filas = FilasPdf(detalle);

                            col.Item()
                                .PaddingTop(10)
                                .Text(detalle.Indicador.Nombre)
                                .Bold()
                                .FontSize(11);

                            col.Item().Text(
                                $"Total del indicador: " +
                                $"{ValorIndicador(reporte.Tipo, detalle.Indicador.Valor)} " +
                                $"· Registros: {detalle.Desglose.Registros.Count}");

                            if (filas.Count == 0)
                            {
                                col.Item().Text("Sin registros detallados.");
                                continue;
                            }

                            var titulos = TitulosPdf(
                                reporte.Tipo,
                                detalle.Indicador.Codigo);

                            col.Item().Table(tabla =>
                            {
                                tabla.ColumnsDefinition(cols =>
                                {
                                    for (var i = 0; i < titulos.Length; i++)
                                    {
                                        cols.RelativeColumn(i == 2 ? 3 : 2);
                                    }
                                });

                                tabla.Header(cab =>
                                {
                                    foreach (var titulo in titulos)
                                    {
                                        Encabezado(cab.Cell(), titulo);
                                    }
                                });

                                foreach (var fila in filas)
                                {
                                    foreach (var valor in fila)
                                    {
                                        Celda(tabla.Cell(), valor);
                                    }
                                }
                            });
                        }
                    });

                pagina.Footer()
                    .BorderTop(1)
                    .BorderColor("#cbd5e1")
                    .PaddingTop(5)
                    .Text(
                        "Grupo Empresarial CADISA · " +
                        "Reporte generado por el sistema · Moneda: CRC");
            });
        }).GeneratePdf();
    }

    private static void Encabezado(
        IContainer contenedor,
        string valor,
        bool derecha = false)
    {
        var celda = contenedor
            .Background("#173452")
            .Padding(5);

        if (derecha)
        {
            celda.AlignRight()
                .Text(valor)
                .SemiBold()
                .FontColor("#ffffff");
        }
        else
        {
            celda.Text(valor)
                .SemiBold()
                .FontColor("#ffffff");
        }
    }

    private static void Celda(
        IContainer contenedor,
        string valor,
        bool derecha = false)
    {
        var celda = contenedor
            .BorderBottom(0.5f)
            .BorderColor("#e2e8f0")
            .Padding(4);

        if (derecha)
        {
            celda.AlignRight().Text(valor);
        }
        else
        {
            celda.Text(valor);
        }
    }

    private static string ValorIndicador(
        TipoReporte tipo,
        decimal valor)
    {
        return tipo == TipoReporte.Financiero
            ? $"₡{valor.ToString("N2", Cultura)}"
            : valor.ToString("N0", Cultura);
    }

    private static string[] TitulosPdf(
        TipoReporte tipo,
        string codigo)
    {
        return tipo switch
        {
            TipoReporte.Operativo =>
                ["Orden", "Fecha", "Cliente", "Monto estimado"],

            _ when codigo == "fin.totalCobrado" =>
                ["Factura", "Fecha pago", "Medio", "Monto"],

            _ =>
                ["Factura", "Emisión", "Cliente", "Estado", "Total", "Saldo"]
        };
    }

    private static List<string[]> FilasPdf(
        DetalleExportacionReporte detalle)
    {
        var resultado = new List<string[]>();

        foreach (var fila in detalle.Desglose.Registros)
        {
            switch (fila)
            {
                case OrdenDesgloseItem o:
                    resultado.Add(
                    [
                        o.NumeroOrden ??
                            o.OrdenCompletaID.ToString(Cultura),
                        o.Fecha.ToString("dd/MM/yyyy", Cultura),
                        o.ClienteNombre ?? "—",
                        o.Monto.ToString("N2", Cultura)
                    ]);
                    break;

                case FacturaDesgloseItem f:
                    resultado.Add(
                    [
                        f.NumeroFactura,
                        f.FechaEmision.ToString("dd/MM/yyyy", Cultura),
                        f.ClienteNombre ?? "—",
                        f.Estado,
                        f.Total.ToString("N2", Cultura),
                        f.SaldoPendiente.ToString("N2", Cultura)
                    ]);
                    break;

                case PagoDesgloseItem p:
                    resultado.Add(
                    [
                        p.NumeroFactura,
                        p.Fecha.ToString("dd/MM/yyyy", Cultura),
                        p.MedioPago,
                        p.Monto.ToString("N2", Cultura)
                    ]);
                    break;
            }
        }

        return resultado;
    }

    // ==================================================
    // EXPORTACIÓN EXCEL
    // ==================================================

    public byte[] GenerarExcel(DatosExportacionReporte datos)
    {
        ArgumentNullException.ThrowIfNull(datos);

        var r = datos.Reporte;

        var hojas =
            new List<(string Nombre, List<object?[]> Filas)>();

        var resumen = new List<object?[]>
        {
            new object?[] { $"CADISA · Reporte {Tipo(r.Tipo)}" },
            new object?[] { "Tipo", Tipo(r.Tipo) },
            new object?[] { "Desde", r.FechaInicio.ToDateTime(TimeOnly.MinValue) },
            new object?[] { "Hasta", r.FechaFin.ToDateTime(TimeOnly.MinValue) },
            new object?[]
            {
                "Filtros",
                $"tipo={Tipo(r.Tipo).ToLowerInvariant()}; " +
                $"desde={r.FechaInicio:yyyy-MM-dd}; " +
                $"hasta={r.FechaFin:yyyy-MM-dd}"
            },
            new object?[] { "Generado (Costa Rica)", FechaLocal(r.GeneradoUtc) },
            Array.Empty<object?>(),
            new object?[] { "Código", "Indicador", "Valor", "Registros" }
        };

        resumen.AddRange(
            r.Indicadores.Select(i => new object?[]
            {
                i.Codigo,
                i.Nombre,
                i.Valor,
                i.CantidadRegistros
            }));

        hojas.Add(("Resumen", resumen));

        var indice = 1;

        foreach (var detalle in datos.Detalles)
        {
            var filas = new List<object?[]>
            {
                new object?[] { $"CADISA · {detalle.Indicador.Nombre}" },
                new object?[] { "Tipo", Tipo(r.Tipo) },
                new object?[] { "Desde", r.FechaInicio.ToDateTime(TimeOnly.MinValue) },
                new object?[] { "Hasta", r.FechaFin.ToDateTime(TimeOnly.MinValue) },
                new object?[] { "Filtros", $"indicador={detalle.Indicador.Codigo}" },
                new object?[] { "Generado (Costa Rica)", FechaLocal(r.GeneradoUtc) },
                new object?[] { "Total en vista", detalle.Indicador.Valor },
                new object?[] { "Total del detalle", detalle.Desglose.Total },
                Array.Empty<object?>(),
                CabecerasExcel(detalle.Indicador.Codigo)
            };

            filas.AddRange(FilasExcel(detalle));

            var totalFila = new object?[filas[9].Length];
            totalFila[0] = "TOTAL DEL INDICADOR";
            totalFila[^1] = new FormulaTotalExcel(
                $"SUM({Columna(filas[9].Length - 1)}11:{Columna(filas[9].Length - 1)}{filas.Count})",
                detalle.Indicador.Valor);

            filas.Add(totalFila);

            hojas.Add(($"{indice++}-{NombreHoja(detalle.Indicador.Codigo)}", filas));
        }

        using var memoria = new MemoryStream();

        using (var zip = new ZipArchive(
            memoria,
            ZipArchiveMode.Create,
            leaveOpen: true))
        {
            EscribirXml(
                zip,
                "[Content_Types].xml",
                new XDocument(
                    new XElement(
                        C + "Types",
                        new XElement(
                            C + "Default",
                            new XAttribute("Extension", "rels"),
                            new XAttribute(
                                "ContentType",
                                "application/vnd.openxmlformats-package.relationships+xml")),
                        new XElement(
                            C + "Default",
                            new XAttribute("Extension", "xml"),
                            new XAttribute("ContentType", "application/xml")),
                        new XElement(
                            C + "Override",
                            new XAttribute("PartName", "/xl/workbook.xml"),
                            new XAttribute(
                                "ContentType",
                                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml")),
                        new XElement(
                            C + "Override",
                            new XAttribute("PartName", "/xl/styles.xml"),
                            new XAttribute(
                                "ContentType",
                                "application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml")),
                        hojas.Select((_, i) =>
                            new XElement(
                                C + "Override",
                                new XAttribute("PartName", $"/xl/worksheets/sheet{i + 1}.xml"),
                                new XAttribute(
                                    "ContentType",
                                    "application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml")))
                    )
                )
            );

            EscribirXml(
                zip,
                "_rels/.rels",
                new XDocument(
                    new XElement(
                        P + "Relationships",
                        new XElement(
                            P + "Relationship",
                            new XAttribute("Id", "rId1"),
                            new XAttribute(
                                "Type",
                                "http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument"),
                            new XAttribute("Target", "xl/workbook.xml"))
                    )
                )
            );

            EscribirXml(
                zip,
                "xl/workbook.xml",
                new XDocument(
                    new XElement(
                        X + "workbook",
                        new XAttribute(XNamespace.Xmlns + "r", R.NamespaceName),
                        new XElement(
                            X + "sheets",
                            hojas.Select((h, i) =>
                                new XElement(
                                    X + "sheet",
                                    new XAttribute("name", h.Nombre),
                                    new XAttribute("sheetId", i + 1),
                                    new XAttribute(R + "id", $"rId{i + 1}")))
                        )
                    )
                )
            );

            EscribirXml(
                zip,
                "xl/_rels/workbook.xml.rels",
                new XDocument(
                    new XElement(
                        P + "Relationships",
                        hojas.Select((_, i) =>
                            new XElement(
                                P + "Relationship",
                                new XAttribute("Id", $"rId{i + 1}"),
                                new XAttribute(
                                    "Type",
                                    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet"),
                                new XAttribute("Target", $"worksheets/sheet{i + 1}.xml")))
                        .Concat(
                        [
                            new XElement(
                                P + "Relationship",
                                new XAttribute("Id", $"rId{hojas.Count + 1}"),
                                new XAttribute(
                                    "Type",
                                    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles"),
                                new XAttribute("Target", "styles.xml"))
                        ])
                    )
                )
            );

            // Estilos mejorados para Excel
            EscribirXml(
                zip,
                "xl/styles.xml",
                new XDocument(
                    new XElement(
                        X + "styleSheet",

                        new XElement(
                            X + "fonts",
                            new XAttribute("count", 4),
                            new XElement(
                                X + "font",
                                new XElement(X + "sz", new XAttribute("val", 11)),
                                new XElement(X + "name", new XAttribute("val", "Calibri"))),
                            new XElement(
                                X + "font",
                                new XElement(X + "b"),
                                new XElement(X + "color", new XAttribute("rgb", "FFFFFFFF")),
                                new XElement(X + "sz", new XAttribute("val", 11)),
                                new XElement(X + "name", new XAttribute("val", "Calibri"))),
                            new XElement(
                                X + "font",
                                new XElement(X + "b"),
                                new XElement(X + "sz", new XAttribute("val", 14)),
                                new XElement(X + "color", new XAttribute("rgb", "FFFFFFFF")),
                                new XElement(X + "name", new XAttribute("val", "Calibri"))),
                            new XElement(
                                X + "font",
                                new XElement(X + "b"),
                                new XElement(X + "sz", new XAttribute("val", 11)),
                                new XElement(X + "name", new XAttribute("val", "Calibri")))
                        ),

                        new XElement(
                            X + "fills",
                            new XAttribute("count", 5),
                            new XElement(
                                X + "fill",
                                new XElement(X + "patternFill", new XAttribute("patternType", "none"))),
                            new XElement(
                                X + "fill",
                                new XElement(X + "patternFill", new XAttribute("patternType", "gray125"))),
                            new XElement(
                                X + "fill",
                                new XElement(
                                    X + "patternFill",
                                    new XAttribute("patternType", "solid"),
                                    new XElement(X + "fgColor", new XAttribute("rgb", "FF173452")),
                                    new XElement(X + "bgColor", new XAttribute("indexed", 64)))),
                            new XElement(
                                X + "fill",
                                new XElement(
                                    X + "patternFill",
                                    new XAttribute("patternType", "solid"),
                                    new XElement(X + "fgColor", new XAttribute("rgb", "FFEFF4F8")),
                                    new XElement(X + "bgColor", new XAttribute("indexed", 64)))),
                            new XElement(
                                X + "fill",
                                new XElement(
                                    X + "patternFill",
                                    new XAttribute("patternType", "solid"),
                                    new XElement(X + "fgColor", new XAttribute("rgb", "FFDDEBF7")),
                                    new XElement(X + "bgColor", new XAttribute("indexed", 64))))
                        ),

                        new XElement(
                            X + "borders",
                            new XAttribute("count", 2),
                            new XElement(
                                X + "border",
                                new XElement(X + "left"),
                                new XElement(X + "right"),
                                new XElement(X + "top"),
                                new XElement(X + "bottom"),
                                new XElement(X + "diagonal")),
                            new XElement(
                                X + "border",
                                new XElement(X + "left", new XAttribute("style", "thin")),
                                new XElement(X + "right", new XAttribute("style", "thin")),
                                new XElement(X + "top", new XAttribute("style", "thin")),
                                new XElement(X + "bottom", new XAttribute("style", "thin")),
                                new XElement(X + "diagonal"))
                        ),

                        new XElement(
                            X + "cellStyleXfs",
                            new XAttribute("count", 1),
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 0),
                                new XAttribute("fontId", 0),
                                new XAttribute("fillId", 0),
                                new XAttribute("borderId", 0))),

                        new XElement(
                            X + "cellXfs",
                            new XAttribute("count", 8),

                            // 0 General
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 0),
                                new XAttribute("fontId", 0),
                                new XAttribute("fillId", 0),
                                new XAttribute("borderId", 0)),

                            // 1 Fecha
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 14),
                                new XAttribute("fontId", 0),
                                new XAttribute("fillId", 0),
                                new XAttribute("borderId", 1),
                                new XAttribute("applyNumberFormat", 1),
                                new XAttribute("applyBorder", 1)),

                            // 2 Decimal / moneda
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 4),
                                new XAttribute("fontId", 0),
                                new XAttribute("fillId", 0),
                                new XAttribute("borderId", 1),
                                new XAttribute("applyNumberFormat", 1),
                                new XAttribute("applyBorder", 1)),

                            // 3 Encabezado tabla
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 0),
                                new XAttribute("fontId", 1),
                                new XAttribute("fillId", 2),
                                new XAttribute("borderId", 1),
                                new XAttribute("applyFont", 1),
                                new XAttribute("applyFill", 1),
                                new XAttribute("applyBorder", 1)),

                            // 4 Título principal
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 0),
                                new XAttribute("fontId", 2),
                                new XAttribute("fillId", 2),
                                new XAttribute("borderId", 1),
                                new XAttribute("applyFont", 1),
                                new XAttribute("applyFill", 1),
                                new XAttribute("applyBorder", 1),
                                new XAttribute("applyAlignment", 1),
                                new XElement(
                                    X + "alignment",
                                    new XAttribute("horizontal", "center"),
                                    new XAttribute("vertical", "center"))),

                            // 5 Etiqueta resumen
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 0),
                                new XAttribute("fontId", 3),
                                new XAttribute("fillId", 3),
                                new XAttribute("borderId", 1),
                                new XAttribute("applyFont", 1),
                                new XAttribute("applyFill", 1),
                                new XAttribute("applyBorder", 1)),

                            // 6 Valor resumen
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 0),
                                new XAttribute("fontId", 0),
                                new XAttribute("fillId", 0),
                                new XAttribute("borderId", 1),
                                new XAttribute("applyBorder", 1)),

                            // 7 Total
                            new XElement(
                                X + "xf",
                                new XAttribute("numFmtId", 4),
                                new XAttribute("fontId", 3),
                                new XAttribute("fillId", 4),
                                new XAttribute("borderId", 1),
                                new XAttribute("applyFont", 1),
                                new XAttribute("applyFill", 1),
                                new XAttribute("applyBorder", 1))
                        )
                    )
                )
            );

            for (var i = 0; i < hojas.Count; i++)
            {
                var hoja = hojas[i];
                var tabla = new XElement(X + "sheetData");

                for (var f = 0; f < hoja.Filas.Count; f++)
                {
                    var fila = new XElement(
                        X + "row",
                        new XAttribute("r", f + 1));

                    var celdas = hoja.Filas[f];

                    for (var c = 0; c < celdas.Length; c++)
                    {
                        var celda = CeldaExcel(
                            celdas[c],
                            $"{Columna(c)}{f + 1}",
                            hojaIndex: i,
                            filaIndex: f,
                            colIndex: c,
                            totalColumnCount: celdas.Length,
                            totalRows: hoja.Filas.Count);

                        if (celda is not null)
                        {
                            fila.Add(celda);
                        }
                    }

                    tabla.Add(fila);
                }

                var columnas = ObtenerColumnas(hoja.Filas, i);

                var mergeCells = new XElement(
                    X + "mergeCells",
                    new XAttribute("count", 1),
                    new XElement(
                        X + "mergeCell",
                        new XAttribute("ref", $"A1:{Columna(columnas.Count - 1)}1")));

                var autoFilterRow = i == 0 ? 8 : 10;
                var lastRow = hoja.Filas.Count;
                var lastCol = Columna(columnas.Count - 1);

                EscribirXml(
                    zip,
                    $"xl/worksheets/sheet{i + 1}.xml",
                    new XDocument(
                        new XElement(
                            X + "worksheet",

                            new XElement(
                                X + "sheetViews",
                                new XElement(
                                    X + "sheetView",
                                    new XAttribute("workbookViewId", 0),
                                    new XElement(
                                        X + "pane",
                                        new XAttribute("ySplit", i == 0 ? 8 : 10),
                                        new XAttribute("topLeftCell", $"A{(i == 0 ? 9 : 11)}"),
                                        new XAttribute("state", "frozen"),
                                        new XAttribute("activePane", "bottomLeft")))),

                            new XElement(
                                X + "cols",
                                columnas.Select((ancho, idx) =>
                                    new XElement(
                                        X + "col",
                                        new XAttribute("min", idx + 1),
                                        new XAttribute("max", idx + 1),
                                        new XAttribute("width", ancho.ToString(CultureInfo.InvariantCulture)),
                                        new XAttribute("customWidth", 1)))),

                           tabla,

new XElement(
    X + "autoFilter",
    new XAttribute(
        "ref",
        $"A{autoFilterRow}:{lastCol}{(i == 0 ? lastRow : lastRow - 1)}")),

mergeCells
                        )
                    )
                );
            }
        }

        return memoria.ToArray();
    }

    // ==================================================
    // FUNCIONES AUXILIARES EXCEL
    // ==================================================

    private sealed record FormulaTotalExcel(
        string Formula,
        decimal Valor);

    private static XElement? CeldaExcel(
        object? valor,
        string referencia,
        int hojaIndex,
        int filaIndex,
        int colIndex,
        int totalColumnCount,
        int totalRows)
    {
        if (valor is null)
        {
            return null;
        }

        var estilo = ResolverEstiloExcel(
            valor,
            hojaIndex,
            filaIndex,
            colIndex,
            totalColumnCount,
            totalRows);

        var celda = new XElement(
            X + "c",
            new XAttribute("r", referencia));

        if (estilo > 0)
        {
            celda.Add(new XAttribute("s", estilo));
        }

        switch (valor)
        {
            case FormulaTotalExcel formula:
                celda.Add(
                    new XElement(X + "f", formula.Formula),
                    new XElement(
                        X + "v",
                        formula.Valor.ToString(CultureInfo.InvariantCulture)));
                break;

            case DateTime fecha:
                celda.Add(
                    new XElement(
                        X + "v",
                        fecha.ToOADate().ToString(CultureInfo.InvariantCulture)));
                break;

            case decimal monto:
                celda.Add(
                    new XElement(
                        X + "v",
                        monto.ToString(CultureInfo.InvariantCulture)));
                break;

            case int numero:
                celda.Add(
                    new XElement(
                        X + "v",
                        numero.ToString(CultureInfo.InvariantCulture)));
                break;

            default:
                celda.Add(
                    new XAttribute("t", "inlineStr"),
                    new XElement(
                        X + "is",
                        new XElement(
                            X + "t",
                            valor.ToString() ?? string.Empty)));
                break;
        }

        return celda;
    }

    private static int ResolverEstiloExcel(
        object valor,
        int hojaIndex,
        int filaIndex,
        int colIndex,
        int totalColumnCount,
        int totalRows)
    {
        // Fila de título
        if (filaIndex == 0)
        {
            return 4;
        }

        // Fila de encabezado de tabla
        if ((hojaIndex == 0 && filaIndex == 7) ||
            (hojaIndex > 0 && filaIndex == 9))
        {
            return 3;
        }

        // Filas de metadatos (resumen superior)
        if ((hojaIndex == 0 && filaIndex >= 1 && filaIndex <= 5) ||
            (hojaIndex > 0 && filaIndex >= 1 && filaIndex <= 7))
        {
            return colIndex == 0 ? 5 : valor is DateTime ? 1 : 6;
        }

        // Fila total
        if (filaIndex == totalRows - 1)
        {
            if (colIndex == 0)
            {
                return 5;
            }

            return valor is FormulaTotalExcel or decimal ? 7 : 6;
        }

        // Celdas normales
        return valor switch
        {
            DateTime => 1,
            decimal => 2,
            FormulaTotalExcel => 7,
            _ => 6
        };
    }

    private static List<double> ObtenerColumnas(
        List<object?[]> filas,
        int hojaIndex)
    {
        if (hojaIndex == 0)
        {
            return [20, 32, 16, 14];
        }

        var columnas = filas[9].Length;

        return columnas switch
        {
            8 => [14, 14, 18, 14, 18, 18, 14, 16],
            9 => [14, 18, 14, 14, 28, 16, 16, 18, 18],
            _ => Enumerable.Repeat(18d, columnas).ToList()
        };
    }

    private static string Columna(int columna)
    {
        var nombre = "";

        for (columna++; columna > 0; columna = (columna - 1) / 26)
        {
            nombre = (char)('A' + (columna - 1) % 26) + nombre;
        }

        return nombre;
    }

    private static string NombreHoja(string codigo)
    {
        return codigo switch
        {
            "op.ordenes" => "Ordenes",
            "op.ordenesCompletadas" => "Completadas",
            "op.ordenesPendientes" => "Pendientes",
            "fin.totalFacturado" => "Facturado",
            "fin.totalCobrado" => "Cobrado",
            _ => "Saldo pendiente"
        };
    }

    private static object?[] CabecerasExcel(string codigo)
    {
        return codigo switch
        {
            "fin.totalCobrado" =>
            [
                "ID pago",
                "ID factura",
                "Factura",
                "Fecha",
                "Medio",
                "Referencia",
                "Monto",
                "Valor indicador"
            ],

            "fin.totalFacturado" or "fin.saldoPendiente" =>
            [
                "ID factura",
                "Factura",
                "Emisión",
                "ID cliente",
                "Cliente",
                "Estado",
                "Total factura",
                "Saldo pendiente",
                "Valor indicador"
            ],

            _ =>
            [
                "ID orden",
                "Orden",
                "Fecha",
                "ID cliente",
                "Cliente",
                "Monto estimado",
                "Valor indicador"
            ]
        };
    }

    private static IEnumerable<object?[]> FilasExcel(
        DetalleExportacionReporte detalle)
    {
        foreach (var registro in detalle.Desglose.Registros)
        {
            switch (registro)
            {
                case OrdenDesgloseItem o:
                    yield return
                    [
                        o.OrdenCompletaID,
                        o.NumeroOrden,
                        o.Fecha,
                        o.ClienteID,
                        o.ClienteNombre,
                        o.Monto,
                        1m
                    ];
                    break;

                case FacturaDesgloseItem f:
                    yield return
                    [
                        f.FacturaID,
                        f.NumeroFactura,
                        f.FechaEmision,
                        f.ClienteID,
                        f.ClienteNombre,
                        f.Estado,
                        f.Total,
                        f.SaldoPendiente,
                        detalle.Indicador.Codigo == "fin.saldoPendiente"
                            ? f.SaldoPendiente
                            : f.Total
                    ];
                    break;

                case PagoDesgloseItem p:
                    yield return
                    [
                        p.PagoID,
                        p.FacturaID,
                        p.NumeroFactura,
                        p.Fecha,
                        p.MedioPago,
                        p.Referencia,
                        p.Monto,
                        p.Monto
                    ];
                    break;
            }
        }
    }

    private static void EscribirXml(
        ZipArchive zip,
        string ruta,
        XDocument xml)
    {
        using var contenido = zip.CreateEntry(
            ruta,
            CompressionLevel.Optimal).Open();

        using var escritor = XmlWriter.Create(
            contenido,
            new XmlWriterSettings
            {
                Encoding = new UTF8Encoding(false),
                Indent = false
            });

        xml.Save(escritor);
    }
}