import { useEffect, useState, type FormEvent } from "react";
import { useRouteLoaderData } from "react-router-dom";
import { getCsrfToken, type Session } from "../api/authApi";
import { claseEstado } from "../utils/estadosOrden";
import { BarraFiltros, CampoFiltro } from "./BarraFiltros";
import { CambiarEstadoRegistro } from "./CambiarEstadoRegistro";
import { PageHeading } from "./PageHeading";

interface Empleado {
  empleadoId: number;
  cedula: string;
  nombre: string;
  apellido1: string;
  apellido2: string;
  correo: string | null;
  salario: number | null;
  estadoId: number;
  estadoNombre: string | null;
}

function normalizar(texto: string): string {
  return texto.normalize("NFD").replace(/[̀-ͯ]/g, "").toLocaleLowerCase("es");
}

const nombreCompleto = (e: Empleado) => [e.nombre, e.apellido1, e.apellido2].filter(Boolean).join(" ");

export default function EmpleadosPanel() {
  const [empleados, setEmpleados] = useState<Empleado[]>([]);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState("");
  const [texto, setTexto] = useState("");
  const [estado, setEstado] = useState("");
  // RM-10-02: solo el Administrador activa o desactiva técnicos.
  const session = useRouteLoaderData("app") as Session | undefined;
  const esAdministrador = session?.role === "Administrador";
  const [cambioEstado, setCambioEstado] = useState<Empleado | null>(null);
  const [editando, setEditando] = useState<Empleado | null>(null);
  const [guardando, setGuardando] = useState(false);
  const [erroresCampos, setErroresCampos] = useState<Record<string, string>>({});
  const [aviso, setAviso] = useState("");
  const [version, setVersion] = useState(0);

  useEffect(() => {
    const controller = new AbortController();

    async function cargarEmpleados() {
      try {
        const response = await fetch("/api/empleados", {
          credentials: "same-origin",
          signal: controller.signal,
        });

        if (!response.ok) {
          throw new Error("No se pudieron cargar los empleados.");
        }

        const datos: Empleado[] = await response.json();
        setEmpleados(datos);
      } catch (err) {
        if (controller.signal.aborted) return;

        setError(
          err instanceof Error
            ? err.message
            : "Error al consultar empleados."
        );
      } finally {
        if (!controller.signal.aborted) {
          setCargando(false);
        }
      }
    }

    cargarEmpleados();

    return () => controller.abort();
  }, [version]);

  const busqueda = normalizar(texto.trim());
  const filtrados = empleados.filter((e) =>
    (!busqueda
      || normalizar(nombreCompleto(e)).includes(busqueda)
      || e.cedula.includes(busqueda)
      || normalizar(e.correo ?? "").includes(busqueda))
    && (!estado || e.estadoNombre === estado));
  const estados = [...new Set(empleados.map((e) => e.estadoNombre).filter((n): n is string => Boolean(n)))].sort();
  const hayFiltros = texto !== "" || estado !== "";

  async function guardarEdicion(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!editando) return;

    const form = new FormData(event.currentTarget);
    const nombre = String(form.get("nombre") ?? "").trim();
    const apellido1 = String(form.get("apellido1") ?? "").trim();
    const apellido2 = String(form.get("apellido2") ?? "").trim();
    const correo = String(form.get("correo") ?? "").trim();
    const salarioTexto = String(form.get("salario") ?? "").trim();

    const errores: Record<string, string> = {};
    if (!nombre) errores.nombre = "Ingrese el nombre.";
    if (!apellido1) errores.apellido1 = "Ingrese el primer apellido.";
    if (correo && !/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(correo)) {
      errores.correo = "Ingrese un correo válido.";
    }
    let salario: number | null = null;
    if (salarioTexto !== "") {
      const parsed = Number(salarioTexto);
      if (Number.isNaN(parsed) || parsed < 0) {
        errores.salario = "Ingrese un salario válido.";
      } else {
        salario = parsed;
      }
    }

    if (Object.keys(errores).length > 0) {
      setErroresCampos(errores);
      setError("Revise los datos ingresados.");
      return;
    }

    setGuardando(true);
    setError("");
    setAviso("");
    setErroresCampos({});

    try {
      const token = await getCsrfToken();
      const response = await fetch(`/api/empleados/${editando.empleadoId}`, {
        method: "PUT",
        credentials: "same-origin",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-TOKEN": token,
        },
        body: JSON.stringify({
          nombre,
          apellido1,
          apellido2,
          correo: correo || null,
          salario,
        }),
      });

      if (!response.ok) {
        const body = (await response.json().catch(() => null)) as {
          mensaje?: string;
          errores?: Record<string, string>;
        } | null;
        if (body?.errores) setErroresCampos(body.errores);
        throw new Error(body?.mensaje ?? "No se pudo actualizar el empleado.");
      }

      setAviso("Empleado actualizado correctamente.");
      setEditando(null);
      setVersion((actual) => actual + 1);
    } catch (err) {
      setError(err instanceof Error ? err.message : "No se pudo actualizar el empleado.");
    } finally {
      setGuardando(false);
    }
  }

  return (
    <div className="content">
      <PageHeading
        etiqueta="OPERACIONES"
        titulo="Empleados"
        descripcion={
          esAdministrador
            ? "Consulte el personal registrado, edite sus datos y gestione su estado."
            : "Consulte el personal registrado y su estado."
        }
        volver={
          editando
            ? {
                titulo: "Editar empleado",
                onVolver: () => {
                  setError("");
                  setErroresCampos({});
                  setEditando(null);
                },
              }
            : undefined
        }
      />

      {editando ? (
        <>
          {error && <div className="inline-error" role="alert">{error}</div>}
          <section className="client-panel">
            <form
              key={editando.empleadoId}
              className="form-grid"
              onSubmit={guardarEdicion}
              noValidate
            >
              <div className="form-field">
                <label htmlFor="emp-cedula">Cédula</label>
                <input id="emp-cedula" name="cedula" type="text" defaultValue={editando.cedula} readOnly />
              </div>

              <div className="form-field">
                <label htmlFor="emp-nombre">Nombre</label>
                <input id="emp-nombre" name="nombre" type="text" maxLength={100} defaultValue={editando.nombre} required />
                {erroresCampos.nombre && <small className="field-error">{erroresCampos.nombre}</small>}
              </div>

              <div className="form-field">
                <label htmlFor="emp-apellido1">Primer apellido</label>
                <input id="emp-apellido1" name="apellido1" type="text" maxLength={100} defaultValue={editando.apellido1} required />
                {erroresCampos.apellido1 && <small className="field-error">{erroresCampos.apellido1}</small>}
              </div>

              <div className="form-field">
                <label htmlFor="emp-apellido2">Segundo apellido</label>
                <input id="emp-apellido2" name="apellido2" type="text" maxLength={100} defaultValue={editando.apellido2} />
                {erroresCampos.apellido2 && <small className="field-error">{erroresCampos.apellido2}</small>}
              </div>

              <div className="form-field">
                <label htmlFor="emp-correo">Correo electrónico</label>
                <input id="emp-correo" name="correo" type="email" maxLength={254} defaultValue={editando.correo ?? ""} />
                {erroresCampos.correo && <small className="field-error">{erroresCampos.correo}</small>}
              </div>

              <div className="form-field">
                <label htmlFor="emp-salario">Salario</label>
                <input
                  id="emp-salario"
                  name="salario"
                  type="number"
                  min="0"
                  step="0.01"
                  defaultValue={editando.salario ?? ""}
                />
                {erroresCampos.salario && <small className="field-error">{erroresCampos.salario}</small>}
              </div>

              <div className="form-actions">
                <button className="primary-button" type="submit" disabled={guardando}>
                  {guardando ? "Guardando..." : "Guardar cambios"}
                </button>
                <button
                  className="secondary-button"
                  type="button"
                  disabled={guardando}
                  onClick={() => {
                    setError("");
                    setErroresCampos({});
                    setEditando(null);
                  }}
                >
                  Cancelar
                </button>
              </div>
            </form>
          </section>
        </>
      ) : (
      <section className="data-list" aria-label="Listado de empleados">
        <BarraFiltros
          etiqueta="Filtrar empleados"
          onLimpiar={() => {
            setTexto("");
            setEstado("");
          }}
          puedeLimpiar={hayFiltros}
          filtrosActivos={estado ? 1 : 0}
          masFiltros={
            <CampoFiltro id="filtroEmpleadoEstado" etiqueta="Estado" ancho="corto">
              <select id="filtroEmpleadoEstado" value={estado} onChange={(e) => setEstado(e.target.value)}>
                <option value="">Todos</option>
                {estados.map((nombre) => (
                  <option key={nombre} value={nombre}>{nombre}</option>
                ))}
              </select>
            </CampoFiltro>
          }
        >
          <CampoFiltro id="filtroEmpleadoTexto" etiqueta="Buscar" ancho="largo">
            <input
              id="filtroEmpleadoTexto"
              type="search"
              placeholder="Nombre, cédula o correo"
              value={texto}
              onChange={(e) => setTexto(e.target.value)}
            />
          </CampoFiltro>
        </BarraFiltros>

        {aviso && <div className="inline-success separado" role="status">{aviso}</div>}
        {error && <div className="inline-error separado" role="alert">{error}</div>}

        {cargando && <p className="data-loading" role="status">Cargando empleados...</p>}

        {!cargando && !error && (
          <>
            <p className="list-summary" role="status">
              {filtrados.length} {filtrados.length === 1 ? "empleado" : "empleados"}
              {hayFiltros ? " (filtrados)" : ""}
            </p>

            {filtrados.length === 0 ? (
              <div className="list-empty-state">
                <h3>No se encontraron empleados</h3>
                <p>
                  {hayFiltros
                    ? "Ningún empleado cumple con los filtros. Pruebe con otros criterios."
                    : "No hay empleados registrados."}
                </p>
              </div>
            ) : (
              <div className="data-list-scroll">
                <table className="data-list-table">
                  <thead>
                    <tr>
                      <th>Nombre</th>
                      <th>Cédula</th>
                      <th>Correo</th>
                      <th>Estado</th>
                      {esAdministrador && <th>Acciones</th>}
                    </tr>
                  </thead>
                  <tbody>
                    {filtrados.map((empleado) => (
                      <tr key={empleado.empleadoId}>
                        {/* data-label: en celular cada fila se muestra como tarjeta, igual que en órdenes */}
                        <td className="celda-principal"><strong>{nombreCompleto(empleado)}</strong></td>
                        <td data-label="Cédula">{empleado.cedula}</td>
                        <td data-label="Correo">{empleado.correo ?? "—"}</td>
                        <td className="celda-estado">
                          <span className={claseEstado(empleado.estadoNombre)}>
                            {empleado.estadoNombre ?? "Sin estado"}
                          </span>
                        </td>
                        {esAdministrador && (
                          <td className="data-list-actions">
                            <button
                              type="button"
                              className="secondary-button"
                              onClick={() => {
                                setError("");
                                setAviso("");
                                setErroresCampos({});
                                setEditando(empleado);
                              }}
                              aria-label={`Editar a ${nombreCompleto(empleado)}`}
                            >
                              Editar
                            </button>
                            {empleado.estadoNombre === "Activo" || empleado.estadoNombre === "Inactivo" ? (
                              <button
                                type="button"
                                className="secondary-button"
                                onClick={() => setCambioEstado(empleado)}
                                aria-label={`${empleado.estadoNombre === "Activo" ? "Desactivar" : "Reactivar"} a ${nombreCompleto(empleado)}`}
                              >
                                {empleado.estadoNombre === "Activo" ? "Desactivar" : "Reactivar"}
                              </button>
                            ) : null}
                          </td>
                        )}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </>
        )}
      </section>
      )}

      {cambioEstado && (
        <CambiarEstadoRegistro
          tipo="tecnico"
          id={cambioEstado.empleadoId}
          nombre={nombreCompleto(cambioEstado)}
          activo={cambioEstado.estadoNombre === "Activo"}
          onCerrar={() => setCambioEstado(null)}
          onHecho={(mensaje) => {
            setCambioEstado(null);
            setAviso(mensaje);
            setVersion((actual) => actual + 1);
          }}
        />
      )}
    </div>
  );
}
