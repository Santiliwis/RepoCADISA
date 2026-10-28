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

    public byte[] Generar(OrdenExportacionDto orden)
    {
        return Document.Create(container =>
        {
            container.Page(page =>
            {
                page.Size(PageSizes.A4);
                page.Margin(30);
                page.DefaultTextStyle(t => t.FontSize(10));

                page.Header().Column(col =>
                {
                    col.Item().Text("SGO-CADISA").FontSize(16).SemiBold();
                    col.Item().Text("Orden de servicio").FontSize(14).Bold();
                    col.Item().PaddingTop(4).Text(
                        $"N.º {orden.Numero}  •  Servicio: {orden.FechaCreacion.ToString("dd/MM/yyyy HH:mm", Cultura)}");
                    col.Item().Text($"Estado: {orden.Estado}");
                });

                page.Content().PaddingVertical(15).Column(col =>
                {
                    col.Spacing(8);

                    col.Item().Text("Cliente").Bold();
                    col.Item().Text($"{orden.ClienteNombre} — {orden.ClienteIdentificacion}");
                    col.Item().Text($"Dirección: {orden.Direccion}");

                    col.Item().PaddingTop(4).Text("Técnico asignado").Bold();
                    col.Item().Text(orden.Tecnico);

                    col.Item().PaddingTop(8).Text("Servicios").Bold();
                    col.Item().Table(table =>
                    {
                        table.ColumnsDefinition(c =>
                        {
                            c.ConstantColumn(70);
                            c.RelativeColumn(3);
                            c.ConstantColumn(50);
                            c.ConstantColumn(75);
                            c.ConstantColumn(70);
                            c.ConstantColumn(80);
                        });

                        table.Header(h =>
                        {
                            Encabezado(h.Cell(), "Código");
                            Encabezado(h.Cell(), "Servicio");
                            Encabezado(h.Cell(), "Cant.");
                            Encabezado(h.Cell(), "Precio");
                            Encabezado(h.Cell(), "Impuesto");
                            Encabezado(h.Cell(), "Total");
                        });

                        foreach (var s in orden.Servicios)
                        {
                            Celda(table.Cell(), s.Codigo);
                            Celda(table.Cell(), s.Nombre);
                            Celda(table.Cell(), s.Cantidad.ToString("0.##", Cultura));
                            Celda(table.Cell(), Moneda(s.PrecioUnitario));
                            Celda(table.Cell(), $"{s.Impuesto.ToString("0.##", Cultura)} %");
                            Celda(table.Cell(), Moneda(s.Total));
                        }
                    });

                    if (!string.IsNullOrWhiteSpace(orden.Observaciones))
                    {
                        col.Item().PaddingTop(8).Text("Observaciones").Bold();
                        col.Item().Text(orden.Observaciones);
                    }
                });

                page.Footer().AlignCenter().Text(t =>
                {
                    t.Span("Generado el ");
                    t.Span(DateTimeOffset.UtcNow.ToString("u"));
                });
            });
        }).GeneratePdf();
    }

    private static string Moneda(decimal v) => v.ToString("C2", Cultura);

    private static void Encabezado(IContainer cell, string text) =>
        cell.Background(Colors.Grey.Lighten2)
            .Padding(3)
            .Text(text).SemiBold();

    private static void Celda(IContainer cell, string text) =>
        cell.BorderBottom(1)
            .BorderColor(Colors.Grey.Lighten3)
            .Padding(3)
            .Text(text);
}
