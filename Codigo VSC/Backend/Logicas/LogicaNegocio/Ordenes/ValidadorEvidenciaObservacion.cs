
using System;
using System.IO;

namespace SGO.CADISA.Application.LogicaNegocio.Ordenes;

public static class ValidadorEvidenciaObservacion
{
    public const long TamanoMaximoBytes = 5 * 1024 * 1024;

    public static string? Validar(
        string nombreArchivo,
        string? tipoContenido,
        long tamanoBytes,
        ReadOnlySpan<byte> encabezado)
    {
        const string formatos = "JPG, JPEG, PNG y WEBP";

        if (tamanoBytes <= 0)
        {
            return "Debe seleccionar una fotografía válida.";
        }

        if (tamanoBytes > TamanoMaximoBytes)
        {
            return "La fotografía supera el tamaño máximo de 5 MB. " +
                   $"Formatos permitidos: {formatos}.";
        }

        string extension = Path.GetExtension(nombreArchivo)
            .ToLowerInvariant();

        string? tipoEsperado = extension switch
        {
            ".jpg" or ".jpeg" => "image/jpeg",
            ".png" => "image/png",
            ".webp" => "image/webp",
            _ => null
        };

        if (tipoEsperado is null ||
            !string.Equals(tipoContenido, tipoEsperado,
                StringComparison.OrdinalIgnoreCase))
        {
            return $"Formato no permitido. Utilice {formatos}. " +
                   "Tamaño máximo: 5 MB.";
        }

        bool firmaValida = extension switch
        {
            ".jpg" or ".jpeg" =>
                encabezado.Length >= 3 &&
                encabezado[0] == 0xFF &&
                encabezado[1] == 0xD8 &&
                encabezado[2] == 0xFF,

            ".png" =>
                encabezado.StartsWith(
                    new byte[] { 137, 80, 78, 71, 13, 10, 26, 10 }),

            ".webp" =>
                encabezado.Length >= 12 &&
                encabezado[..4].SequenceEqual("RIFF"u8) &&
                encabezado.Slice(8, 4).SequenceEqual("WEBP"u8),

            _ => false
        };

        if (!firmaValida)
        {
            return "El contenido del archivo no corresponde " +
                   "a una fotografía válida.";
        }

        return null;
    }
}
