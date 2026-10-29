using System.Globalization;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using SGO.CADISA.Application.InterfazServicios;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Infrastructure.Servicios;

public sealed class QuestPdfOrdenGenerator : IOrdenPdfGenerator
{
    static QuestPdfOrdenGenerator()
    {
        QuestPDF.Settings.License = LicenseType.Community;
    }

    private static readonly CultureInfo Cultura = new("es-CR");

    private const string Azul = RecursosMarca.Azul;
    private const string Verde = RecursosMarca.Verde;
    private const string Dorado = RecursosMarca.Dorado;
    private const string Tinta = RecursosMarca.Tinta;
    private const string Gris = RecursosMarca.Gris;
    private const string Linea = RecursosMarca.Linea;
    private const string Fondo = RecursosMarca.Fondo;

    // Costa Rica no usa horario de verano: UTC-6 todo el año.
    private static readonly TimeSpan HoraCostaRica = TimeSpan.FromHours(-6);

    public byte[] Generar(OrdenExportacionDto orden)
    {
        return Document.Create(container =>
        {
            container.Page(page =>
            {
                page.Size(PageSizes.A4);
                page.Margin(32);
                page.DefaultTextStyle(t => t.FontSize(10).FontColor(Tinta));

                page.Header().Element(c => Encabezado(c, orden));
                page.Content().PaddingVertical(16).Element(c => Contenido(c, orden));
                page.Footer().Element(PiePagina);
            });
        }).GeneratePdf();
    }

    private static void Encabezado(IContainer container, OrdenExportacionDto orden)
    {
        container.Column(col =>
        {
            col.Item().Row(row =>
            {
                var logo = RecursosMarca.Logo;
                if (logo is not null)
                    row.ConstantItem(150).AlignMiddle().Image(logo).FitWidth();
                else
                    row.ConstantItem(150).AlignMiddle().Text("CADISA").FontSize(24).Bold().FontColor(Dorado);

                row.RelativeItem().AlignRight().AlignMiddle().Column(datos =>
                {
                    datos.Item().AlignRight().Text("ORDEN DE SERVICIO")
                        .FontSize(9).SemiBold().LetterSpacing(0.15f).FontColor(Gris);
                    datos.Item().AlignRight().Text(orden.Numero)
                        .FontSize(20).Bold().FontColor(Azul);
                    datos.Item().AlignRight().PaddingTop(4).Element(e => Pastilla(e, orden.Estado));
                });
            });

            // Franja con los tres colores de la marca.
            col.Item().PaddingTop(12).Row(franja =>
            {
                franja.RelativeItem(6).Height(4).Background(Azul);
                franja.RelativeItem(3).Height(4).Background(Verde);
                franja.RelativeItem(1).Height(4).Background(Dorado);
            });
        });
    }

    private static void Contenido(IContainer container, OrdenExportacionDto orden)
    {
        container.Column(col =>
        {
            col.Spacing(14);

            col.Item().Row(row =>
            {
                row.Spacing(12);
                row.RelativeItem().Element(c => Tarjeta(c, "Cliente", t =>
                {
                    t.Item().Text(orden.ClienteNombre).SemiBold().FontSize(11);
                    t.Item().Text($"Identificación: {orden.ClienteIdentificacion}").FontColor(Gris);
                    t.Item().PaddingTop(4).Text(orden.Direccion);
                }));
                row.RelativeItem().Element(c => Tarjeta(c, "Servicio", t =>
                {
                    Dato(t, "Fecha programada", orden.FechaCreacion.ToString("dd/MM/yyyy · HH:mm", Cultura));
                    Dato(t, "Técnico asignado", string.IsNullOrWhiteSpace(orden.Tecnico) ? "Sin asignar" : orden.Tecnico);
                    Dato(t, "Estado", orden.Estado);
                }));
            });

            col.Item().Text("Servicios solicitados").FontSize(12).SemiBold().FontColor(Azul);
            col.Item().Table(table =>
            {
                table.ColumnsDefinition(c =>
                {
                    c.ConstantColumn(62);
                    c.RelativeColumn(3);
                    c.ConstantColumn(42);
                    c.ConstantColumn(78);
                    c.ConstantColumn(56);
                    c.ConstantColumn(84);
                });

                table.Header(h =>
                {
                    CeldaEncabezado(h.Cell(), "Código");
                    CeldaEncabezado(h.Cell(), "Servicio");
                    CeldaEncabezado(h.Cell(), "Cant.", derecha: true);
                    CeldaEncabezado(h.Cell(), "Precio", derecha: true);
                    CeldaEncabezado(h.Cell(), "Imp.", derecha: true);
                    CeldaEncabezado(h.Cell(), "Total", derecha: true);
                });

                var indice = 0;
                foreach (var s in orden.Servicios)
                {
                    var fondo = indice++ % 2 == 0 ? "#ffffff" : Fondo;
                    Celda(table.Cell(), s.Codigo, fondo);
                    Celda(table.Cell(), s.Nombre, fondo);
                    Celda(table.Cell(), s.Cantidad.ToString("0.##", Cultura), fondo, derecha: true);
                    Celda(table.Cell(), Moneda(s.PrecioUnitario), fondo, derecha: true);
                    Celda(table.Cell(), $"{s.Impuesto.ToString("0.##", Cultura)} %", fondo, derecha: true);
                    Celda(table.Cell(), Moneda(s.Total), fondo, derecha: true);
                }
            });

            col.Item().AlignRight().Width(230).Background(Fondo).BorderTop(2).BorderColor(Verde)
                .Padding(8).Row(row =>
                {
                    row.RelativeItem().Text("Total estimado").SemiBold();
                    row.AutoItem().Text(Moneda(orden.Servicios.Sum(s => s.Total)))
                        .Bold().FontSize(12).FontColor(Azul);
                });

            if (!string.IsNullOrWhiteSpace(orden.Observaciones))
            {
                col.Item().Element(c => Tarjeta(c, "Observaciones", t => t.Item().Text(orden.Observaciones)));
            }
        });
    }

    private static void PiePagina(IContainer container)
    {
        var generado = DateTimeOffset.UtcNow.ToOffset(HoraCostaRica);
        container.BorderTop(1).BorderColor(Linea).PaddingTop(6).Row(row =>
        {
            row.RelativeItem().Text(t =>
            {
                t.Span("Grupo Empresarial CADISA").SemiBold().FontColor(Verde);
                t.Span("  ·  Calidad y Distinción").FontColor(Gris);
            });
            row.RelativeItem().AlignRight().Text(t =>
            {
                t.DefaultTextStyle(e => e.FontSize(8).FontColor(Gris));
                t.Span($"Generado el {generado.ToString("dd/MM/yyyy HH:mm", Cultura)}  ·  Página ");
                t.CurrentPageNumber();
                t.Span(" de ");
                t.TotalPages();
            });
        });
    }

    private static void Tarjeta(IContainer container, string titulo, Action<ColumnDescriptor> contenido)
    {
        container.Border(1).BorderColor(Linea).Column(col =>
        {
            col.Item().Background(Fondo).BorderBottom(1).BorderColor(Linea)
                .PaddingVertical(5).PaddingHorizontal(10)
                .Text(titulo.ToUpper(Cultura)).FontSize(8).SemiBold().LetterSpacing(0.1f).FontColor(Verde);
            col.Item().Padding(10).Column(cuerpo =>
            {
                cuerpo.Spacing(2);
                contenido(cuerpo);
            });
        });
    }

    private static void Dato(ColumnDescriptor col, string etiqueta, string valor) =>
        col.Item().Text(t =>
        {
            t.Span($"{etiqueta}: ").FontColor(Gris);
            t.Span(valor).SemiBold();
        });

    private static void Pastilla(IContainer container, string estado) =>
        container.Background(Verde).PaddingVertical(2).PaddingHorizontal(8)
            .Text(estado).FontSize(8).SemiBold().FontColor(Colors.White);

    private static string Moneda(decimal v) => v.ToString("C2", Cultura);

    private static void CeldaEncabezado(IContainer cell, string text, bool derecha = false)
    {
        var celda = cell.Background(Azul).PaddingVertical(5).PaddingHorizontal(4);
        (derecha ? celda.AlignRight() : celda).Text(text).SemiBold().FontColor(Colors.White);
    }

    private static void Celda(IContainer cell, string text, string fondo, bool derecha = false)
    {
        var celda = cell.Background(fondo).BorderBottom(1).BorderColor(Linea)
            .PaddingVertical(5).PaddingHorizontal(4);
        (derecha ? celda.AlignRight() : celda).Text(text);
    }
}
