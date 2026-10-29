import { lazy, Suspense, useEffect, useState, type FormEvent } from "react";

import {
  actualizarEspecialidadesTecnico,
  consultarDisponibilidad,
  obtenerOpcionesAgenda,
  type AgendaOpciones,
  type ResultadoDisponibilidad,
} from "../api/agendaApi";
import { PageHeading } from "../components/PageHeading";
import "../styles/agenda.css";

// FullCalendar pesa unos 250 kB: se descarga solo al abrir la Agenda.
const CalendarioTecnicos = lazy(() =>
  import("../components/CalendarioTecnicos").then((m) => ({ default: m.CalendarioTecnicos })));
import { MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD } from "../utils/funcionalidades";

type ConsultaForm = {
  fecha: string;
  horaInicio: string;
  horaFin: string;
  categoriaServicioId: string;
};

function fechaLocalActual(): string {
  const hoy = new Date();
  return [
    hoy.getFullYear(),
    String(hoy.getMonth() + 1).padStart(2, "0"),
    String(hoy.getDate()).padStart(2, "0"),
  ].join("-");
}

export function AgendaPage() {
  const [opciones, setOpciones] = useState<AgendaOpciones | null>(null);
  const [consulta, setConsulta] = useState<ConsultaForm>({
    fecha: fechaLocalActual(),
    horaInicio: "08:00",
    horaFin: "09:00",
    categoriaServicioId: "",
  });
  const [resultado, setResultado] = useState<ResultadoDisponibilidad | null>(null);
  const [cargandoOpciones, setCargandoOpciones] = useState(true);
  const [consultando, setConsultando] = useState(false);
  const [guardandoTecnico, setGuardandoTecnico] = useState<number | null>(null);
  const [error, setError] = useState("");
  const [mensajeGuardado, setMensajeGuardado] = useState("");
  const [especialidades, setEspecialidades] = useState<Record<number, number[]>>({});

  useEffect(() => {
    const controller = new AbortController();
    obtenerOpcionesAgenda(controller.signal)
      .then((datos) => {
        setOpciones(datos);
        setEspecialidades(Object.fromEntries(
          datos.tecnicos.map((tecnico) => [
            tecnico.empleadoId,
            tecnico.categoriaServicioIds,
          ]),
        ));
      })
      .catch((cause: unknown) => {
        if (cause instanceof DOMException && cause.name === "AbortError") return;
        setError(cause instanceof Error
          ? cause.message
          : "No fue posible cargar las opciones de agenda.");
      })
      .finally(() => setCargandoOpciones(false));
    return () => controller.abort();
  }, []);

  function actualizarConsulta(campo: keyof ConsultaForm, valor: string) {
    setConsulta((actual) => ({ ...actual, [campo]: valor }));
    setError("");
  }

  async function manejarConsulta(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setResultado(null);

    if (!consulta.fecha || !consulta.horaInicio
      || (MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD && !consulta.horaFin)) {
      setError(MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD
        ? "Indique la fecha y el intervalo horario que desea consultar."
        : "Indique la fecha y la hora de inicio que desea consultar.");
      return;
    }
    if (MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD && consulta.horaFin <= consulta.horaInicio) {
      setError("La hora de fin debe ser posterior a la hora de inicio.");
      return;
    }

    try {
      setConsultando(true);
      const respuesta = await consultarDisponibilidad({
        fecha: consulta.fecha,
        horaInicio: consulta.horaInicio,
        ...(MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD ? { horaFin: consulta.horaFin } : {}),
        ...(consulta.categoriaServicioId
          ? { categoriaServicioId: Number(consulta.categoriaServicioId) }
          : {}),
      });
      setResultado(respuesta);
    } catch (cause) {
      setError(cause instanceof Error
        ? cause.message
        : "No fue posible consultar la disponibilidad.");
    } finally {
      setConsultando(false);
    }
  }

  async function guardarEspecialidades(empleadoId: number) {
    setError("");
    setMensajeGuardado("");
    try {
      setGuardandoTecnico(empleadoId);
      await actualizarEspecialidadesTecnico(
        empleadoId,
        especialidades[empleadoId] ?? [],
      );
      setOpciones((actual) => actual && ({
        ...actual,
        tecnicos: actual.tecnicos.map((tecnico) =>
          tecnico.empleadoId === empleadoId
            ? { ...tecnico, categoriaServicioIds: especialidades[empleadoId] ?? [] }
            : tecnico,
        ),
      }));
      setMensajeGuardado("Especialidades guardadas. Ya puede filtrar la agenda por categoría.");
    } catch (cause) {
      setError(cause instanceof Error
        ? cause.message
        : "No fue posible guardar las especialidades.");
    } finally {
      setGuardandoTecnico(null);
    }
  }

  return (
    <div className="content agenda-page">
      <PageHeading
        etiqueta="PLANIFICACIÓN OPERATIVA"
        titulo="Agenda de técnicos"
        descripcion="Consulte asignaciones en el calendario y encuentre personal disponible antes de programar un servicio."
      />

      {error && <div className="inline-error" role="alert">{error}</div>}

      {/* Dos columnas: a la izquierda la consulta puntual y a la derecha el calendario semanal. */}
      <div className="agenda-columns">
      <section className="agenda-section" aria-labelledby="consulta-agenda">
        <div className="section-title">
          <h2 id="consulta-agenda">Consultar horario</h2>
          <p>
            {MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD
              ? "Los intervalos se consideran desde la hora de inicio hasta la hora de fin, sin incluir esta última."
              : "Indique la hora en que inicia el trabajo para ver qué técnicos están libres o tienen otra orden en curso a esa hora."}
          </p>
        </div>

        <form className="agenda-query" onSubmit={manejarConsulta}>
          <label>
            Fecha
            <input
              type="date"
              value={consulta.fecha}
              onChange={(event) => actualizarConsulta("fecha", event.target.value)}
              required
            />
          </label>
          <label>
            Hora de inicio
            <input
              type="time"
              value={consulta.horaInicio}
              onChange={(event) => actualizarConsulta("horaInicio", event.target.value)}
              required
            />
          </label>
          {MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD && (
            <label>
              Hora de fin
              <input
                type="time"
                value={consulta.horaFin}
                onChange={(event) => actualizarConsulta("horaFin", event.target.value)}
                required
              />
            </label>
          )}
          <label>
            Especialidad
            <select
              value={consulta.categoriaServicioId}
              onChange={(event) => actualizarConsulta("categoriaServicioId", event.target.value)}
              disabled={cargandoOpciones}
            >
              <option value="">Todas las especialidades</option>
              {opciones?.categorias.map((categoria) => (
                <option key={categoria.categoriaServicioId} value={categoria.categoriaServicioId}>
                  {categoria.nombre}
                </option>
              ))}
            </select>
          </label>
          <button className="primary-button" type="submit" disabled={consultando || cargandoOpciones}>
            {consultando ? "Consultando..." : "Consultar disponibilidad"}
          </button>
        </form>

        {resultado && (
          <div className="agenda-results" aria-live="polite">
            <p className={resultado.hayDisponibles ? "inline-success" : "inline-error"}>
              {resultado.mensaje}
            </p>
            {resultado.tecnicos.length > 0 && (
              <div className="data-list">
              <div className="data-list-scroll">
                <table className="data-list-table">
                  <thead>
                    <tr>
                      <th scope="col">Técnico</th>
                      <th scope="col">Estado</th>
                      <th scope="col">Asignaciones en conflicto</th>
                    </tr>
                  </thead>
                  <tbody>
                    {resultado.tecnicos.map((tecnico) => (
                      <tr key={tecnico.empleadoId}>
                        <td className="celda-principal"><strong>{tecnico.nombre}</strong></td>
                        <td className="celda-estado">
                          <span className={tecnico.disponible ? "status-pill estado-finalizada" : "status-pill estado-cancelada"}>
                            {tecnico.disponible ? "Disponible" : "En conflicto"}
                          </span>
                        </td>
                        <td data-label="Asignaciones">
                          {tecnico.conflictos.length === 0
                            ? "Sin asignaciones en el intervalo"
                            : (
                              <ul className="agenda-conflicts">
                                {tecnico.conflictos.map((conflicto) => (
                                  <li key={`${tecnico.empleadoId}-${conflicto.ordenCompletaId}`}>
                                    <strong>{conflicto.numeroOrden}</strong>
                                    {" · "}{conflicto.intervalo}
                                    <small>{conflicto.motivo}</small>
                                  </li>
                                ))}
                              </ul>
                            )}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              </div>
            )}
          </div>
        )}
      </section>

      <section className="agenda-section" aria-labelledby="calendario-agenda">
        <div className="section-title">
          <h2 id="calendario-agenda">Calendario de asignaciones</h2>
          <p>Vea por semana qué técnico atiende cada orden, qué día y a qué hora.</p>
        </div>
        <Suspense fallback={<p className="data-loading" role="status">Cargando calendario...</p>}>
          <CalendarioTecnicos />
        </Suspense>
      </section>
      </div>

      <section className="agenda-section" aria-labelledby="especialidades-agenda">
        <div className="section-title">
          <h2 id="especialidades-agenda">Especialidades de técnicos</h2>
          <p>Asigne categorías de servicio para que el filtro muestre solo técnicos habilitados y disponibles.</p>
        </div>

        {cargandoOpciones ? (
          <p role="status">Cargando técnicos y categorías...</p>
        ) : opciones?.tecnicos.length ? (
          <div className="agenda-specialty-list">
            {opciones.tecnicos.map((tecnico) => (
              <div className="agenda-specialty-row" key={tecnico.empleadoId}>
                <div>
                  <strong>{tecnico.nombre}</strong>
                  <small>Seleccione las categorías que puede atender.</small>
                </div>
                <label>
                  Especialidades
                  <select
                    multiple
                    size={Math.min(Math.max(opciones.categorias.length, 2), 5)}
                    aria-label={`Especialidades de ${tecnico.nombre}`}
                    value={(especialidades[tecnico.empleadoId] ?? []).map(String)}
                    onChange={(event) => {
                      const seleccionadas = Array.from(
                        event.currentTarget.selectedOptions,
                        (option) => Number(option.value),
                      );
                      setEspecialidades((actual) => ({
                        ...actual,
                        [tecnico.empleadoId]: seleccionadas,
                      }));
                    }}
                    disabled={opciones.categorias.length === 0}
                  >
                    {opciones.categorias.map((categoria) => (
                      <option key={categoria.categoriaServicioId} value={categoria.categoriaServicioId}>
                        {categoria.nombre}
                      </option>
                    ))}
                  </select>
                </label>
                <button
                  className="secondary-button"
                  type="button"
                  onClick={() => void guardarEspecialidades(tecnico.empleadoId)}
                  disabled={guardandoTecnico === tecnico.empleadoId}
                >
                  {guardandoTecnico === tecnico.empleadoId ? "Guardando..." : "Guardar"}
                </button>
              </div>
            ))}
          </div>
        ) : (
          <p className="agenda-empty">
            No hay técnicos activos registrados.
          </p>
        )}
        {opciones && opciones.categorias.length === 0 && !cargandoOpciones && (
          <p className="agenda-empty">No hay categorías de servicio para asignar como especialidades.</p>
        )}
        {mensajeGuardado && <p className="inline-success" role="status">{mensajeGuardado}</p>}
      </section>
    </div>
  );
}
