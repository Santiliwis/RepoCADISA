using Microsoft.AspNetCore.Identity;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.InterfazLN;
using SGO.CADISA.Application.Objetos;
using System.Text.RegularExpressions;

namespace SGO.CADISA.Application.LogicaNegocio.UserModule;

public class CambiarContraseña(
    IUsuarioLN comprobarUsuario,
    IUsuarioAD usuarioAD,
    IPasswordHasher<Usuario> passwordHasher)
{
    public async Task<CambioContraseñaResultado> CambiarContraseñaAsync(
        int usuarioId,
        string contraseñaIngresada,
        string contraseñaNueva,
        CancellationToken cancellationToken = default)
    {
        var contraseñaCorrecta =
            await comprobarUsuario.ComprobarContraseñaAsync(
                usuarioId,
                contraseñaIngresada,
                cancellationToken);

        if (!contraseñaCorrecta)
        {
            return new CambioContraseñaResultado(
                false,
                ["La contraseña actual no es correcta."]);
        }

        var criteriosIncumplidos = ObtenerCriteriosIncumplidos(
            contraseñaNueva);

        if (criteriosIncumplidos.Count > 0)
        {
            return new CambioContraseñaResultado(
                false,
                criteriosIncumplidos);
        }

        var passwordHashActual = await usuarioAD.ObtenerPasswordHashAsync(
            usuarioId,
            cancellationToken);

        if (passwordHashActual is not null)
        {
            var resultadoContraseñaRepetida =
                passwordHasher.VerifyHashedPassword(
                    new Usuario { UsuarioId = usuarioId },
                    passwordHashActual,
                    contraseñaNueva);

            if (resultadoContraseñaRepetida != PasswordVerificationResult.Failed)
            {
                return new CambioContraseñaResultado(
                    false,
                    ["No puede reutilizar una contraseña anterior."]);
            }
        }

        var usuario = new Usuario
        {
            UsuarioId = usuarioId,
            PasswordHash = passwordHasher.HashPassword(
                new Usuario { UsuarioId = usuarioId },
                contraseñaNueva)
        };

        var actualizado = await usuarioAD.ActualizarContraseñaAsync(
            usuario,
            cancellationToken);

        return actualizado
            ? new CambioContraseñaResultado(true, [])
            : new CambioContraseñaResultado(
                false,
                ["No fue posible actualizar la contraseña."]);
    }

    private static List<string> ObtenerCriteriosIncumplidos(
        string contraseñaNueva)
    {
        var criterios = new List<string>();

        if (contraseñaNueva.Length < 12)
        {
            criterios.Add("Debe tener al menos 12 caracteres.");
        }

        if (!Regex.IsMatch(contraseñaNueva, "[A-Z]"))
        {
            criterios.Add("Debe incluir al menos una letra mayúscula.");
        }

        if (!Regex.IsMatch(contraseñaNueva, "[a-z]"))
        {
            criterios.Add("Debe incluir al menos una letra minúscula.");
        }

        if (!Regex.IsMatch(contraseñaNueva, "[0-9]"))
        {
            criterios.Add("Debe incluir al menos un número.");
        }

        if (!Regex.IsMatch(contraseñaNueva, "[^a-zA-Z0-9]"))
        {
            criterios.Add("Debe incluir al menos un carácter especial.");
        }

        return criterios;
    }
}

public sealed record CambioContraseñaResultado(
    bool Actualizada,
    IReadOnlyList<string> CriteriosIncumplidos);

