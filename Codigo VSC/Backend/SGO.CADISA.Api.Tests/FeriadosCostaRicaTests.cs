using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.LogicaNegocio.Ordenes;
using SGO.CADISA.Application.Objetos;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class FeriadosCostaRicaTests
{
    [Theory]
    [InlineData(2026, 1, 1, "Año Nuevo")]
    [InlineData(2026, 4, 2, "Jueves Santo")]
    [InlineData(2026, 4, 3, "Viernes Santo")]
    [InlineData(2026, 5, 1, "Día Internacional del Trabajo")]
    [InlineData(2026, 9, 15, "Día de la Independencia")]
    [InlineData(2026, 12, 25, "Navidad")]
    public void IdentificaFeriadosOficialesDeCostaRica(int anio, int mes, int dia, string esperado)
    {
        var fecha = new DateOnly(anio, mes, dia);
        Assert.True(FeriadosCostaRica.EsFeriado(fecha));
        Assert.Equal(esperado, FeriadosCostaRica.ObtenerFeriado(fecha));
    }

    [Theory]
    [InlineData(2026, 3, 18)]
    [InlineData(2026, 11, 20)]
    [InlineData(2026, 12, 24)]
    public void NoMarcaDiasHabilesComoFeriado(int anio, int mes, int dia)
    {
        var fecha = new DateOnly(anio, mes, dia);
        Assert.False(FeriadosCostaRica.EsFeriado(fecha));
        Assert.Null(FeriadosCostaRica.ObtenerFeriado(fecha));
    }

    [Fact]
    public async Task CrearOrdenRechazaFechaEnFeriadoOficial()
    {
        var ad = new CrearOrdenADFalso();
        var logica = new CrearOrdenServicioLogica(ad);
        var proximoNavidad = new DateTime(DateTime.Today.Year + 1, 12, 25);

        var resultado = await logica.CrearAsync(new CrearOrdenServicioRequest
        {
            ClienteID = 1,
            DireccionID = 1,
            FechaServicio = proximoNavidad,
            Prioridad = "Normal",
            Servicios = [new CrearOrdenServicioDetalleRequest { ServicioID = 1, Cantidad = 1 }],
        });

        Assert.False(resultado.Exitoso);
        Assert.True(resultado.Errores.ContainsKey("fechaServicio"));
        Assert.Contains("Navidad", resultado.Errores["fechaServicio"][0]);
        Assert.False(ad.FueInvocado);
    }

    private sealed class CrearOrdenADFalso : ICrearOrdenServicioAD
    {
        public bool FueInvocado { get; private set; }

        public Task<ResultadoCrearOrdenServicio> CrearAsync(
            CrearOrdenServicioRequest request,
            CancellationToken cancellationToken = default)
        {
            FueInvocado = true;
            return Task.FromResult(new ResultadoCrearOrdenServicio { Exitoso = true });
        }
    }
}
