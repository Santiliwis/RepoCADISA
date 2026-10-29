using SGO.CADISA.Infrastructure.Servicios;

namespace SGO.CADISA.Api.Tests;

public sealed class PlantillaCorreoTests
{
    [Fact]
    public void IncluyeLogoEnlaceYCodigoYEscapaLosDatosDelUsuario()
    {
        var html = PlantillaCorreo.Crear(
            titulo: "Restablezca su contraseña",
            nombre: "Ana <script>",
            mensaje: "Mensaje de prueba.",
            textoBoton: "Crear nueva contraseña",
            enlace: "http://localhost:5173/restablecer-contrasena?token=ABC&x=1",
            codigo: "ABC123",
            vigencia: "Vence en 30 minutos.",
            notaFinal: "Ignore si no lo pidió.");

        Assert.Contains($"cid:{PlantillaCorreo.LogoCid}", html);
        Assert.Contains("href=\"http://localhost:5173/restablecer-contrasena?token=ABC&amp;x=1\"", html);
        Assert.Contains("ABC123", html);
        Assert.Contains("Hola, Ana &lt;script&gt;:", html);
        Assert.DoesNotContain("<script>", html);
        Assert.NotNull(RecursosMarca.Logo);
    }
}
