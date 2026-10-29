import { useMemo, useState } from "react";
import FullCalendar from "@fullcalendar/react";
import timeGridPlugin from "@fullcalendar/timegrid";
import listPlugin from "@fullcalendar/list";
import esLocale from "@fullcalendar/core/locales/es";
import type { DatesSetArg, EventContentArg, EventInput } from "@fullcalendar/core";
import {
  obtenerCalendarioTecnicos,
  type CalendarioTecnicos as DatosCalendario,
} from "../api/agendaApi";
import { claseEstado } from "../utils/estadosOrden";

// Un color por técnico (tonos de la marca y vecinos), para reconocerlo en toda la semana.
const COLORES = ["#2d6bb4", "#638300", "#9a8f12", "#7a4fb0", "#c0632b", "#1f8a83", "#a12a6b", "#4a5a63"];

function comoFecha(fecha: Date): string {
  return [
    fecha.getFullYear(),
    String(fecha.getMonth() + 1).padStart(2, "0"),
    String(fecha.getDate()).padStart(2, "0"),
  ].join("-");
}

const hora = (valor: string | null) => valor?.slice(0, 5) ?? null;
const esCelular = () => typeof window !== "undefined" && window.matchMedia?.("(max-width: 620px)").matches;

// Calendario semanal de las órdenes asignadas (FullCalendar): qué técnico, qué día y a
// qué hora. Las restricciones de disponibilidad las valida la API al asignar o reprogramar.
export function CalendarioTecnicos() {
  const [tecnicoId, setTecnicoId] = useState("");
  const [datos, setDatos] = useState<DatosCalendario | null>(null);
  const [cargando, setCargando] = useState(false);
  const [error, setError] = useState("");

  // FullCalendar avisa qué semana muestra; con eso se piden las asignaciones de ese rango.
  async function cargarRango(rango: DatesSetArg) {
    const hasta = new Date(rango.end);
    hasta.setDate(hasta.getDate() - 1);
    setCargando(true);
    setError("");
    try {
      setDatos(await obtenerCalendarioTecnicos(comoFecha(rango.start), comoFecha(hasta)));
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No fue posible cargar el calendario.");
    } finally {
      setCargando(false);
    }
  }

  const tecnicos = useMemo(() => datos?.tecnicos ?? [], [datos]);

  const eventos = useMemo<EventInput[]>(() => {
    const colorDe = (empleadoId: number) =>
      COLORES[Math.max(0, tecnicos.findIndex((t) => t.empleadoId === empleadoId)) % COLORES.length];
    const nombreDe = (empleadoId: number) =>
      tecnicos.find((t) => t.empleadoId === empleadoId)?.nombre ?? `Técnico #${empleadoId}`;

    return (datos?.asignaciones ?? [])
      .filter((a) => !tecnicoId || String(a.empleadoId) === tecnicoId)
      .map((a) => {
        const dia = a.fecha.slice(0, 10);
        const inicio = hora(a.horaInicio);
        const fin = hora(a.horaFin);
        const horario = inicio ? (fin ? `${inicio}–${fin}` : inicio) : "Sin hora";
        return {
          id: `${a.ordenCompletaId}-${a.empleadoId}`,
          title: `${a.numeroOrden} · ${nombreDe(a.empleadoId)}`,
          start: inicio ? `${dia}T${inicio}` : dia,
          // Sin duración estimada se muestra una hora para que la orden se vea en el día.
          end: inicio ? `${dia}T${fin ?? inicio}` : undefined,
          allDay: !inicio,
          backgroundColor: colorDe(a.empleadoId),
          borderColor: colorDe(a.empleadoId),
          extendedProps: {
            numeroOrden: a.numeroOrden,
            tecnico: nombreDe(a.empleadoId),
            estado: a.estado,
            horario,
          },
        } satisfies EventInput;
      });
  }, [datos, tecnicoId, tecnicos]);

  function contenidoEvento(arg: EventContentArg) {
    const { numeroOrden, tecnico, estado, horario } = arg.event.extendedProps as {
      numeroOrden: string; tecnico: string; estado: string | null; horario: string;
    };
    return (
      <div className="agenda-event" title={`${numeroOrden} · ${tecnico}${estado ? ` · ${estado}` : ""}`}>
        <span className="agenda-event-time">{horario}</span>
        <span className="agenda-event-tech">{tecnico}</span>
        <span className="agenda-event-order">{numeroOrden}</span>
        {estado && <span className={claseEstado(estado)}>{estado}</span>}
      </div>
    );
  }

  return (
    <div className="agenda-calendar">
      <div className="agenda-calendar-toolbar">
        <label className="agenda-calendar-filter">
          Técnico
          <select value={tecnicoId} onChange={(e) => setTecnicoId(e.target.value)}>
            <option value="">Todos</option>
            {tecnicos.map((t) => (
              <option key={t.empleadoId} value={t.empleadoId}>{t.nombre}</option>
            ))}
          </select>
        </label>
        {cargando && <span role="status" className="agenda-calendar-loading">Cargando calendario...</span>}
      </div>

      {error && <div className="inline-error" role="alert">{error}</div>}

      <FullCalendar
        plugins={[timeGridPlugin, listPlugin]}
        locale={esLocale}
        initialView={esCelular() ? "listWeek" : "timeGridWeek"}
        headerToolbar={{ left: "prev,next today", center: "title", right: "timeGridWeek,listWeek" }}
        firstDay={1}
        allDayText="Sin hora"
        slotMinTime="06:00:00"
        slotMaxTime="21:00:00"
        slotLabelFormat={{ hour: "2-digit", minute: "2-digit", hour12: false }}
        eventTimeFormat={{ hour: "2-digit", minute: "2-digit", hour12: false }}
        slotEventOverlap={false}
        nowIndicator
        height="auto"
        noEventsText="No hay órdenes asignadas en este rango."
        datesSet={(rango) => void cargarRango(rango)}
        events={eventos}
        eventContent={contenidoEvento}
      />
    </div>
  );
}
