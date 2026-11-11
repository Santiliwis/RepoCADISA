using SGO.CADISA.Application.LogicaNegocio.Ordenes;
using Xunit;

namespace SGO.CADISA.Api.Tests;

// RM-06-02 (transiciones del técnico) y RM-06-03 (fotografías de las observaciones).
public sealed class TecnicoEnCampoTests
{
    private static readonly byte[] FirmaJpg = [0xFF, 0xD8, 0xFF, 0xE0];
    private static readonly byte[] FirmaPng = [137, 80, 78, 71, 13, 10, 26, 10];
    private static readonly byte[] FirmaWebp = "RIFF\0\0\0\0WEBPVP8 "u8.ToArray();

    [Theory]
    [InlineData("Asignada", "En proceso")]
    [InlineData("asignada", "EN PROCESO")]
    [InlineData("En proceso", "Finalizada")]
    [InlineData("Asignada", "Reprogramada")]
    [InlineData("En proceso", "Reprogramada")]
    public void TransicionValidaSePermite(string actual, string solicitado)
    {
        Assert.True(TransicionesEstadoTecnico.EsTransicionPermitida(actual, solicitado));
    }

    [Theory]
    [InlineData("Asignada", "Finalizada")]
    [InlineData("Finalizada", "En proceso")]
    [InlineData("Reprogramada", "En proceso")]
    [InlineData("Pendiente", "En proceso")]
    [InlineData("En proceso", "Asignada")]
    [InlineData("Asignada", "")]
    [InlineData("Asignada", null)]
    public void TransicionInvalidaSeRechaza(string? actual, string? solicitado)
    {
        Assert.False(TransicionesEstadoTecnico.EsTransicionPermitida(actual, solicitado));
    }

    [Fact]
    public void MensajeDeTransicionInvalidaIndicaLaSiguienteValida()
    {
        var mensaje = TransicionesEstadoTecnico.ObtenerMensajeTransicionInvalida("Asignada", "Finalizada");

        Assert.Contains("En proceso", mensaje, StringComparison.Ordinal);
    }

    [Fact]
    public void SoloReprogramarExigeMotivo()
    {
        Assert.True(TransicionesEstadoTecnico.RequiereMotivo("Reprogramada"));
        Assert.False(TransicionesEstadoTecnico.RequiereMotivo("En proceso"));
        Assert.False(TransicionesEstadoTecnico.RequiereMotivo("Finalizada"));
    }

    [Theory]
    [InlineData("foto.jpg", "image/jpeg")]
    [InlineData("foto.JPEG", "image/jpeg")]
    [InlineData("foto.png", "image/png")]
    [InlineData("foto.webp", "image/webp")]
    public void FotografiaPermitidaSeAcepta(string nombre, string tipo)
    {
        var firma = tipo switch
        {
            "image/png" => FirmaPng,
            "image/webp" => FirmaWebp,
            _ => FirmaJpg,
        };

        Assert.Null(ValidadorEvidenciaObservacion.Validar(nombre, tipo, 1024, firma));
    }

    [Fact]
    public void FotografiaDeMasDeCincoMegasSeRechaza()
    {
        var error = ValidadorEvidenciaObservacion.Validar(
            "foto.jpg", "image/jpeg", ValidadorEvidenciaObservacion.TamanoMaximoBytes + 1, FirmaJpg);

        Assert.NotNull(error);
        Assert.Contains("5 MB", error, StringComparison.Ordinal);
    }

    [Theory]
    [InlineData("documento.pdf", "application/pdf")]
    [InlineData("foto.gif", "image/gif")]
    [InlineData("foto.png", "image/jpeg")]
    public void FormatoNoPermitidoSeRechazaEInformaLosAceptados(string nombre, string tipo)
    {
        var error = ValidadorEvidenciaObservacion.Validar(nombre, tipo, 1024, FirmaPng);

        Assert.NotNull(error);
        Assert.Contains("JPG, JPEG, PNG y WEBP", error, StringComparison.Ordinal);
    }

    [Fact]
    public void ArchivoRenombradoComoImagenSeRechaza()
    {
        var error = ValidadorEvidenciaObservacion.Validar("foto.jpg", "image/jpeg", 1024, "%PDF-1.7"u8);

        Assert.NotNull(error);
    }

    [Fact]
    public void ArchivoVacioSeRechaza()
    {
        Assert.NotNull(ValidadorEvidenciaObservacion.Validar("foto.jpg", "image/jpeg", 0, FirmaJpg));
    }
}
