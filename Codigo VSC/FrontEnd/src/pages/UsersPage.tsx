
import { useState, type FormEvent } from "react";
import {
  useLoaderData,
  useRevalidator,
} from "react-router-dom";

import {
  assignRole,
  createUser,
  renewActivation,
  type UserSummary,
  type RegistrarUsuario,
} from "../api/authApi";

const roles = [
  "Administrador",
  "Operaciones",
  "Técnico",
  "Gerente",
  "Facturación",
];

export function UsersPage() {
  const users = useLoaderData() as UserSummary[];
  const revalidator = useRevalidator();

  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [aviso, setAviso] = useState("");
  const [copiado, setCopiado] = useState(false);

  const [activationCode, setActivationCode] =
    useState<{
      name: string;
      token: string;
    } | null>(null);

  const [erroresCampos, setErroresCampos] =
    useState<Record<string, string>>({});

  async function registrarUsuario(
    event: FormEvent<HTMLFormElement>
  ) {
    event.preventDefault();

    const formulario = event.currentTarget;
    const form = new FormData(formulario);

    const datos: RegistrarUsuario = {
      cedula: String(form.get("cedula") ?? "").trim(),
      nombre: String(form.get("nombre") ?? "").trim(),
      apellido1: String(form.get("apellido1") ?? "").trim(),
      apellido2: String(form.get("apellido2") ?? "").trim(),
      email: String(form.get("email") ?? "").trim(),
      role: String(form.get("role") ?? "").trim(),
    };

    const errores: Record<string, string> = {};

    if (!datos.cedula) {
      errores.cedula = "Ingrese la cédula.";
    }

    if (!datos.nombre) {
      errores.nombre = "Ingrese el nombre.";
    }

    if (!datos.apellido1) {
      errores.apellido1 = "Ingrese el primer apellido.";
    }

    if (!datos.apellido2) {
      errores.apellido2 = "Ingrese el segundo apellido.";
    }

    if (
      !/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(
        datos.email
      )
    ) {
      errores.email = "Ingrese un correo válido.";
    }

    if (!roles.includes(datos.role)) {
      errores.role = "Seleccione un rol válido.";
    }

    if (Object.keys(errores).length > 0) {
      setErroresCampos(errores);
      setError("Revise los datos ingresados.");
      return;
    }

    setBusy(true);
    setError("");
    setAviso("");
    setErroresCampos({});
    setActivationCode(null);
    setCopiado(false);

    try {
      const resultado = await createUser(datos);

      setActivationCode({
        name: resultado.name,
        token: resultado.activationToken,
      });

      setAviso("Usuario registrado correctamente.");
      formulario.reset();
      revalidator.revalidate();
    } catch (cause) {
      setError(
        cause instanceof Error
          ? cause.message
          : "No se pudo registrar el usuario."
      );

      if (
        cause instanceof Error &&
        "errores" in cause
      ) {
        const validacion = cause as Error & {
          errores?: Record<string, string>;
        };

        setErroresCampos(validacion.errores ?? {});
      }
    } finally {
      setBusy(false);
    }
  }

  async function cambiarRol(
    id: number,
    nombre: string,
    role: string
  ) {
    setError("");
    setAviso("");

    try {
      await assignRole(id, role);
      setAviso(
        `El rol de ${nombre} cambió a ${role}.`
      );
      revalidator.revalidate();
    } catch (cause) {
      setError(
        cause instanceof Error
          ? cause.message
          : "No se pudo actualizar el rol."
      );
      revalidator.revalidate();
    }
  }

  async function renovarActivacion(
    id: number,
    nombre: string
  ) {
    setError("");
    setCopiado(false);

    try {
      const resultado = await renewActivation(id);

      setActivationCode({
        name: nombre,
        token: resultado.activationToken,
      });
    } catch (cause) {
      setError(
        cause instanceof Error
          ? cause.message
          : "No se pudo renovar la activación."
      );
    }
  }

  async function copiarCodigo(token: string) {
    try {
      await navigator.clipboard.writeText(token);
      setCopiado(true);
    } catch {
      setError("No se pudo copiar el código.");
    }
  }

  function Campo({
    nombre,
    etiqueta,
    tipo = "text",
    maxLength = 100,
  }: {
    nombre: string;
    etiqueta: string;
    tipo?: string;
    maxLength?: number;
  }) {
    return (
      <div className="form-field">
        <label htmlFor={nombre}>{etiqueta}</label>

        <input
          id={nombre}
          name={nombre}
          type={tipo}
          maxLength={maxLength}
          required
        />

        {erroresCampos[nombre] && (
          <small className="field-error">
            {erroresCampos[nombre]}
          </small>
        )}
      </div>
    );
  }

  return (
    <div className="page">
      <div className="page-heading">
        <p className="overline">ADMINISTRACIÓN</p>
        <h1>Usuarios</h1>
        <p>Registro y administración de usuarios.</p>
      </div>

      {error && (
        <div className="inline-error" role="alert">
          {error}
        </div>
      )}

      {aviso && (
        <div className="inline-success" role="status">
          {aviso}
        </div>
      )}

      <section className="section-block">
        <div className="section-title">
          <h2>Registrar usuario</h2>
          <p>
            Ingrese los datos personales y asigne el rol.
          </p>
        </div>

        <form
          className="form-grid"
          onSubmit={registrarUsuario}
        >
          <Campo
            nombre="cedula"
            etiqueta="Cédula"
            maxLength={30}
          />

          <Campo
            nombre="nombre"
            etiqueta="Nombre"
          />

          <Campo
            nombre="apellido1"
            etiqueta="Primer apellido"
          />

          <Campo
            nombre="apellido2"
            etiqueta="Segundo apellido"
          />

          <Campo
            nombre="email"
            etiqueta="Correo electrónico"
            tipo="email"
            maxLength={254}
          />

          <div className="form-field">
            <label htmlFor="role">Rol</label>

            <select
              id="role"
              name="role"
              defaultValue="Operaciones"
              required
            >
              {roles.map((role) => (
                <option key={role} value={role}>
                  {role}
                </option>
              ))}
            </select>
          </div>

          <button
            className="primary-button"
            type="submit"
            disabled={busy}
          >
            {busy
              ? "Registrando..."
              : "Registrar usuario"}
          </button>
        </form>

        {activationCode && (
          <div className="notice success" role="status">
            <strong>
              Código de activación para{" "}
              {activationCode.name}
            </strong>

            <p>
              Entregue el código por un canal privado.
              Vence en 24 horas.
            </p>

            <code className="activation-code">
              {activationCode.token}
            </code>

            <button
              type="button"
              className="secondary-button"
              onClick={() =>
                copiarCodigo(activationCode.token)
              }
            >
              {copiado
                ? "Código copiado"
                : "Copiar código"}
            </button>
          </div>
        )}
      </section>

      <section className="section-block">
        <div className="section-title">
          <h2>Cuentas registradas</h2>
          <p>{users.length} usuarios registrados</p>
        </div>

        {users.length === 0 ? (
          <p className="empty-state">
            No existen usuarios registrados.
          </p>
        ) : (
          <div className="table-scroll">
            <table>
              <thead>
                <tr>
                  <th>Nombre</th>
                  <th>Correo</th>
                  <th>Estado</th>
                  <th>Rol</th>
                  <th>Acción</th>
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
                        value={user.role}
                        disabled={
                          user.status !== "Activo" ||
                          busy
                        }
                        onChange={(event) =>
                          cambiarRol(
                            user.id,
                            user.name,
                            event.target.value
                          )
                        }
                      >
                        {roles.map((role) => (
                          <option
                            key={role}
                            value={role}
                          >
                            {role}
                          </option>
                        ))}
                      </select>
                    </td>

                    <td>
                      {user.status === "Pendiente" && (
                        <button
                          type="button"
                          className="text-button"
                          onClick={() =>
                            renovarActivacion(
                              user.id,
                              user.name
                            )
                          }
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
