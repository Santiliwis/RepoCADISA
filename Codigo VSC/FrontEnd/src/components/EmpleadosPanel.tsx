import { useEffect, useState } from "react";
import { useRouteLoaderData } from "react-router-dom";
import type { Session } from "../api/authApi";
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

  return (
    <div className="content">
      <PageHeading
        etiqueta="OPERACIONES"
        titulo="Empleados"
        descripcion="Consulte el personal registrado y su estado."
      />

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
                            {empleado.estadoNombre === "Activo" || empleado.estadoNombre === "Inactivo" ? (
                              <button
                                type="button"
                                className="secondary-button"
                                onClick={() => setCambioEstado(empleado)}
                                aria-label={`${empleado.estadoNombre === "Activo" ? "Desactivar" : "Reactivar"} a ${nombreCompleto(empleado)}`}
                              >
                                {empleado.estadoNombre === "Activo" ? "Desactivar" : "Reactivar"}
                              </button>
                            ) : (
                              <span className="data-list-sin-acciones">—</span>
                            )}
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
