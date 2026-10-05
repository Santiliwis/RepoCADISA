import { useState, type FormEvent } from "react";
import { Link, useNavigate } from "react-router-dom";
import { login } from "../api/authApi";
import { PasswordInput } from "../components/PasswordInput";

export function LoginPage() {
  const navigate = useNavigate();
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [erroresCampos, setErroresCampos] = useState<Record<string, string>>({});

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setErroresCampos({});

    const form = new FormData(event.currentTarget);
    const email = String(form.get("email") ?? "").trim();
    const password = String(form.get("password") ?? "");

    const errores: Record<string, string> = {};
    if (!email) {
      errores.correo = "El correo es obligatorio.";
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email)) {
      errores.correo = "Ingrese un correo válido, por ejemplo nombre@dominio.com.";
    }
    if (!password) {
      errores.password = "La contraseña es obligatoria.";
    }

    if (Object.keys(errores).length > 0) {
      setErroresCampos(errores);
      setError("Revise los datos indicados antes de continuar.");
      return;
    }

    setBusy(true);
    try {
      await login(email, password);
      navigate("/", { replace: true });
    } catch {
      setError("No se pudo iniciar sesión. Revise sus datos o contacte al administrador.");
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
        <p className="overline">SISTEMA DE GESTIÓN OPERATIVA</p>
        <h1>Iniciar sesión</h1>
        <p>Ingrese con la cuenta asignada por CADISA.</p>

        {error && (
          <div className="inline-error" role="alert">
            {error}
          </div>
        )}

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

          <div className="form-field">
            <label htmlFor="password">Contraseña</label>
            <PasswordInput
              id="password"
              name="password"
              autoComplete="current-password"
              aria-invalid={!!erroresCampos.password}
            />
            <ErrorCampo campo="password" />
          </div>

          <p className="helper-text">
            <Link to="/olvide-contrasena">¿Olvidó su contraseña?</Link>
          </p>

          <button className="primary-button" disabled={busy}>
            {busy ? "Ingresando…" : "Ingresar"}
          </button>
        </form>

        <p className="helper-text">
          ¿Recibió una invitación? <Link to="/activar-cuenta">Active su cuenta</Link>.
        </p>
      </div>
    </main>
  );
}
