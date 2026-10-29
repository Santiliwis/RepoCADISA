import { useEffect, useMemo, useState } from "react";
import {
  obtenerCalendarioTecnicos,
  type CalendarioTecnicos as DatosCalendario,
} from "../api/agendaApi";
import { claseEstadoOrden } from "../utils/estadosOrden";

const DIAS = ["Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"];
// Un color por técnico (tonos de la marca y vecinos), para reconocerlo en toda la semana.
const COLORES = ["#2d6bb4", "#638300", "#9a8f12", "#7a4fb0", "#c0632b", "#1f8a83", "#a12a6b", "#4a5a63"];

function comoFecha(fecha: Date): string {
  return [
    fecha.getFullYear(),
    String(fecha.getMonth() + 1).padStart(2, "0"),
    String(fecha.getDate()).padStart(2, "0"),
  ].join("-");
}

function lunesDe(fecha: Date): Date {
  const lunes = new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate());
  lunes.setDate(lunes.getDate() - ((lunes.getDay() + 6) % 7));
  return lunes;
}

function sumarDias(fecha: Date, dias: number): Date {
  const nueva = new Date(fecha);
  nueva.setDate(nueva.getDate() + dias);
  return nueva;
}

const hora = (valor: string | null) => valor?.slice(0, 5) ?? null;

// Vista semanal de las órdenes asignadas: qué técnico, qué día y a qué hora.
export function CalendarioTecnicos() {
  const [lunes, setLunes] = useState(() => lunesDe(new Date()));
  const [tecnicoId, setTecnicoId] = useState("");
  // Cada respuesta guarda la semana a la que pertenece: así "cargando" y el error se
  // derivan de la semana visible sin llamar a setState dentro del efecto.
  const [respuesta, setRespuesta] = useState<{
    semana: string;
    datos: DatosCalendario | null;
    error: string;
  } | null>(null);

  const dias = useMemo(() => DIAS.map((_, i) => sumarDias(lunes, i)), [lunes]);
  const hoy = comoFecha(new Date());
  const semana = comoFecha(lunes);
  const cargando = respuesta?.semana !== semana;
  const datos = respuesta?.datos ?? null;
  const error = cargando ? "" : respuesta?.error ?? "";

  useEffect(() => {
    const controller = new AbortController();
    const desde = new Date(`${semana}T00:00:00`);
    obtenerCalendarioTecnicos(semana, comoFecha(sumarDias(desde, 6)), controller.signal)
      .then((datosSemana) => setRespuesta({ semana, datos: datosSemana, error: "" }))
      .catch((cause: unknown) => {
        if (cause instanceof DOMException && cause.name === "AbortError") return;
        setRespuesta({
          semana,
          datos: null,
          error: cause instanceof Error ? cause.message : "No fue posible cargar el calendario.",
        });
      });
    return () => controller.abort();
  }, [semana]);

  const tecnicos = datos?.tecnicos ?? [];
  const colorDe = (empleadoId: number) =>
    COLORES[Math.max(0, tecnicos.findIndex((t) => t.empleadoId === empleadoId)) % COLORES.length];
  const nombreDe = (empleadoId: number) =>
    tecnicos.find((t) => t.empleadoId === empleadoId)?.nombre ?? `Técnico #${empleadoId}`;
  const asignaciones = (datos?.asignaciones ?? [])
    .filter((a) => !tecnicoId || String(a.empleadoId) === tecnicoId);

  const rango = `${dias[0].toLocaleDateString("es-CR", { day: "numeric", month: "short" })} – ${dias[6]
    .toLocaleDateString("es-CR", { day: "numeric", month: "short", year: "numeric" })}`;

  return (
    <div className="agenda-calendar">
      <div className="agenda-calendar-toolbar">
        <div className="agenda-calendar-nav" role="group" aria-label="Cambiar semana">
          <button type="button" className="secondary-button" onClick={() => setLunes(sumarDias(lunes, -7))}>
            ‹ Anterior
          </button>
          <button type="button" className="secondary-button" onClick={() => setLunes(lunesDe(new Date()))}>
            Hoy
          </button>
          <button type="button" className="secondary-button" onClick={() => setLunes(sumarDias(lunes, 7))}>
            Siguiente ›
          </button>
        </div>
        <strong className="agenda-calendar-range" aria-live="polite">{rango}</strong>
        <label className="agenda-calendar-filter">
          Técnico
          <select value={tecnicoId} onChange={(e) => setTecnicoId(e.target.value)}>
            <option value="">Todos</option>
            {tecnicos.map((t) => (
              <option key={t.empleadoId} value={t.empleadoId}>{t.nombre}</option>
            ))}
          </select>
        </label>
      </div>

      {error && <div className="inline-error" role="alert">{error}</div>}
      {cargando && <p role="status" className="agenda-calendar-loading">Cargando calendario...</p>}

      <div className="agenda-week" aria-busy={cargando}>
        {dias.map((dia, i) => {
          const clave = comoFecha(dia);
          const delDia = asignaciones.filter((a) => a.fecha.slice(0, 10) === clave);
          return (
            <section
              key={clave}
              className={clave === hoy ? "agenda-day today" : "agenda-day"}
              aria-label={dia.toLocaleDateString("es-CR", { weekday: "long", day: "numeric", month: "long" })}
            >
              <header>
                <span>{DIAS[i]}</span>
                <strong>{dia.getDate()}</strong>
              </header>
              {delDia.length === 0 ? (
                <p className="agenda-day-empty">Libre</p>
              ) : (
                <ul>
                  {delDia.map((a) => (
                    <li
                      key={`${a.ordenCompletaId}-${a.empleadoId}`}
                      className="agenda-event"
                      style={{ borderLeftColor: colorDe(a.empleadoId) }}
                      title={`${a.numeroOrden} · ${nombreDe(a.empleadoId)}${a.estado ? ` · ${a.estado}` : ""}`}
                    >
                      <span className="agenda-event-time">
                        {hora(a.horaInicio) ?? "Sin hora"}
                        {hora(a.horaFin) ? `–${hora(a.horaFin)}` : ""}
                      </span>
                      <span className="agenda-event-tech" style={{ color: colorDe(a.empleadoId) }}>
                        {nombreDe(a.empleadoId)}
                      </span>
                      <span className="agenda-event-order">{a.numeroOrden}</span>
                      {a.estado && <span className={claseEstadoOrden(a.estado)}>{a.estado}</span>}
                    </li>
                  ))}
                </ul>
              )}
            </section>
          );
        })}
      </div>

      {!cargando && !error && asignaciones.length === 0 && (
        <p className="agenda-empty">No hay órdenes asignadas esta semana{tecnicoId ? " para este técnico" : ""}.</p>
      )}
    </div>
  );
}
