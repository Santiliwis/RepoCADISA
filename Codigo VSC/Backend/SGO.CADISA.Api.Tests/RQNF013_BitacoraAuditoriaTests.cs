using System.Net;
using SGO.CADISA.Api.Authorization;
using SGO.CADISA.Application.Objetos;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// SCRUM-57 / RQNF-013: pruebas de bitácora y auditoría de accesos, operaciones CRUD y financieras.
public sealed class RQNF013BitacoraAuditoriaTests : IClassFixture<CadisaApiFactory>
{
    private readonly CadisaApiFactory _factory;

    public RQNF013BitacoraAuditoriaTests(CadisaApiFactory factory) => _factory = factory;

    [Theory]
    [InlineData("InicioSesion", "Acceso y seguridad", "Sesión")]
    [InlineData("AccesoRechazado", "Acceso y seguridad", "Sesión")]
    [InlineData("CierreSesion", "Acceso y seguridad", "Sesión")]
    [InlineData("CuentaActivada", "Acceso y seguridad", "Usuario")]
    [InlineData("ActivacionRenovada", "Acceso y seguridad", "Usuario")]
    [InlineData("SolicitudResetContrasena", "Acceso y seguridad", "Usuario")]
    [InlineData("ResetContrasenaExitoso", "Acceso y seguridad", "Usuario")]
    [InlineData("ContrasenaCambiada", "Acceso y seguridad", "Usuario")]
    [InlineData("CuentaCreada", "Acceso y seguridad", "Usuario")]
    [InlineData("RolCambiado", "Acceso y seguridad", "Usuario")]
    [InlineData("ExportacionDenegadaPermiso", "Acceso y seguridad", "Orden")]
    [InlineData("ExportacionDenegadaNoAutenticado", "Acceso y seguridad", "Orden")]
    [InlineData("SolicitudResetContrasenaRechazada", "Acceso y seguridad", "Usuario")]
    [InlineData("ResetContrasenaFracaso", "Acceso y seguridad", "Usuario")]
    [InlineData("EventoNoCatalogado", "Administración", "Sistema")]
    [InlineData("ClienteRegistrado", "Clientes", "Cliente")]
    [InlineData("ClienteActualizado", "Clientes", "Cliente")]
    [InlineData("ServicioRegistrado", "Servicios", "Servicio")]
    [InlineData("ServicioActualizado", "Servicios", "Servicio")]
    [InlineData("OrdenCreada", "Órdenes", "Orden")]
    [InlineData("OrdenActualizada", "Órdenes", "Orden")]
    [InlineData("TecnicoAsignado", "Órdenes", "Orden")]
    [InlineData("TecnicoReasignado", "Órdenes", "Orden")]
    [InlineData("EstadoOrdenCambiado", "Órdenes", "Orden")]
    [InlineData("ObservacionOrdenRegistrada", "Órdenes", "Orden")]
    [InlineData("OrdenExportada", "Órdenes", "Orden")]
    [InlineData("ReporteExportado", "Administración", "Reporte")]
    [InlineData("FacturaGenerada", "Facturación y pagos", "Factura")]
    [InlineData("PagoRegistrado", "Facturación y pagos", "Pago")]
    [InlineData("ImportacionClientes", "Administración", "Cliente")]
    [InlineData("RegistroDesactivado", "Administración", "Registro")]
    [InlineData("RegistroReactivado", "Administración", "Registro")]
    public void ClasificaEventosCriticosPorCategoriaYEntidad(
        string evento,
        string categoriaEsperada,
        string entidadEsperada)
    {
        var (categoria, entidad) = ReglasBitacoraAuditoria.ClasificarEvento(evento);

        Assert.Equal(categoriaEsperada, categoria);
        Assert.Equal(entidadEsperada, entidad);
    }

    [Theory]
    [InlineData("RegistroDesactivado", "Tipo=Usuario;Id=4;Motivo=Fin de contrato", "Usuario")]
    [InlineData("RegistroReactivado", "Tipo=Cliente;Id=9", "Cliente")]
    [InlineData("RegistroDesactivado", "Tipo=Tecnico;Id=2;Motivo=Incapacidad", "Empleado")]
    [InlineData("FacturaGenerada", "Entidad=Factura;FacturaID=7;Numero=F-00000007", "Factura")]
    [InlineData("PagoRegistrado", "Entidad=Pago;PagoID=3;FacturaID=7;Monto=15000.00", "Pago")]
    public void ResuelveEntidadEspecificaAPartirDelDetalle(
        string evento,
        string detalle,
        string entidadEsperada)
    {
        Assert.Equal(entidadEsperada, ReglasBitacoraAuditoria.ResolverEntidad(evento, detalle));
    }

    [Theory]
    [InlineData("RegistroDesactivado", "Tipo=Cliente;Id=9;Motivo=Inactivo", "Clientes")]
    [InlineData("RegistroReactivado", "Tipo=Cliente;Id=9", "Clientes")]
    [InlineData("RegistroDesactivado", "Tipo=Usuario;Id=4;Motivo=Fin de contrato", "Acceso y seguridad")]
    [InlineData("RegistroDesactivado", "Tipo=Tecnico;Id=2;Motivo=Incapacidad", "Administración")]
    [InlineData("ClienteRegistrado", "ClienteID=5", "Clientes")]
    public void ResuelveCategoriaEspecificaParaDesactivacionYReactivacion(
        string evento,
        string detalle,
        string categoriaEsperada)
    {
        Assert.Equal(categoriaEsperada, ReglasBitacoraAuditoria.ResolverCategoria(evento, detalle));
    }

    [Fact]
    public void NormalizaYTruncaDetalleAlMaximoDe200Caracteres()
    {
        var textoLargo = "  " + new string('X', 260) + "  ";
        var normalizado = ReglasBitacoraAuditoria.NormalizarDetalle(textoLargo);

        Assert.Equal(ReglasBitacoraAuditoria.LargoMaximoDetalle, normalizado.Length);
        Assert.Equal(string.Empty, ReglasBitacoraAuditoria.NormalizarDetalle("   "));
        Assert.Equal(string.Empty, ReglasBitacoraAuditoria.NormalizarDetalle(null));
    }

    [Theory]
    [InlineData(0, null, false)]
    [InlineData(201, null, false)]
    [InlineData(50, "Categoría inexistente", false)]
    [InlineData(50, null, true)]
    [InlineData(100, "Facturación y pagos", true)]
    [InlineData(25, "Acceso y seguridad", true)]
    public void ValidaParametrosDelFiltroDeBitacora(int limite, string? categoria, bool esValido)
    {
        var error = ReglasBitacoraAuditoria.ValidarFiltro(new FiltroBitacoraAuditoria
        {
            Limite = limite,
            Categoria = categoria,
        });

        Assert.Equal(esValido, error is null);
    }

    [Fact]
    public void ResuelveIdentidadDelActorConPrioridadCorrecta()
    {
        Assert.Equal(
            "Ana Solís (admin@cadisa.local)",
            ReglasBitacoraAuditoria.ResolverActor("Ana Solís", "admin@cadisa.local", null, null, null, 1, null));

        Assert.Equal(
            "Carlos Técnico (tecnico@cadisa.local)",
            ReglasBitacoraAuditoria.ResolverActor(null, null, "Carlos Técnico", "tecnico@cadisa.local", null, null, 3));

        Assert.Equal(
            "intento@externo.cr",
            ReglasBitacoraAuditoria.ResolverActor(null, null, null, null, "intento@externo.cr", null, null));

        Assert.Equal(
            "Usuario #7",
            ReglasBitacoraAuditoria.ResolverActor(null, null, null, null, null, 7, null));

        Assert.Equal(
            "Anónimo / Sistema",
            ReglasBitacoraAuditoria.ResolverActor(null, null, null, null, null, null, null));
    }

    [Theory]
    [InlineData("/api/administracion/bitacora?limite=0")]
    [InlineData("/api/administracion/bitacora?limite=300")]
    [InlineData("/api/administracion/bitacora?categoria=Invalida")]
    public async Task EndpointBitacoraRechazaFiltrosInvalidosConBadRequest(string ruta)
    {
        using var client = _factory.CreateClientForRole(CadisaRoles.Administrador);
        var response = await client.GetAsync(ruta);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }
}
