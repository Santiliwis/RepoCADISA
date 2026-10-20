import { useState, type FormEvent } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { resetPassword, ValidationError } from "../api/authApi";
import { PasswordInput } from "../components/PasswordInput";

export function ResetPasswordPage() {
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const [error, setError] = useState("");
  const [tokenVencido, setTokenVencido] = useState(false);
  const [busy, setBusy] = useState(false);
  const [erroresCampos, setErroresCampos] = useState<Record<string, string>>({});

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setTokenVencido(false);
    setErroresCampos({});

    const form = new FormData(event.currentTarget);
    const token = String(form.get("token") ?? "").trim();
    const password = String(form.get("password") ?? "");
    const confirmation = String(form.get("confirmation") ?? "");

    const errores: Record<string, string> = {};
    if (!token) errores.token = "El código de recuperación es obligatorio.";
    else if (token.length !== 64 || !/^[0-9a-fA-F]{64}$/.test(token))
      errores.token = "El código de recuperación no es válido.";
    if (!password) errores.password = "La contraseña es obligatoria.";
    else if (
      password.length < 12 ||
      !/[A-Z]/.test(password) ||
      !/[a-z]/.test(password) ||
      !/[0-9]/.test(password)
    )
      errores.password =
        "Debe tener al menos 12 caracteres, con mayúscula, minúscula y número.";
    if (password !== confirmation)
      errores.confirmation = "Las contraseñas no coinciden.";

    if (Object.keys(errores).length > 0) {
      setErroresCampos(errores);
      setError("Revise los datos indicados antes de continuar.");
      return;
    }

    setBusy(true);
    try {
      await resetPassword(token, password);
      navigate("/iniciar-sesion", { replace: true });
    } catch (cause) {
      if (cause instanceof ValidationError) {
        setErroresCampos(cause.errores);
        setError(cause.message);
      } else {
        setError(
          cause instanceof Error
            ? cause.message
            : "No se pudo restablecer la contraseña."
        );
        setTokenVencido(true);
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
        <h1>Restablecer contraseña</h1>
        <p>Use el enlace recibido por correo y elija una nueva contraseña.</p>

        {error && (
          <div className="inline-error" role="alert">
            {error}
            {tokenVencido && (
              <p>
                <Link to="/olvide-contrasena">Solicitar un nuevo enlace</Link>
              </p>
            )}
          </div>
        )}

        <form onSubmit={submit} className="form-stack" noValidate>
          <div className="form-field">
            <label htmlFor="token">Código de recuperación</label>
            <input
              id="token"
              name="token"
              defaultValue={params.get("token") ?? ""}
              aria-invalid={!!erroresCampos.token}
            />
            <ErrorCampo campo="token" />
          </div>

          <div className="form-field">
            <label htmlFor="password">Contraseña nueva</label>
            <PasswordInput
              id="password"
              name="password"
              autoComplete="new-password"
              aria-invalid={!!erroresCampos.password}
            />
            <ErrorCampo campo="password" />
          </div>

          <div className="form-field">
            <label htmlFor="confirmation">Confirmar contraseña</label>
            <PasswordInput
              id="confirmation"
              name="confirmation"
              autoComplete="new-password"
              aria-invalid={!!erroresCampos.confirmation}
            />
            <ErrorCampo campo="confirmation" />
          </div>

          <p className="helper-text">
            Mínimo 12 caracteres, con mayúscula, minúscula y número.
          </p>

          <button className="primary-button" disabled={busy}>
            {busy ? "Restableciendo…" : "Restablecer contraseña"}
          </button>
        </form>

        <p className="helper-text">
          <Link to="/iniciar-sesion">Volver a iniciar sesión</Link>
        </p>
      </div>
    </main>
  );
}
