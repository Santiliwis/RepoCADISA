import { useState, type FormEvent } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { activate } from "../api/authApi";

export function ActivatePage() {
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setBusy(true);
    const form = new FormData(event.currentTarget);
    const password = String(form.get("password"));
    if (password !== String(form.get("confirmation"))) {
      setError("Las contraseñas no coinciden.");
      setBusy(false);
      return;
    }
    try {
      await activate(String(form.get("token")), password);
      navigate("/iniciar-sesion", { replace: true });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo activar la cuenta.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="auth-page">
      <div className="auth-brand"><img src="/cadisa-logo.png" alt="CADISA, Calidad y Distinción" /></div>
      <div className="auth-content">
        <p className="overline">ACCESO A CADISA</p>
        <h1>Activar cuenta</h1>
        <p>Use el código entregado por el administrador y elija una contraseña.</p>
        <form onSubmit={submit} className="form-stack">
          <label>Código de activación<input name="token" defaultValue={params.get("token") ?? ""} required /></label>
          <label>Contraseña nueva<input name="password" type="password" autoComplete="new-password" minLength={12} required /></label>
          <label>Confirmar contraseña<input name="confirmation" type="password" autoComplete="new-password" minLength={12} required /></label>
          <p className="helper-text">Mínimo 12 caracteres, con mayúscula, minúscula y número.</p>
          {error && <p className="inline-error" role="alert">{error}</p>}
          <button className="primary-button" disabled={busy}>{busy ? "Activando…" : "Activar cuenta"}</button>
        </form>
        <p className="helper-text"><Link to="/iniciar-sesion">Volver a iniciar sesión</Link></p>
      </div>
    </main>
  );
}
