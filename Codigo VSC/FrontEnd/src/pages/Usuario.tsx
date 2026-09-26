import { useState, type FormEvent } from "react";
import { Link } from "react-router-dom";
import { cambiarContraseña } from "../api/useraApi";


function BotonCambiarContrasena() {
	return (
		<section className="security-panel">
			<div className="security-panel-heading">
				<span className="eyebrow">SEGURIDAD DE LA CUENTA</span>
				<h2>Cambiar contraseña</h2>
				<p>
					Protege tu cuenta actualizando tu credencial de acceso.
				</p>
			</div>
			<Link className="primary-button" to="/usuarios/cambiar-contraseña">
				Cambiar contraseña
			</Link>
		</section>
	);
}

export function Usuario() {
	return (
		<div className="content">
			<section className="page-heading">
				<div>
					<p className="overline">MI CUENTA</p>
					<h1>Seguridad de la cuenta</h1>
					<p>
						Actualiza tu contraseña de acceso.
					</p>
				</div>
			</section>

			<BotonCambiarContrasena />
		</div>
	);
}

export function CambiarContrasenaPage() {
	const [contraseñaActual, setContraseñaActual] = useState("");
	const [contraseñaNueva, setContraseñaNueva] = useState("");
	const [confirmarContraseña, setConfirmarContraseña] = useState("");
	const [mensaje, setMensaje] = useState("");
	const [criterios, setCriterios] = useState<string[]>([]);
	const [guardando, setGuardando] = useState(false);

	async function enviarContraseña(evento: FormEvent<HTMLFormElement>) {
		evento.preventDefault();
		setMensaje("");
		setCriterios([]);

		if (contraseñaNueva !== confirmarContraseña) {
			setMensaje("Las nuevas contraseñas no coinciden.");
			return;
		}

		try {
			setGuardando(true);
			const respuesta = await cambiarContraseña({
				ContraseñaActual: contraseñaActual,
				ContraseñaNueva: contraseñaNueva,
			});

			setMensaje(respuesta.mensaje);
			setCriterios(respuesta.criteriosIncumplidos ?? []);
		} catch (error) {
			setMensaje(
				error instanceof Error
					? error.message
					: "No fue posible cambiar la contraseña."
			);
		} finally {
			setGuardando(false);
		}
	}

	return (
		<div className="content">
			<section className="page-heading">
				<div>
					<p className="overline">MI CUENTA</p>
					<h1>Cambiar contraseña</h1>
					<p>
						Actualiza tu credencial de acceso de forma segura.
					</p>
				</div>
			</section>

			<div className="password-layout">
			<form className="password-panel" onSubmit={enviarContraseña}>
				<div className="password-panel-heading">
					<span className="eyebrow">CAMBIO DE CREDENCIAL</span>
					<h2>Confirma y actualiza</h2>
					<p>
						Primero confirma tu contraseña actual y luego define la nueva.
					</p>
				</div>

				<div className="form-field">
					<label htmlFor="contraseñaActual">Contraseña actual</label>
					<input
						id="contraseñaActual"
						type="password"
						placeholder="Ingresa tu contraseña"
						value={contraseñaActual}
						onChange={(evento) =>
							setContraseñaActual(evento.target.value)
						}
					/>
				</div>

				<div className="form-field">
					<label htmlFor="contraseñaNueva">Nueva contraseña</label>
					<input
						id="contraseñaNueva"
						type="password"
						placeholder="Ingresa una nueva contraseña"
						value={contraseñaNueva}
						onChange={(evento) =>
							setContraseñaNueva(evento.target.value)
						}
					/>
				</div>

				<div className="form-field">
					<label htmlFor="confirmarContraseña">Confirmar nueva contraseña</label>
					<input
						id="confirmarContraseña"
						type="password"
						placeholder="Repite la nueva contraseña"
						value={confirmarContraseña}
						onChange={(evento) =>
							setConfirmarContraseña(evento.target.value)
						}
					/>
				</div>

				<div className="password-actions">
					<Link className="secondary-button" to="/mi-cuenta">
						Cancelar
					</Link>
					<button
						className="primary-button"
						type="submit"
						disabled={guardando}
					>
						{guardando ? "Guardando..." : "Guardar nueva contraseña"}
					</button>
				</div>

				{mensaje && (
					<div className="notice" role="status">
						<strong>{mensaje}</strong>
						{criterios.length > 0 && (
							<ul>
								{criterios.map((criterio) => (
									<li key={criterio}>{criterio}</li>
								))}
							</ul>
						)}
					</div>
				)}
			</form>

			<aside className="password-guide">
				<span className="eyebrow">POLÍTICA DE SEGURIDAD</span>
				<h2>Tu contraseña debe incluir</h2>
				<ul>
					<li>Al menos 12 caracteres</li>
					<li>Una letra mayúscula y una minúscula</li>
					<li>Un número y un carácter especial</li>
					<li>Una contraseña distinta a la actual</li>
				</ul>
			</aside>
			</div>
		</div>
	);
}
