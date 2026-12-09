
import { useState, type FormEvent } from "react";
import {
  useLoaderData,
  useRevalidator,
  useRouteLoaderData,
} from "react-router-dom";

import {
  assignRole,
  createUser,
  getUserDetail,
  renewActivation,
  updateUser,
  type ActualizarUsuario,
  type Session,
  type UserDetail,
  type UserSummary,
  type RegistrarUsuario,
} from "../api/authApi";
import { CambiarEstadoRegistro } from "../components/CambiarEstadoRegistro";
import { BarraFiltros, CampoFiltro } from "../components/BarraFiltros";
import { PageHeading } from "../components/PageHeading";
import { claseEstado } from "../utils/estadosOrden";

const roles = [
  "Administrador",
  "Operaciones",
  "Técnico",
  "Gerente",
  "Facturación",
];

type FiltrosUsuarios = { texto: string; rol: string; estado: string };

const filtrosVacios: FiltrosUsuarios = { texto: "", rol: "", estado: "" };

function normalizar(texto: string): string {
  return texto.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLocaleLowerCase("es");
}

export function UsersPage() {
  const users = useLoaderData() as UserSummary[];
  const revalidator = useRevalidator();

  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [aviso, setAviso] = useState("");
  // RM-10-02: usuario al que se le cambia el estado.
  const [cambioEstado, setCambioEstado] = useState<UserSummary | null>(null);
  const session = useRouteLoaderData("app") as Session | undefined;
  const [copiado, setCopiado] = useState(false);
  const [modo, setModo] = useState<"listado" | "registrar" | "editar">("listado");
  const [usuarioEditando, setUsuarioEditando] = useState<UserDetail | null>(null);
  const [cargandoDetalle, setCargandoDetalle] = useState(false);
  const [filtros, setFiltros] = useState<FiltrosUsuarios>(filtrosVacios);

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

  async function abrirEdicion(id: number) {
    setError("");
    setAviso("");
    setErroresCampos({});
    setCargandoDetalle(true);
    try {
      const detalle = await getUserDetail(id);
      setUsuarioEditando(detalle);
      setModo("editar");
    } catch (cause) {
      setError(
        cause instanceof Error
          ? cause.message
          : "No se pudieron cargar los datos del usuario."
      );
    } finally {
      setCargandoDetalle(false);
    }
  }

  async function guardarEdicion(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!usuarioEditando) return;

    const form = new FormData(event.currentTarget);
    const datos: ActualizarUsuario = {
      cedula: usuarioEditando.tienePersona
        ? usuarioEditando.cedula
        : String(form.get("cedula") ?? "").trim(),
      nombre: String(form.get("nombre") ?? "").trim(),
      apellido1: String(form.get("apellido1") ?? "").trim(),
      apellido2: String(form.get("apellido2") ?? "").trim(),
      email: String(form.get("email") ?? "").trim(),
      role: String(form.get("role") ?? "").trim(),
    };

    const errores: Record<string, string> = {};
    if (datos.cedula.length > 30) {
      errores.cedula = "La cédula no puede superar 30 caracteres.";
    }
    if (!datos.nombre) {
      errores.nombre = "Ingrese el nombre.";
    }
    if (!datos.apellido1) {
      errores.apellido1 = "Ingrese el primer apellido.";
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(datos.email)) {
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

    try {
      await updateUser(usuarioEditando.id, datos);
      setAviso("Usuario actualizado correctamente.");
      setUsuarioEditando(null);
      setModo("listado");
      revalidator.revalidate();
    } catch (cause) {
      setError(
        cause instanceof Error
          ? cause.message
          : "No se pudo actualizar el usuario."
      );
      if (cause instanceof Error && "errores" in cause) {
        const validacion = cause as Error & { errores?: Record<string, string> };
        setErroresCampos(validacion.errores ?? {});
      }
    } finally {
      setBusy(false);
    }
  }

  function Campo({
    nombre,
    etiqueta,
    tipo = "text",
    maxLength = 100,
    defaultValue,
    required = true,
    readOnly = false,
  }: {
    nombre: string;
    etiqueta: string;
    tipo?: string;
    maxLength?: number;
    defaultValue?: string;
    required?: boolean;
    readOnly?: boolean;
  }) {
    return (
      <div className="form-field">
        <label htmlFor={nombre}>{etiqueta}</label>

        <input
          id={nombre}
          name={nombre}
          type={tipo}
          maxLength={maxLength}
          defaultValue={defaultValue}
          required={required}
          readOnly={readOnly}
        />

        {erroresCampos[nombre] && (
          <small className="field-error">
            {erroresCampos[nombre]}
          </small>
        )}
      </div>
    );
  }

  const filtrados = users.filter((user) => {
    const texto = normalizar(filtros.texto.trim());
    return (!texto
      || normalizar(user.name).includes(texto)
      || normalizar(user.email).includes(texto))
      && (!filtros.rol || user.role === filtros.rol)
      && (!filtros.estado || user.status === filtros.estado);
  });
  const hayFiltros = filtros.texto !== "" || filtros.rol !== "" || filtros.estado !== "";
  const estados = [...new Set(users.map((user) => user.status))].sort();

  return (
    <div className="content">
      <PageHeading
        etiqueta="ADMINISTRACIÓN"
        titulo="Usuarios"
        descripcion="Consulte las cuentas, edite sus datos, cambie su rol y registre usuarios nuevos."
        volver={
          modo === "registrar"
            ? {
                titulo: "Registrar usuario",
                onVolver: () => {
                  setError("");
                  setErroresCampos({});
                  setModo("listado");
                },
              }
            : modo === "editar"
              ? {
                  titulo: "Editar usuario",
                  onVolver: () => {
                    setError("");
                    setErroresCampos({});
                    setUsuarioEditando(null);
                    setModo("listado");
                  },
                }
              : undefined
        }
        acciones={
          modo === "listado" ? (
            <button
              type="button"
              className="primary-button"
              onClick={() => {
                setError("");
                setAviso("");
                setErroresCampos({});
                setModo("registrar");
              }}
            >
              Registrar usuario
            </button>
          ) : undefined
        }
      />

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

      {modo === "registrar" ? (
        <>
        <section className="client-panel">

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
        </section>
        </>
      ) : modo === "editar" && usuarioEditando ? (
        <section className="client-panel">
          <form
            key={usuarioEditando.id}
            className="form-grid"
            onSubmit={guardarEdicion}
            noValidate
          >
            <Campo
              nombre="cedula"
              etiqueta="Cédula"
              maxLength={30}
              defaultValue={usuarioEditando.cedula}
              required={false}
              readOnly={usuarioEditando.tienePersona}
            />

            <Campo
              nombre="nombre"
              etiqueta="Nombre"
              defaultValue={usuarioEditando.nombre}
            />

            <Campo
              nombre="apellido1"
              etiqueta="Primer apellido"
              defaultValue={usuarioEditando.apellido1}
            />

            <Campo
              nombre="apellido2"
              etiqueta="Segundo apellido"
              defaultValue={usuarioEditando.apellido2}
              required={false}
            />

            <Campo
              nombre="email"
              etiqueta="Correo electrónico"
              tipo="email"
              maxLength={254}
              defaultValue={usuarioEditando.email}
            />

            <div className="form-field">
              <label htmlFor="role">Rol</label>

              <select
                id="role"
                name="role"
                defaultValue={usuarioEditando.role}
                required
              >
                {roles.map((role) => (
                  <option key={role} value={role}>
                    {role}
                  </option>
                ))}
              </select>
              {erroresCampos.role && (
                <small className="field-error">{erroresCampos.role}</small>
              )}
            </div>

            <div className="form-actions">
              <button
                className="primary-button"
                type="submit"
                disabled={busy}
              >
                {busy ? "Guardando..." : "Guardar cambios"}
              </button>
              <button
                className="secondary-button"
                type="button"
                disabled={busy}
                onClick={() => {
                  setError("");
                  setErroresCampos({});
                  setUsuarioEditando(null);
                  setModo("listado");
                }}
              >
                Cancelar
              </button>
            </div>
          </form>
        </section>
      ) : (
        <section className="data-list" aria-label="Listado de usuarios">
          <BarraFiltros
            etiqueta="Filtrar usuarios"
            onLimpiar={() => setFiltros(filtrosVacios)}
            puedeLimpiar={hayFiltros}
            filtrosActivos={[filtros.rol, filtros.estado].filter(Boolean).length}
            masFiltros={
              <>
                <CampoFiltro id="filtroUsuarioRol" etiqueta="Rol">
                  <select
                    id="filtroUsuarioRol"
                    value={filtros.rol}
                    onChange={(e) => setFiltros({ ...filtros, rol: e.target.value })}
                  >
                    <option value="">Todos los roles</option>
                    {roles.map((role) => (
                      <option key={role} value={role}>{role}</option>
                    ))}
                  </select>
                </CampoFiltro>
                <CampoFiltro id="filtroUsuarioEstado" etiqueta="Estado" ancho="corto">
                  <select
                    id="filtroUsuarioEstado"
                    value={filtros.estado}
                    onChange={(e) => setFiltros({ ...filtros, estado: e.target.value })}
                  >
                    <option value="">Todos</option>
                    {estados.map((estado) => (
                      <option key={estado} value={estado}>{estado}</option>
                    ))}
                  </select>
                </CampoFiltro>
              </>
            }
          >
            <CampoFiltro id="filtroUsuarioTexto" etiqueta="Buscar" ancho="largo">
              <input
                id="filtroUsuarioTexto"
                type="search"
                placeholder="Nombre o correo"
                value={filtros.texto}
                onChange={(e) => setFiltros({ ...filtros, texto: e.target.value })}
              />
            </CampoFiltro>
          </BarraFiltros>

          <p className="list-summary" role="status">
            {filtrados.length} {filtrados.length === 1 ? "usuario" : "usuarios"}
            {hayFiltros ? " (filtrados)" : ""}
          </p>

          {filtrados.length === 0 ? (
            <div className="list-empty-state">
              <h3>No se encontraron usuarios</h3>
              <p>
                {hayFiltros
                  ? "Ningún usuario cumple con los filtros. Pruebe con otros criterios."
                  : "Cuando registre usuarios, aparecerán aquí."}
              </p>
            </div>
          ) : (
            <div className="data-list-scroll">
              <table className="data-list-table">
                <thead>
                  <tr>
                    <th>Nombre</th>
                    <th>Correo</th>
                    <th>Rol</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                  </tr>
                </thead>
                <tbody>
                  {filtrados.map((user) => (
                    <tr key={user.id}>
                      {/* data-label: en celular cada fila se muestra como tarjeta, igual que en órdenes */}
                      <td className="celda-principal"><strong>{user.name}</strong></td>
                      <td data-label="Correo">{user.email}</td>
                      <td data-label="Rol">
                        <select
                          key={`${user.id}-${user.role}`}
                          aria-label={`Rol de ${user.name}`}
                          value={user.role}
                          disabled={user.status !== "Activo" || busy}
                          onChange={(event) =>
                            cambiarRol(user.id, user.name, event.target.value)
                          }
                        >
                          {roles.map((role) => (
                            <option key={role} value={role}>{role}</option>
                          ))}
                        </select>
                      </td>
                      <td className="celda-estado">
                        <span className={claseEstado(user.status)}>{user.status}</span>
                      </td>
                      <td className="data-list-actions">
                        <button
                          type="button"
                          className="secondary-button"
                          disabled={busy || cargandoDetalle}
                          aria-label={`Editar a ${user.name}`}
                          onClick={() => void abrirEdicion(user.id)}
                        >
                          Editar
                        </button>
                        {user.status === "Pendiente" ? (
                          <button
                            type="button"
                            className="secondary-button"
                            onClick={() => renovarActivacion(user.id, user.name)}
                          >
                            Nuevo código
                          </button>
                        ) : user.status === "Activo" || user.status === "Inactivo" ? (
                          <button
                            type="button"
                            className="secondary-button"
                            disabled={busy || (user.status === "Activo" && user.id === session?.id)}
                            title={user.status === "Activo" && user.id === session?.id ? "No puede desactivar su propia cuenta" : undefined}
                            aria-label={`${user.status === "Activo" ? "Desactivar" : "Reactivar"} a ${user.name}`}
                            onClick={() => setCambioEstado(user)}
                          >
                            {user.status === "Activo" ? "Desactivar" : "Reactivar"}
                          </button>
                        ) : null}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>
      )}

      {cambioEstado && (
        <CambiarEstadoRegistro
          tipo="usuario"
          id={cambioEstado.id}
          nombre={cambioEstado.name}
          activo={cambioEstado.status === "Activo"}
          onCerrar={() => setCambioEstado(null)}
          onHecho={(mensaje) => {
            setCambioEstado(null);
            setError("");
            setAviso(mensaje);
            revalidator.revalidate();
          }}
        />
      )}
    </div>
  );
}
