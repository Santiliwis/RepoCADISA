import { useState, type FormEvent } from "react";
import { Link } from "react-router-dom";
import { forgotPassword, ValidationError } from "../api/authApi";

export function ForgotPasswordPage() {
  const [error, setError] = useState("");
  const [mensaje, setMensaje] = useState("");
  const [busy, setBusy] = useState(false);
  const [erroresCampos, setErroresCampos] = useState<Record<string, string>>({});

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setMensaje("");
    setErroresCampos({});

    const form = new FormData(event.currentTarget);
    const email = String(form.get("email") ?? "").trim();

    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email)) {
      setErroresCampos({ correo: "Ingrese un correo válido, por ejemplo nombre@dominio.com." });
      setError("Revise los datos indicados antes de continuar.");
      return;
    }

    setBusy(true);
    try {
      const respuesta = await forgotPassword(email);
      setMensaje(respuesta.mensaje);
    } catch (cause) {
      if (cause instanceof ValidationError) {
        setErroresCampos(cause.errores);
        setError(cause.message);
      } else {
        setError(
          cause instanceof Error
            ? cause.message
            : "No se pudo procesar la solicitud."
        );
      }
    } finally {
      setBusy(false);
    }
  }

  function ErrorCampo({ campo }: { campo: string }) {
    return erroresCampos[campo] ? (
      <small className="field-error">{erroresCampos[campo]}</small>
    ) : null;
  }

  return (
    <main className="auth-page">
      <div className="auth-brand">
        <img src="/cadisa-logo.png" alt="CADISA, Calidad y Distinción" />
      </div>
      <div className="auth-content">
        <p className="overline">ACCESO A CADISA</p>
        <h1>¿Olvidó su contraseña?</h1>
        <p>Ingrese su correo y le enviaremos un enlace para restablecerla.</p>

        {error && (
          <div className="inline-error" role="alert">
            {error}
          </div>
        )}

        {mensaje && (
          <div className="inline-success" role="status">
            {mensaje}
          </div>
        )}

        {!mensaje && (
          <form onSubmit={submit} className="form-stack" noValidate>
            <div className="form-field">
              <label htmlFor="email">Correo electrónico</label>
              <input
                id="email"
                name="email"
                type="email"
                autoComplete="username"
                aria-invalid={!!erroresCampos.correo}
              />
              <ErrorCampo campo="correo" />
            </div>

            <button className="primary-button" disabled={busy}>
              {busy ? "Enviando…" : "Enviar enlace de recuperación"}
            </button>
          </form>
        )}

        <p className="helper-text">
          <Link to="/iniciar-sesion">Volver a iniciar sesión</Link>
        </p>
      </div>
    </main>
  );
}
