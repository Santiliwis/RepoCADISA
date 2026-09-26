import { useState, type FormEvent } from "react";
import { useLoaderData, useRevalidator } from "react-router-dom";
import { assignRole, createUser, renewActivation, type UserSummary } from "../api/authApi";

const roles = ["Administrador", "Operaciones", "Técnico", "Gerente", "Facturación"];

export function UsersPage() {
  const users = useLoaderData() as UserSummary[];
  const revalidator = useRevalidator();
  const [activationCode, setActivationCode] = useState<{ name: string; token: string } | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const formElement = event.currentTarget;
    const form = new FormData(formElement);
    setBusy(true);
    setError("");
    setActivationCode(null);
    try {
      const result = await createUser(String(form.get("name")), String(form.get("email")), String(form.get("role")));
      setActivationCode({ name: result.name, token: result.activationToken });
      formElement.reset();
      revalidator.revalidate();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo crear la cuenta.");
    } finally {
      setBusy(false);
    }
  }

  async function changeRole(id: number, role: string) {
    setError("");
    try {
      await assignRole(id, role);
      revalidator.revalidate();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo cambiar el rol.");
      revalidator.revalidate();
    }
  }

  async function newActivationCode(id: number, name: string) {
    setError("");
    setActivationCode(null);
    try {
      const result = await renewActivation(id);
      setActivationCode({ name, token: result.activationToken });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo generar un código nuevo.");
    }
  }

  return (
    <div className="page">
      <div className="page-heading">
        <p className="overline">ADMINISTRACIÓN</p>
        <h1>Usuarios</h1>
        <p>Gestione las cuentas y el acceso del personal autorizado.</p>
      </div>
      <section className="section-block" aria-labelledby="new-user-title">
        <div className="section-title"><h2 id="new-user-title">Nueva cuenta</h2><p>La cuenta quedará pendiente hasta que su propietario la active.</p></div>
        <form className="form-grid" onSubmit={submit}>
          <label>Nombre completo<input name="name" maxLength={150} required /></label>
          <label>Correo electrónico<input name="email" type="email" maxLength={254} required /></label>
          <label>Rol
            <select name="role" defaultValue="Operaciones">
              {roles.map((role) => <option key={role} value={role}>{role}</option>)}
            </select>
          </label>
          <button className="primary-button" disabled={busy}>{busy ? "Creando…" : "Crear cuenta"}</button>
        </form>
        {activationCode && (
          <div className="notice success" role="status">
            <strong>Código de activación para {activationCode.name}.</strong>
            <p>Entregue este código de activación por un canal privado. Se muestra una sola vez y vence en 24 horas.</p>
            <code className="activation-code">{activationCode.token}</code>
          </div>
        )}
        {error && <p className="inline-error" role="alert">{error}</p>}
      </section>
      <section className="section-block" aria-labelledby="user-list-title">
        <div className="section-title"><h2 id="user-list-title">Cuentas registradas</h2><p>{users.length} en total</p></div>
        {users.length === 0 ? <p className="empty-state">No hay cuentas registradas.</p> : (
          <div className="table-scroll">
            <table>
              <thead><tr><th scope="col">Nombre</th><th scope="col">Correo</th><th scope="col">Estado</th><th scope="col">Rol</th><th scope="col">Acción</th></tr></thead>
              <tbody>{users.map((user) => (
                <tr key={user.id}>
                  <td>{user.name}</td><td>{user.email}</td><td>{user.status}</td>
                  <td><select key={`${user.id}-${user.role}`} aria-label={`Rol de ${user.name}`} defaultValue={user.role} disabled={user.status !== "Activo"} onChange={(event) => changeRole(user.id, event.target.value)}>
                    {roles.map((role) => <option key={role} value={role}>{role}</option>)}
                  </select></td>
                  <td>{user.status === "Pendiente" && <button className="text-button" type="button" onClick={() => newActivationCode(user.id, user.name)}>Nuevo código</button>}</td>
                </tr>
              ))}</tbody>
            </table>
          </div>
        )}
      </section>
    </div>
  );
}
