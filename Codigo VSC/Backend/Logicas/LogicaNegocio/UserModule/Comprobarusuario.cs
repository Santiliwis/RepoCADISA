using Microsoft.AspNetCore.Identity;
using SGO.CADISA.Application.InterfazAD;
using SGO.CADISA.Application.InterfazLN;
using SGO.CADISA.Application.Objetos;

namespace SGO.CADISA.Application.LogicaNegocio.UserModule;

public class ComprobarUsuario(
	IUsuarioAD usuarioAD,
	IPasswordHasher<Usuario> passwordHasher) : IUsuarioLN
{
	public async Task<bool> ComprobarContraseñaAsync(
		int usuarioId,
		string contraseñaIngresada,
		CancellationToken cancellationToken = default)
	{

		var passwordHash = await usuarioAD.ObtenerPasswordHashAsync(
			usuarioId,
			cancellationToken);

		if (passwordHash is null)
		{
			return false;
		}

		var usuario = new Usuario
		{
			UsuarioId = usuarioId,
			PasswordHash = passwordHash
		};

		var resultado = passwordHasher.VerifyHashedPassword(
			usuario,
			passwordHash,
			contraseñaIngresada);

        return resultado != PasswordVerificationResult.Failed;
	}
}
