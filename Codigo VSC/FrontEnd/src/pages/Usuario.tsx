import { useState } from "react";
import { Link } from "react-router-dom";
import { verificarContraseña } from "../api/useraApi";


type UsuarioProps = {
	usuarioId: number;
};

export function BotonCambiarContraseña() {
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
			<section className="module-intro">
				<div className="module-number">US</div>
				<div>
					<span className="eyebrow">USUARIOS Y SEGURIDAD</span>
					<h1>Control de acceso</h1>
					<p>
						Administra las credenciales y protege el acceso a la operación.
					</p>
				</div>
			</section>

			<BotonCambiarContraseña />
		</div>
	);
}

export function CambiarContraseña({ usuarioId }: UsuarioProps) {
	const [contraseñaActual, setContraseñaActual] = useState("");
	const [contraseñaNueva, setContraseñaNueva] = useState("");
	const [confirmarContraseña, setConfirmarContraseña] = useState("");

	async function enviarContraseña() {
		void usuarioId;
		void contraseñaNueva;
		void confirmarContraseña;
		await verificarContraseña({ usuarioId, contraseñaActual });
	}

	return (
		<div className="content">
			<section className="module-intro password-hero">
				<div className="module-number">01</div>
				<div>
					<span className="eyebrow">SEGURIDAD DE LA CUENTA</span>
					<h1>Cambiar contraseña</h1>
					<p>
						Actualiza tu credencial de acceso de forma segura.
					</p>
				</div>
			</section>

			<div className="password-layout">
			<form className="password-panel">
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
					<Link className="secondary-button" to="/usuarios">
						Cancelar
					</Link>
					<button
						className="primary-button"
						type="button"
						onClick={enviarContraseña}
					>
						Guardar nueva contraseña
					</button>
				</div>
			</form>

			<aside className="password-guide">
				<span className="eyebrow">POLÍTICA DE SEGURIDAD</span>
				<h2>Tu contraseña debe incluir</h2>
				<ul>
					<li>Al menos 8 caracteres</li>
					<li>Una letra mayúscula y una minúscula</li>
					<li>Un número o carácter especial</li>
					<li>No reutilizar credenciales anteriores</li>
				</ul>
			</aside>
			</div>
		</div>
	);
}