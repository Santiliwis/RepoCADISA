using System.IO.Compression;
using System.Net;
using System.Xml.Linq;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Objetos;
using SGO.CADISA.Infrastructure.Servicios;
using Microsoft.EntityFrameworkCore;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// Datos de ejemplo compartidos por las pruebas de RM-09-01 y RM-09-02.
internal static class DatosReportes
{
    public static readonly DateOnly Desde = new(2026, 11, 1);
    public static readonly DateOnly Hasta = new(2026, 11, 30);

    public static readonly OrdenDesgloseItem[] Ordenes =
    [
        new(10, "ORD-000010", new DateTime(2026, 11, 3, 15, 0, 0, DateTimeKind.Utc), 1, "Ana Mora", 35_000m),
        new(11, "ORD-000011", new DateTime(2026, 11, 9, 16, 0, 0, DateTimeKind.Utc), 2, "Limpiezas <S.A.>", 52_500m),
    ];

    public static readonly FacturaDesgloseItem[] Facturas =
    [
        new(1, "F-00000001", new DateTime(2026, 11, 4, 15, 0, 0, DateTimeKind.Utc), 1, "Ana Mora", "Pagada", 39_550m, 0m),
        new(2, "F-00000002", new DateTime(2026, 11, 10, 15, 0, 0, DateTimeKind.Utc), 2, "Limpiezas <S.A.>", "Abonada", 59_325m, 29_325m),
    ];

    public static readonly PagoDesgloseItem[] Pagos =
    [
        new(5, 1, "F-00000001", new DateTime(2026, 11, 5, 15, 0, 0, DateTimeKind.Utc), "Transferencia", "TRF-1", 39_550m),
        new(6, 2, "F-00000002", new DateTime(2026, 11, 12, 15, 0, 0, DateTimeKind.Utc), "Efectivo", "", 30_000m),
    ];

    public static ReporteResponse Reporte(TipoReporte tipo) => new()
    {
        Tipo = tipo,
        FechaInicio = Desde,
        FechaFin = Hasta,
        GeneradoUtc = new DateTime(2026, 12, 1, 18, 0, 0, DateTimeKind.Utc),
        Indicadores = tipo == TipoReporte.Operativo
            ?
            [
                Indicador("op.ordenes", "Órdenes del periodo", 2, 2),
                Indicador("op.ordenesPendientes", "Órdenes pendientes", 0, 0),
            ]
            :
            [
                Indicador("fin.totalFacturado", "Total facturado", 98_875m, 2),
                Indicador("fin.totalCobrado", "Total cobrado", 69_550m, 2),
                Indicador("fin.saldoPendiente", "Saldo pendiente", 29_325m, 1),
            ],
    };

    public static DesgloseResponse? Desglose(string codigo) => codigo switch
    {
        "op.ordenes" => new() { IndicadorCodigo = codigo, Total = 2, Registros = Ordenes },
        "fin.totalFacturado" => new() { IndicadorCodigo = codigo, Total = 98_875m, Registros = Facturas },
        "fin.totalCobrado" => new() { IndicadorCodigo = codigo, Total = 69_550m, Registros = Pagos },
        "fin.saldoPendiente" => new() { IndicadorCodigo = codigo, Total = 29_325m, Registros = [Facturas[1]] },
        _ => null,
    };

    public static DatosExportacionReporte Exportacion(TipoReporte tipo)
    {
        var reporte = Reporte(tipo);
        var detalles = reporte.Indicadores
            .Where(indicador => indicador.CantidadRegistros > 0)
            .Select(indicador => new DetalleExportacionReporte(indicador, Desglose(indicador.Codigo)!))
            .ToList();
        return new DatosExportacionReporte(reporte, detalles);
    }

    private static IndicadorReporte Indicador(string codigo, string nombre, decimal valor, int registros) => new()
    {
        Codigo = codigo,
        Nombre = nombre,
        Valor = valor,
        CantidadRegistros = registros,
        TieneDesglose = registros > 0,
    };
}

// RM-09-02: contenido de los archivos PDF y Excel que genera ReporteExportador.
public sealed class RM0902ReporteExportadorTests
{
    private static readonly XNamespace X = "http://schemas.openxmlformats.org/spreadsheetml/2006/main";

    private readonly ReporteExportador _exportador = new();

    [Theory]
    [InlineData(TipoReporte.Operativo)]
    [InlineData(TipoReporte.Financiero)]
    public void ElPdfEsUnDocumentoPdfValido(TipoReporte tipo)
    {
        var pdf = _exportador.GenerarPdf(DatosReportes.Exportacion(tipo));

        Assert.True(pdf.Length > 1_000);
        Assert.Equal("%PDF-", System.Text.Encoding.ASCII.GetString(pdf, 0, 5));
    }

    [Fact]
    public void ElPdfSeGeneraAunqueNoHayaDatos()
    {
        var vacio = new DatosExportacionReporte(
            new ReporteResponse
            {
                Tipo = TipoReporte.Operativo,
                FechaInicio = DatosReportes.Desde,
                FechaFin = DatosReportes.Hasta,
                GeneradoUtc = new DateTime(2026, 12, 1, 18, 0, 0, DateTimeKind.Utc),
                SinDatos = true,
            },
            []);

        Assert.Equal("%PDF-", System.Text.Encoding.ASCII.GetString(_exportador.GenerarPdf(vacio), 0, 5));
    }

    [Theory]
    [InlineData(TipoReporte.Operativo, new[] { "Resumen", "1-Ordenes" })]
    [InlineData(TipoReporte.Financiero, new[] { "Resumen", "1-Facturado", "2-Cobrado", "3-Saldo pendiente" })]
    public void ElExcelTieneResumenYUnaHojaPorIndicadorConRegistros(TipoReporte tipo, string[] hojasEsperadas)
    {
        using var libro = AbrirExcel(tipo);

        var hojas = Xml(libro, "xl/workbook.xml")
            .Descendants(X + "sheet")
            .Select(hoja => (string)hoja.Attribute("name")!)
            .ToArray();

        Assert.Equal(hojasEsperadas, hojas);
        for (var i = 1; i <= hojas.Length; i++)
        {
            Assert.NotNull(libro.GetEntry($"xl/worksheets/sheet{i}.xml"));
        }
        Assert.NotNull(libro.GetEntry("[Content_Types].xml"));
        Assert.NotNull(libro.GetEntry("_rels/.rels"));
    }

    [Fact]
    public void ElResumenListaTodosLosIndicadoresAunSinRegistros()
    {
        using var libro = AbrirExcel(TipoReporte.Operativo);

        var textos = Textos(Xml(libro, "xl/worksheets/sheet1.xml"));

        Assert.Contains("op.ordenes", textos);
        Assert.Contains("op.ordenesPendientes", textos);
        Assert.Contains("tipo=operativo; desde=2026-11-01; hasta=2026-11-30", textos);
    }

    [Theory]
    [InlineData(TipoReporte.Operativo, 2, "SUM(G11:G12)", "2")]
    [InlineData(TipoReporte.Financiero, 2, "SUM(I11:I12)", "98875")]
    [InlineData(TipoReporte.Financiero, 3, "SUM(H11:H12)", "69550")]
    [InlineData(TipoReporte.Financiero, 4, "SUM(I11:I11)", "29325")]
    public void LaFilaDeTotalSumaLaColumnaDelIndicadorSobreLasFilasDeDetalle(
        TipoReporte tipo, int hoja, string formulaEsperada, string valorEsperado)
    {
        using var libro = AbrirExcel(tipo);

        var total = Xml(libro, $"xl/worksheets/sheet{hoja}.xml")
            .Descendants(X + "c")
            .Single(celda => celda.Element(X + "f") is not null);

        Assert.Equal(formulaEsperada, total.Element(X + "f")!.Value);
        Assert.Equal(valorEsperado, total.Element(X + "v")!.Value);
    }

    [Theory]
    [InlineData(2, new[] { "39550", "59325" })]  // Total facturado: suma el total de cada factura.
    [InlineData(4, new[] { "29325" })]           // Saldo pendiente: suma el saldo, no el total.
    public void LaColumnaDelIndicadorUsaElMontoQueCorrespondeAlIndicador(int hoja, string[] esperados)
    {
        using var libro = AbrirExcel(TipoReporte.Financiero);

        var ultimaColumna = Xml(libro, $"xl/worksheets/sheet{hoja}.xml")
            .Descendants(X + "row")
            .Where(fila => (int)fila.Attribute("r")! >= 11 && !fila.Descendants(X + "f").Any())
            .Select(fila => fila.Elements(X + "c").Last().Element(X + "v")!.Value)
            .ToArray();

        Assert.Equal(esperados, ultimaColumna);
    }

    [Fact]
    public void LosTextosConCaracteresEspecialesQuedanEscapadosEnElExcel()
    {
        using var libro = AbrirExcel(TipoReporte.Operativo);

        Assert.Contains("Limpiezas <S.A.>", Textos(Xml(libro, "xl/worksheets/sheet2.xml")));
    }

    private ZipArchive AbrirExcel(TipoReporte tipo) =>
        new(new MemoryStream(_exportador.GenerarExcel(DatosReportes.Exportacion(tipo))), ZipArchiveMode.Read);

    private static XDocument Xml(ZipArchive libro, string ruta)
    {
        using var contenido = libro.GetEntry(ruta)!.Open();
        return XDocument.Load(contenido);
    }

    private static List<string> Textos(XDocument hoja) =>
        hoja.Descendants(X + "t").Select(texto => texto.Value).ToList();
}

// RM-09-01 y RM-09-02: validaciones y respuestas de /api/reportes con datos simulados (sin base de datos).
public sealed class RM09ReportesEndpointsTests : IClassFixture<CadisaApiFactory>
{
    private const string Rango = "desde=2026-11-01&hasta=2026-11-30";

    private readonly CadisaApiFactory _factory;

    public RM09ReportesEndpointsTests(CadisaApiFactory factory) => _factory = factory;

    [Theory]
    [InlineData("/api/reportes/semanal?" + Rango)]
    [InlineData("/api/reportes/operativo?desde=2026-11-30&hasta=2026-11-01")]
    [InlineData("/api/reportes/operativo?desde=2025-01-01&hasta=2026-11-30")]
    [InlineData("/api/reportes/semanal/desglose/op.ordenes?" + Rango)]
    [InlineData("/api/reportes/operativo/desglose/op.ordenes?desde=2026-11-30&hasta=2026-11-01")]
    [InlineData("/api/reportes/semanal/exportar/pdf?" + Rango)]
    [InlineData("/api/reportes/operativo/exportar/pdf?desde=2026-11-30&hasta=2026-11-01")]
    [InlineData("/api/reportes/operativo/exportar/excel?desde=2025-01-01&hasta=2026-11-30")]
    [InlineData("/api/reportes/operativo/exportar/csv?" + Rango)]
    public async Task ParametrosInvalidosRespondenBadRequestSinConsultarDatos(string ruta)
    {
        var (client, ad) = CrearCliente();

        var response = await client.GetAsync(ruta);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Empty(ad.Consultas);
    }

    [Fact]
    public async Task ElReporteUsaElTipoYElRangoSolicitados()
    {
        var (client, ad) = CrearCliente();

        var response = await client.GetAsync("/api/reportes/Financiero?" + Rango);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(["Generar Financiero 2026-11-01 2026-11-30"], ad.Consultas);
        Assert.Contains("fin.totalCobrado", await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task UnIndicadorDesconocidoRespondeNotFound()
    {
        var (client, _) = CrearCliente();

        var response = await client.GetAsync("/api/reportes/operativo/desglose/op.inexistente?" + Rango);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Theory]
    [InlineData("pdf", "application/pdf", "cadisa-reporte-financiero-20261101-20261130.pdf")]
    [InlineData("excel", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "cadisa-reporte-financiero-20261101-20261130.xlsx")]
    public async Task LaExportacionDevuelveElArchivoConTipoYNombre(string formato, string tipoContenido, string nombre)
    {
        var (client, _) = CrearCliente();

        var response = await client.GetAsync($"/api/reportes/financiero/exportar/{formato}?{Rango}");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(tipoContenido, response.Content.Headers.ContentType?.MediaType);
        Assert.Equal(nombre, response.Content.Headers.ContentDisposition?.FileNameStar ?? response.Content.Headers.ContentDisposition?.FileName);
        Assert.NotEmpty(await response.Content.ReadAsByteArrayAsync());
    }

    [Fact]
    public async Task LaExportacionVuelveAConsultarEnElServidorSoloLosIndicadoresConRegistros()
    {
        var (client, ad) = CrearCliente();

        var response = await client.GetAsync("/api/reportes/operativo/exportar/excel?" + Rango);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(
            ["Generar Operativo 2026-11-01 2026-11-30", "Desglose op.ordenes Operativo 2026-11-01 2026-11-30"],
            ad.Consultas);
    }

    private (HttpClient Client, ReportesADFalso AccesoDatos) CrearCliente()
    {
        var ad = new ReportesADFalso();
        var client = _factory
            .WithWebHostBuilder(builder => builder.ConfigureTestServices(services =>
            {
                services.RemoveAll<IReportesAD>();
                services.AddSingleton<IReportesAD>(ad);
            }))
            .CreateClient();
        client.DefaultRequestHeaders.Add(TestAuthHandler.RoleHeader, CadisaRoles.Gerente);
        return (client, ad);
    }

    private sealed class ReportesADFalso : IReportesAD
    {
        public List<string> Consultas { get; } = [];

        public Task<ReporteResponse> GenerarAsync(ReporteFiltro filtro, CancellationToken ct)
        {
            Consultas.Add($"Generar {filtro.Tipo} {filtro.FechaInicio:yyyy-MM-dd} {filtro.FechaFin:yyyy-MM-dd}");
            return Task.FromResult(DatosReportes.Reporte(filtro.Tipo));
        }

        public Task<DesgloseResponse?> ObtenerDesgloseAsync(
            string codigoIndicador, DateOnly desde, DateOnly hasta, TipoReporte tipo, CancellationToken ct)
        {
            Consultas.Add($"Desglose {codigoIndicador} {tipo} {desde:yyyy-MM-dd} {hasta:yyyy-MM-dd}");
            return Task.FromResult(DatosReportes.Desglose(codigoIndicador));
        }
    }
}

// RM-09-01: los indicadores operativos se calculan con los estados que usa el sistema.
public sealed class RM0901IndicadoresOperativosTests
{
    [Fact]
    public async Task LasOrdenesCompletadasSonLasFinalizadasOTerminadas()
    {
        await using var db = new SGO.CADISA.Infrastructure.Persistence.CadisaDbContext(
            new Microsoft.EntityFrameworkCore.DbContextOptionsBuilder<SGO.CADISA.Infrastructure.Persistence.CadisaDbContext>()
                .UseInMemoryDatabase($"Reportes_{Guid.NewGuid()}")
                .Options);
        string[] estados = ["Finalizada", "Terminada", "Pendiente", "Asignada", "Cancelada"];
        for (var i = 0; i < estados.Length; i++)
        {
            db.Estados.Add(new Estado { EstadoID = i + 1, CategoriaEstadoID = 1, NombreEstado = estados[i] });
        }
        // Dos finalizadas, una terminada, una pendiente, una asignada, una cancelada y una fuera del rango.
        int[] estadoPorOrden = [1, 1, 2, 3, 4, 5];
        for (var i = 0; i < estadoPorOrden.Length; i++)
        {
            db.OrdenesCompletas.Add(new OrdenCompleta
            {
                OrdenCompletaID = i + 1,
                NumeroOrden = $"ORD-{i + 1:000000}",
                EstadoID = estadoPorOrden[i],
                Fecha = new DateTime(2026, 11, 10 + i),
            });
        }
        db.OrdenesCompletas.Add(new OrdenCompleta { OrdenCompletaID = 99, EstadoID = 1, Fecha = new DateTime(2026, 10, 1) });
        await db.SaveChangesAsync();

        var ad = new SGO.CADISA.Infrastructure.Persistence.AccesoDatos.ReportesAD(db);
        var reporte = await ad.GenerarAsync(
            new ReporteFiltro { Tipo = TipoReporte.Operativo, FechaInicio = DatosReportes.Desde, FechaFin = DatosReportes.Hasta },
            CancellationToken.None);
        var valores = reporte.Indicadores.ToDictionary(indicador => indicador.Codigo, indicador => indicador.Valor);

        Assert.Equal(6m, valores["op.ordenes"]);
        Assert.Equal(3m, valores["op.ordenesCompletadas"]);
        Assert.Equal(2m, valores["op.ordenesPendientes"]);

        var desglose = await ad.ObtenerDesgloseAsync(
            "op.ordenesCompletadas", DatosReportes.Desde, DatosReportes.Hasta, TipoReporte.Operativo, CancellationToken.None);
        Assert.Equal("op.ordenesCompletadas", desglose!.IndicadorCodigo);
        Assert.Equal(
            ["ORD-000001", "ORD-000002", "ORD-000003"],
            desglose.Registros.Cast<OrdenDesgloseItem>().Select(orden => orden.NumeroOrden));

        var desglosePendientes = await ad.ObtenerDesgloseAsync(
            "op.ordenesPendientes", DatosReportes.Desde, DatosReportes.Hasta, TipoReporte.Operativo, CancellationToken.None);
        Assert.Equal("op.ordenesPendientes", desglosePendientes!.IndicadorCodigo);
        Assert.Equal(
            ["ORD-000004", "ORD-000005"],
            desglosePendientes.Registros.Cast<OrdenDesgloseItem>().Select(orden => orden.NumeroOrden));
    }
}
