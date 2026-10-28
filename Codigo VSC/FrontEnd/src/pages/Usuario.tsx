import { useState, type FormEvent } from "react";
import { Link, useNavigate, useRouteLoaderData } from "react-router-dom";
import { CambioContraseñaError, cambiarContraseña } from "../api/usuarioApi";
import { PasswordInput } from "../components/PasswordInput";
import { PageHeading } from "../components/PageHeading";
import type { Session } from "../api/authApi";

function BotonCambiarContrasena() {
  return (
    <section className="security-panel">
      <div className="security-panel-heading">
        <span className="eyebrow">SEGURIDAD</span>
        <h2>Contraseña</h2>
        <p>Proteja su cuenta actualizando su contraseña.</p>
      </div>
      <Link className="primary-button" to="/usuarios/cambiar-contraseña">
        Cambiar contraseña
      </Link>
    </section>
  );
}

export function Usuario() {
  const session = useRouteLoaderData("app") as Session;

  return (
    <div className="content">
      <PageHeading
        etiqueta="MI CUENTA"
        titulo="Mi cuenta"
        descripcion="Revise los datos de su cuenta y mantenga segura su contraseña."
      />

      <section className="account-details" aria-labelledby="datos-cuenta">
        <h2 id="datos-cuenta">Datos de la cuenta</h2>
        <dl>
          <div>
            <dt>Nombre</dt>
            <dd>{session.name}</dd>
          </div>
          <div>
            <dt>Correo</dt>
            <dd>{session.email}</dd>
          </div>
          <div>
            <dt>Rol</dt>
            <dd>{session.role}</dd>
          </div>
        </dl>
      </section>

      <BotonCambiarContrasena />
    </div>
  );
}

export function CambiarContrasenaPage() {
  const navigate = useNavigate();
  const [contraseñaActual, setContraseñaActual] = useState("");
  const [contraseñaNueva, setContraseñaNueva] = useState("");
  const [confirmarContraseña, setConfirmarContraseña] = useState("");
  const [mensaje, setMensaje] = useState("");
  const [mensajeExitoso, setMensajeExitoso] = useState(false);
  const [criterios, setCriterios] = useState<string[]>([]);
  const [contraseñaActualIncorrecta, setContraseñaActualIncorrecta] = useState(false);
  const [guardando, setGuardando] = useState(false);
  const [erroresCampos, setErroresCampos] = useState<Record<string, string>>({});

  async function enviarContraseña(evento: FormEvent<HTMLFormElement>) {
    evento.preventDefault();
    setMensaje("");
    setMensajeExitoso(false);
    setCriterios([]);
    setContraseñaActualIncorrecta(false);
    setErroresCampos({});

    const errores: Record<string, string> = {};
    if (!contraseñaActual)
      errores.actual = "La contraseña actual es obligatoria.";
    if (!contraseñaNueva)
      errores.nueva = "La nueva contraseña es obligatoria.";
    else if (
      contraseñaNueva.length < 12 ||
      !/[A-Z]/.test(contraseñaNueva) ||
      !/[a-z]/.test(contraseñaNueva) ||
      !/[0-9]/.test(contraseñaNueva)
    )
      errores.nueva =
        "Debe tener al menos 12 caracteres, con mayúscula, minúscula y número.";
    if (contraseñaNueva && contraseñaNueva !== confirmarContraseña)
      errores.confirmar = "Las nuevas contraseñas no coinciden.";

    if (Object.keys(errores).length > 0) {
      setErroresCampos(errores);
      setMensaje("Revise los datos indicados antes de continuar.");
      return;
    }

    try {
      setGuardando(true);
      const respuesta = await cambiarContraseña({
        ContraseñaActual: contraseñaActual,
        ContraseñaNueva: contraseñaNueva,
      });

      setMensaje(respuesta.mensaje);
      setMensajeExitoso(true);
      setCriterios(respuesta.criteriosIncumplidos ?? []);
      window.setTimeout(() => navigate("/mi-cuenta"), 1200);
    } catch (error) {
      if (error instanceof CambioContraseñaError) {
        setMensaje(error.message);
        setCriterios(error.criteriosIncumplidos);
        setContraseñaActualIncorrecta(
          error.criteriosIncumplidos.includes("La contraseña actual no es correcta.")
        );
      } else {
        setMensaje(
          error instanceof Error
            ? error.message
            : "No fue posible cambiar la contraseña."
        );
      }
    } finally {
      setGuardando(false);
    }
  }

  function ErrorCampo({ campo }: { campo: string }) {
    return erroresCampos[campo] ? (
      <small className="field-error">{erroresCampos[campo]}</small>
    ) : null;
  }

  return (
    <div className="content">
      <section className="page-heading">
        <div>
          <p className="overline">MI CUENTA</p>
          <h1>Cambiar contraseña</h1>
          <p>Actualice su contraseña de forma segura.</p>
        </div>
      </section>

      <div className="password-layout">
        <form className="password-panel" onSubmit={enviarContraseña} noValidate>
          <div className="password-panel-heading">
            <span className="eyebrow">CAMBIO DE CREDENCIAL</span>
            <h2>Confirme y actualice</h2>
            <p>Primero confirme su contraseña actual y luego defina la nueva.</p>
          </div>

          {mensaje && (
            <div
              className={mensajeExitoso ? "inline-success" : "inline-error"}
              role={mensajeExitoso ? "status" : "alert"}
            >
              {mensaje}
              {criterios.length > 0 && (
                <ul>
                  {criterios.map((criterio) => (
                    <li key={criterio}>{criterio}</li>
                  ))}
                </ul>
              )}
              {contraseñaActualIncorrecta && (
                <p>
                  ¿Olvidó su contraseña? <Link to="/olvide-contrasena">Recupérela aquí</Link>.
                </p>
              )}
            </div>
          )}

          <div className="form-field">
            <label htmlFor="contraseñaActual">Contraseña actual</label>
            <PasswordInput
              id="contraseñaActual"
              placeholder="Ingrese su contraseña actual"
              value={contraseñaActual}
              onChange={(evento) => {
                setContraseñaActual(evento.target.value);
                setErroresCampos((actuales) => {
                  const copia = { ...actuales };
                  delete copia.actual;
                  return copia;
                });
              }}
              aria-invalid={!!erroresCampos.actual}
            />
            <ErrorCampo campo="actual" />
          </div>

          <div className="form-field">
            <label htmlFor="contraseñaNueva">Nueva contraseña</label>
            <PasswordInput
              id="contraseñaNueva"
              placeholder="Ingrese la nueva contraseña"
              value={contraseñaNueva}
              onChange={(evento) => {
                setContraseñaNueva(evento.target.value);
                setErroresCampos((actuales) => {
                  const copia = { ...actuales };
                  delete copia.nueva;
                  return copia;
                });
              }}
              aria-invalid={!!erroresCampos.nueva}
            />
            <ErrorCampo campo="nueva" />
          </div>

          <div className="form-field">
            <label htmlFor="confirmarContraseña">
              Confirmar nueva contraseña
            </label>
            <PasswordInput
              id="confirmarContraseña"
              placeholder="Repita la nueva contraseña"
              value={confirmarContraseña}
              onChange={(evento) => {
                setConfirmarContraseña(evento.target.value);
                setErroresCampos((actuales) => {
                  const copia = { ...actuales };
                  delete copia.confirmar;
                  return copia;
                });
              }}
              aria-invalid={!!erroresCampos.confirmar}
            />
            <ErrorCampo campo="confirmar" />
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
        </form>

        <aside className="password-guide">
          <span className="eyebrow">POLÍTICA DE SEGURIDAD</span>
          <h2>Su contraseña debe incluir</h2>
          <ul>
            <li>Al menos 12 caracteres</li>
            <li>Una letra mayúscula y una minúscula</li>
            <li>Un número</li>
            <li>Una contraseña distinta a la actual</li>
          </ul>
        </aside>
      </div>
    </div>
  );
}
