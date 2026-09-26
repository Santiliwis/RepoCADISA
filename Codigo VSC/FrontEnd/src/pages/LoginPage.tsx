import { useState, type FormEvent } from "react";
import { Link, useNavigate } from "react-router-dom";
import { login } from "../api/authApi";

export function LoginPage() {
  const navigate = useNavigate();
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setBusy(true);
    const form = new FormData(event.currentTarget);
    try {
      await login(String(form.get("email")), String(form.get("password")));
      navigate("/", { replace: true });
    } catch {
      setError("No se pudo iniciar sesión. Revise sus datos o contacte al administrador.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="auth-page">
      <div className="auth-brand"><img src="/cadisa-logo.png" alt="CADISA, Calidad y Distinción" /></div>
      <div className="auth-content">
        <p className="overline">SISTEMA DE GESTIÓN OPERATIVA</p>
        <h1>Iniciar sesión</h1>
        <p>Ingrese con la cuenta asignada por CADISA.</p>
        <form onSubmit={submit} className="form-stack">
          <label>Correo electrónico<input name="email" type="email" autoComplete="username" required /></label>
          <label>Contraseña<input name="password" type="password" autoComplete="current-password" required /></label>
          {error && <p className="inline-error" role="alert">{error}</p>}
          <button className="primary-button" disabled={busy}>{busy ? "Ingresando…" : "Ingresar"}</button>
        </form>
        <p className="helper-text">¿Recibió una invitación? <Link to="/activar-cuenta">Active su cuenta</Link>.</p>
      </div>
    </main>
  );
}
