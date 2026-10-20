import { useState, type FormEvent } from "react";
import { useLoaderData, useRevalidator } from "react-router-dom";
import {
  assignRole,
  createUser,
  renewActivation,
  type UserSummary,
} from "../api/authApi";

const roles = ["Administrador", "Operaciones", "Técnico", "Gerente", "Facturación"];

export function UsersPage() {
  const users = useLoaderData() as UserSummary[];
  const revalidator = useRevalidator();

  const [activationCode, setActivationCode] = useState<{ name: string; token: string } | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [erroresCampos, setErroresCampos] = useState<Record<string, string>>({});
  const [aviso, setAviso] = useState("");
  const [copiado, setCopiado] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const formElement = event.currentTarget;
    const form = new FormData(formElement);

    const nombre = String(form.get("name") ?? "").trim();
    const correo = String(form.get("email") ?? "").trim();
    const rol = String(form.get("role") ?? "");

    const errores: Record<string, string> = {};
    if (!nombre) errores.nombre = "El nombre es obligatorio.";
    else if (nombre.length > 150) errores.nombre = "Máximo 150 caracteres.";
    if (!correo) errores.correo = "El correo es obligatorio.";
    else if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(correo))
      errores.correo = "Ingrese un correo válido, por ejemplo nombre@dominio.com.";
    if (!roles.includes(rol)) errores.rol = "Seleccione un rol válido.";

    if (Object.keys(errores).length > 0) {
      setErroresCampos(errores);
      setError("Revise los datos indicados antes de guardar.");
      setActivationCode(null);
      return;
    }

    setBusy(true);
    setError("");
    setAviso("");
    setErroresCampos({});
    setActivationCode(null);
    setCopiado(false);

    try {
      const result = await createUser(nombre, correo, rol);
      setActivationCode({ name: result.name, token: result.activationToken });
      formElement.reset();
      revalidator.revalidate();
    } catch (cause) {
      if (cause instanceof Error && "errores" in cause) {
        const errObj = (cause as Error & { errores?: Record<string, string> }).errores;
        if (errObj) {
          const mapeados: Record<string, string> = {};
          for (const [k, v] of Object.entries(errObj)) {
            mapeados[k] = v;
          }
          setErroresCampos(mapeados);
        }
      }
      setError(cause instanceof Error ? cause.message : "No se pudo crear la cuenta.");
    } finally {
      setBusy(false);
    }
  }

  async function changeRole(id: number, name: string, role: string) {
    setError("");
    setAviso("");
    try {
      await assignRole(id, role);
      setAviso(`Rol actualizado: ${name} ahora tiene el rol ${role}.`);
      revalidator.revalidate();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo cambiar el rol.");
      revalidator.revalidate();
    }
  }

  async function newActivationCode(id: number, name: string) {
    setError("");
    setAviso("");
    setActivationCode(null);
    setCopiado(false);
    try {
      const result = await renewActivation(id);
      setActivationCode({ name, token: result.activationToken });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo generar un código nuevo.");
    }
  }

  async function copiarCodigo(token: string) {
    try {
      await navigator.clipboard.writeText(token);
      setCopiado(true);
    } catch {
      setError("No se pudo copiar el código. Selecciónelo y cópielo manualmente.");
    }
  }

  function ErrorCampo({ campo }: { campo: string }) {
    return erroresCampos[campo] ? (
      <small className="field-error">{erroresCampos[campo]}</small>
    ) : null;
  }

  return (
    <div className="page">
      <div className="page-heading">
        <p className="overline">ADMINISTRACIÓN</p>
        <h1>Usuarios</h1>
        <p>Gestione las cuentas y el acceso del personal autorizado.</p>
      </div>

      <section className="section-block" aria-labelledby="new-user-title">
        <div className="section-title">
          <h2 id="new-user-title">Nueva cuenta</h2>
          <p>La cuenta quedará pendiente hasta que su propietario la active.</p>
        </div>

        {error && (
          <div className="inline-error" role="alert">
            {error}
          </div>
        )}

        <form className="form-grid" onSubmit={submit} noValidate>
          <div className="form-field">
            <label htmlFor="name">Nombre completo</label>
            <input
              id="name"
              name="name"
              maxLength={150}
              aria-invalid={!!erroresCampos.nombre}
            />
            <ErrorCampo campo="nombre" />
          </div>

          <div className="form-field">
            <label htmlFor="email">Correo electrónico</label>
            <input
              id="email"
              name="email"
              type="email"
              maxLength={254}
              aria-invalid={!!erroresCampos.correo}
            />
            <ErrorCampo campo="correo" />
          </div>

          <div className="form-field">
            <label htmlFor="role">Rol</label>
            <select
              id="role"
              name="role"
              defaultValue="Operaciones"
              aria-invalid={!!erroresCampos.rol}
            >
              {roles.map((role) => (
                <option key={role} value={role}>
                  {role}
                </option>
              ))}
            </select>
            <ErrorCampo campo="rol" />
          </div>

          <button className="primary-button" disabled={busy}>
            {busy ? "Creando…" : "Crear cuenta"}
          </button>
        </form>

        {activationCode && (
          <div className="notice success" role="status">
            <strong>Código de activación para {activationCode.name}.</strong>
            <p>
              Entregue este código de activación por un canal privado. Se muestra una sola vez y vence en 24 horas.
            </p>
            <code className="activation-code">{activationCode.token}</code>
            <button
              className="secondary-button"
              type="button"
              onClick={() => copiarCodigo(activationCode.token)}
            >
              {copiado ? "Código copiado" : "Copiar código"}
            </button>
          </div>
        )}
      </section>

      <section className="section-block" aria-labelledby="user-list-title">
        <div className="section-title">
          <h2 id="user-list-title">Cuentas registradas</h2>
          <p>{users.length} en total</p>
        </div>
        {aviso && (
          <div className="inline-success" role="status">
            {aviso}
          </div>
        )}
        {users.length === 0 ? (
          <p className="empty-state">No hay cuentas registradas.</p>
        ) : (
          <div className="table-scroll">
            <table>
              <thead>
                <tr>
                  <th scope="col">Nombre</th>
                  <th scope="col">Correo</th>
                  <th scope="col">Estado</th>
                  <th scope="col">Rol</th>
                  <th scope="col">Acción</th>
                </tr>
              </thead>
              <tbody>
                {users.map((user) => (
                  <tr key={user.id}>
                    <td>{user.name}</td>
                    <td>{user.email}</td>
                    <td>{user.status}</td>
                    <td>
                      <select
                        key={`${user.id}-${user.role}`}
                        aria-label={`Rol de ${user.name}`}
                        defaultValue={user.role}
                        disabled={user.status !== "Activo"}
                        onChange={(event) => changeRole(user.id, user.name, event.target.value)}
                      >
                        {roles.map((role) => (
                          <option key={role} value={role}>
                            {role}
                          </option>
                        ))}
                      </select>
                    </td>
                    <td>
                      {user.status === "Pendiente" && (
                        <button
                          className="text-button"
                          type="button"
                          onClick={() => newActivationCode(user.id, user.name)}
                        >
                          Nuevo código
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </div>
  );
}
