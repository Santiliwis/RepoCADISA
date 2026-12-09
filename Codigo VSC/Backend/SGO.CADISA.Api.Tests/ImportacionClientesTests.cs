using System.IO.Compression;
using System.Text;
using System.Xml.Linq;
using SGO.CADISA.Application.Objetos;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// RM-10-01: importar clientes históricos desde Excel (.xlsx) con prevalidación y reporte.
public sealed class ImportacionClientesTests
{
    private static CatalogosImportacionClientes CatalogosBase(params string[] cedulasExistentes) => new(
        new HashSet<string>(cedulasExistentes, StringComparer.OrdinalIgnoreCase),
        [
            new DistritoCatalogoImportacion(101, "San José", "San José", "Carmen"),
            new DistritoCatalogoImportacion(401, "Heredia", "Heredia", "Heredia"),
        ],
        [
            new TipoPagoCatalogoImportacion(1, "Contado"),
            new TipoPagoCatalogoImportacion(2, "Crédito"),
        ]);

    [Fact]
    public void LaPlantillaAutorizadaContieneDosFilasDeEjemploValidas()
    {
        var bytes = ReglasImportacionClientes.GenerarPlantillaExcel();

        var evaluacion = ReglasImportacionClientes.Evaluar("plantilla.xlsx", bytes, CatalogosBase());

        Assert.False(evaluacion.Resultado.TieneErroresCriticos);
        Assert.True(evaluacion.Resultado.PuedeImportar);
        Assert.Equal(2, evaluacion.Resultado.TotalFilas);
        Assert.Equal(2, evaluacion.Resultado.FilasValidas);
        Assert.Equal(0, evaluacion.Resultado.FilasDuplicadas);
        Assert.Equal(0, evaluacion.Resultado.FilasConError);
        Assert.Equal(2, evaluacion.FilasParaInsertar.Count);
        Assert.Null(evaluacion.Resultado.ReporteErroresBase64);
    }

    [Fact]
    public void PrevalidacionClasificaFilasValidasDuplicadasYConError()
    {
        var excel = ConstruirExcelConSharedStrings(
            [.. ReglasImportacionClientes.ColumnasObligatorias],
            // Fila 2: válida (persona física)
            ["Persona física", "105550666", "Elena", "Mora", "Solís", "", "88112233", "elena@ejemplo.cr", "San José", "Central", "Carmen", "200 m norte del parque", "Contado"],
            // Fila 3: duplicada en la base de datos
            ["Persona jurídica", "3101555666", "", "", "", "Inversiones del Valle S. A.", "22334455", "contacto@valle.cr", "Heredia", "Central", "Heredia", "Bodega 4", "Crédito"],
            // Fila 4: duplicada dentro del mismo archivo (misma cédula que la fila 2)
            ["Persona física", "1-0555-0666", "Elena", "Mora", "Solís", "", "88112233", "elena2@ejemplo.cr", "San José", "Central", "Carmen", "Otra dirección", "Contado"],
            // Fila 5: con errores de formato (cédula corta y correo inválido)
            ["Persona física", "12345", "Mario", "Castro", "", "", "8899", "correo-invalido", "San José", "Central", "Carmen", "Av. Central", "Contado"]);

        var evaluacion = ReglasImportacionClientes.Evaluar("lote.xlsx", excel, CatalogosBase("3101555666"));

        Assert.Equal(4, evaluacion.Resultado.TotalFilas);
        Assert.Equal(1, evaluacion.Resultado.FilasValidas);
        Assert.Equal(2, evaluacion.Resultado.FilasDuplicadas);
        Assert.Equal(1, evaluacion.Resultado.FilasConError);
        Assert.True(evaluacion.Resultado.TieneErroresCriticos);
        Assert.False(evaluacion.Resultado.PuedeImportar);
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 5 && e.Campo == "Identificacion");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 5 && e.Campo == "Telefono");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 5 && e.Campo == "Correo");
        Assert.NotNull(evaluacion.Resultado.ReporteErroresBase64);
    }

    [Fact]
    public void LoteConValidasYDuplicadasSinErroresCriticosSePuedeImportar()
    {
        var plantilla = ReglasImportacionClientes.GenerarPlantillaExcel();

        // La cédula jurídica 3101555666 ya existe en la base; la física 105550666 es nueva.
        var evaluacion = ReglasImportacionClientes.Evaluar("lote.xlsx", plantilla, CatalogosBase("3101555666"));

        Assert.False(evaluacion.Resultado.TieneErroresCriticos);
        Assert.True(evaluacion.Resultado.PuedeImportar);
        Assert.Equal(1, evaluacion.Resultado.FilasValidas);
        Assert.Equal(1, evaluacion.Resultado.FilasDuplicadas);
        Assert.Equal(0, evaluacion.Resultado.FilasConError);
        var unica = Assert.Single(evaluacion.FilasParaInsertar);
        Assert.Equal("105550666", unica.Identificacion);
    }

    [Fact]
    public void ArchivoConColumnasObligatoriasAusentesSeRechazaConReporteDescargable()
    {
        var excelIncompleto = ConstruirExcelConSharedStrings(
            ["TipoCliente", "Identificacion", "Nombre"],
            ["Persona física", "105550666", "Elena"]);

        var evaluacion = ReglasImportacionClientes.Evaluar("incompleto.xlsx", excelIncompleto, CatalogosBase());

        Assert.True(evaluacion.Resultado.TieneErroresCriticos);
        Assert.False(evaluacion.Resultado.PuedeImportar);
        Assert.NotEmpty(evaluacion.Resultado.ColumnasFaltantes);
        Assert.Contains("Telefono", evaluacion.Resultado.ColumnasFaltantes);
        Assert.Empty(evaluacion.FilasParaInsertar);
        Assert.NotNull(evaluacion.Resultado.ReporteErroresBase64);

        var bytesReporte = Convert.FromBase64String(evaluacion.Resultado.ReporteErroresBase64!);
        using var zip = new ZipArchive(new MemoryStream(bytesReporte), ZipArchiveMode.Read);
        Assert.NotNull(zip.GetEntry("xl/worksheets/sheet1.xml"));
    }

    [Fact]
    public void ArchivoQueNoEsExcelSeRechazaSinExcepcion()
    {
        var contenidoTexto = Encoding.UTF8.GetBytes("no soy un archivo zip ni xlsx");

        var evaluacion = ReglasImportacionClientes.Evaluar("falso.xlsx", contenidoTexto, CatalogosBase());

        Assert.True(evaluacion.Resultado.TieneErroresCriticos);
        Assert.False(evaluacion.Resultado.PuedeImportar);
        Assert.Single(evaluacion.Resultado.Errores);
        Assert.Equal("Archivo", evaluacion.Resultado.Errores[0].Campo);
    }

    [Fact]
    public void RechazaExtensionDistintaAXlsx()
    {
        var plantilla = ReglasImportacionClientes.GenerarPlantillaExcel();

        var evaluacion = ReglasImportacionClientes.Evaluar("clientes.csv", plantilla, CatalogosBase());

        Assert.True(evaluacion.Resultado.TieneErroresCriticos);
        Assert.False(evaluacion.Resultado.PuedeImportar);
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Campo == "Archivo" && e.Mensaje.Contains(".xlsx"));
    }

    [Fact]
    public void RechazaCamposCruzadosCedulasInvalidasTelefonosInvalidosYNombresConNumeros()
    {
        var excel = ConstruirExcelConSharedStrings(
            [.. ReglasImportacionClientes.ColumnasObligatorias],
            // Fila 2: física con cédula ceros, nombre con números, razón social llena y teléfono que empieza en 1
            ["Persona física", "000000000", "Juan123", "=Mora", "Solís", "Empresa Indebida", "12345678", "juan@ejemplo.cr", "San José", "Central", "Carmen", "Av 1", "Contado"],
            // Fila 3: jurídica con cédula que no inicia en 3 y nombre personal lleno
            ["Persona jurídica", "4101555666", "Ana", "Pérez", "", "Servicios CR S.A.", "88888888", "servicios@ejemplo.cr", "Heredia", "Central", "Heredia", "Bodega 2", "Crédito"]);

        var evaluacion = ReglasImportacionClientes.Evaluar("invalido.xlsx", excel, CatalogosBase());

        Assert.True(evaluacion.Resultado.TieneErroresCriticos);
        Assert.False(evaluacion.Resultado.PuedeImportar);
        Assert.Equal(2, evaluacion.Resultado.FilasConError);
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 2 && e.Campo == "Identificacion");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 2 && e.Campo == "Nombre");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 2 && e.Campo == "PrimerApellido");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 2 && e.Campo == "RazonSocial");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 2 && e.Campo == "Telefono");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 3 && e.Campo == "Identificacion");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 3 && e.Campo == "Nombre");
        Assert.Contains(evaluacion.Resultado.Errores, e => e.Fila == 3 && e.Campo == "Telefono");
    }

    private static byte[] ConstruirExcelConSharedStrings(params string[][] filas)
    {
        XNamespace nsMain = "http://schemas.openxmlformats.org/spreadsheetml/2006/main";
        XNamespace nsRels = "http://schemas.openxmlformats.org/package/2006/relationships";
        XNamespace nsCt = "http://schemas.openxmlformats.org/package/2006/content-types";
        XNamespace rNs = "http://schemas.openxmlformats.org/officeDocument/2006/relationships";

        var shared = new List<string>();
        var sheetData = new XElement(nsMain + "sheetData");

        for (var r = 0; r < filas.Length; r++)
        {
            var numFila = r + 1;
            var rowEl = new XElement(nsMain + "row", new XAttribute("r", numFila));
            var celdas = filas[r];

            for (var c = 0; c < celdas.Length; c++)
            {
                var valor = celdas[c];
                if (string.IsNullOrEmpty(valor))
                    continue; // Celda vacía omitida a propósito para comprobar referencias A..M.

                var colRef = $"{(char)('A' + c)}{numFila}";
                var idx = shared.Count;
                shared.Add(valor);

                rowEl.Add(new XElement(nsMain + "c",
                    new XAttribute("r", colRef),
                    new XAttribute("t", "s"),
                    new XElement(nsMain + "v", idx)));
            }

            sheetData.Add(rowEl);
        }

        var sst = new XElement(nsMain + "sst",
            shared.Select(texto => new XElement(nsMain + "si", new XElement(nsMain + "t", texto))));

        using var ms = new MemoryStream();
        using (var zip = new ZipArchive(ms, ZipArchiveMode.Create, leaveOpen: true))
        {
            Guardar(zip, "[Content_Types].xml", new XDocument(new XElement(nsCt + "Types")));
            Guardar(zip, "_rels/.rels", new XDocument(new XElement(nsRels + "Relationships")));
            Guardar(zip, "xl/workbook.xml", new XDocument(new XElement(nsMain + "workbook", new XAttribute(XNamespace.Xmlns + "r", rNs.NamespaceName))));
            Guardar(zip, "xl/sharedStrings.xml", new XDocument(sst));
            Guardar(zip, "xl/worksheets/sheet1.xml", new XDocument(new XElement(nsMain + "worksheet", sheetData)));
        }

        return ms.ToArray();

        static void Guardar(ZipArchive archivo, string ruta, XDocument doc)
        {
            using var s = archivo.CreateEntry(ruta).Open();
            doc.Save(s);
        }
    }
}
