using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.Logicas;
using SGO.CADISA.Application.Objetos;
using Xunit;

namespace SGO.CADISA.Api.Tests;

public sealed class RQNF015RegistroIntegracionTests
{
    private sealed class FakeRegistroClienteAD : IRegistroClienteAD
    {
        public int LlamadasPersonaFisica { get; private set; }
        public int LlamadasPersonaJuridica { get; private set; }
        public int LlamadasExisteCliente { get; private set; }

        public Task<bool> ExisteClientePorIdentificacionAsync(string id, int tipo, CancellationToken ct = default)
        {
            LlamadasExisteCliente++;
            return Task.FromResult(false);
        }

        public Task<int> RegistrarPersonaFisicaAsync(Persona p, Telefono t, Correo c, Direccion d, Cliente cl, CancellationToken ct = default)
        {
            LlamadasPersonaFisica++;
            return Task.FromResult(1);
        }

        public Task<int> RegistrarPersonaJuridicaAsync(Empresa e, Telefono t, Correo c, Direccion d, Cliente cl, CancellationToken ct = default)
        {
            LlamadasPersonaJuridica++;
            return Task.FromResult(1);
        }

        public Task<bool> ExisteDistritoAsync(int distritoId, CancellationToken ct = default)
            => Task.FromResult(distritoId == 1);

        public Task<bool> ExisteTipoPagoAsync(int tipoPagoId, CancellationToken ct = default)
            => Task.FromResult(tipoPagoId == 1);

        public Task<int?> ObtenerEstadoActivoClienteAsync(CancellationToken ct = default)
            => Task.FromResult<int?>(4);
    }

    private static RegistrarClienteRequest RequestValido() => new()
    {
        TipoClienteID = 1,
        Cedula = "123456789",
        Nombre = "Juan",
        Apellido1 = "Perez",
        Apellido2 = "Lopez",
        Telefono = "88888888",
        Correo = "juan@dominio.com",
        DistritoID = 1,
        DireccionExacta = "Casa 1",
        TipoPagoID = 1,
        EstadoID = 1
    };

    [Fact]
    public async Task RequestValidoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);

        var resultado = await logica.RegistrarAsync(RequestValido());

        Assert.True(resultado.EsExitoso);
        Assert.Equal(1, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task CedulaInvalidaNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.Cedula = "123";

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("cedula"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
        Assert.Equal(0, fake.LlamadasPersonaJuridica);
    }

    [Fact]
    public async Task CorreoInvalidoNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.Correo = "noesuncorreo";

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("correo"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task TelefonoInvalidoNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.Telefono = "123";

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("telefono"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task DistritoInexistenteNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.DistritoID = 99999;

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("distritoID"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task TipoPagoInexistenteNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.TipoPagoID = 99999;

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("tipoPagoID"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task MultiplesErroresDevuelveTodosLosCampos()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.Cedula = "1";
        req.Correo = "malo";
        req.Telefono = "1";

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("cedula"));
        Assert.True(resultado.Errores.ContainsKey("correo"));
        Assert.True(resultado.Errores.ContainsKey("telefono"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task PersonaJuridicaSinRazonSocialNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.TipoClienteID = 2;
        req.Cedula = "1234567890";
        req.RazonSocial = "";

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("razonSocial"));
        Assert.Equal(0, fake.LlamadasPersonaJuridica);
    }

    [Fact]
    public async Task NombreMuyLargoNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.Nombre = new string('a', 150);

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("nombre"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task DireccionVaciaNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.DireccionExacta = "";

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("direccionExacta"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
    }

    [Fact]
    public async Task TipoClienteInvalidoNoLlamaAlRepositorio()
    {
        var fake = new FakeRegistroClienteAD();
        var logica = new RegistroClienteLogica(fake);
        var req = RequestValido();
        req.TipoClienteID = 99;

        var resultado = await logica.RegistrarAsync(req);

        Assert.False(resultado.EsExitoso);
        Assert.True(resultado.Errores.ContainsKey("tipoClienteID"));
        Assert.Equal(0, fake.LlamadasPersonaFisica);
        Assert.Equal(0, fake.LlamadasPersonaJuridica);
    }
}
