import { getCsrfToken } from "./authApi";

export type CategoriaEspecialidad = {
  categoriaServicioId: number;
  nombre: string;
};

export type TecnicoEspecialidades = {
  empleadoId: number;
  nombre: string;
  categoriaServicioIds: number[];
};

export type AgendaOpciones = {
  categorias: CategoriaEspecialidad[];
  tecnicos: TecnicoEspecialidades[];
};

export type ConflictoTecnico = {
  ordenCompletaId: number;
  numeroOrden: string;
  intervalo: string;
  motivo: string;
};

export type DisponibilidadTecnico = {
  empleadoId: number;
  nombre: string;
  disponible: boolean;
  conflictos: ConflictoTecnico[];
};

export type ConsultaDisponibilidad = {
  fecha: string;
  horaInicio: string;
  horaFin?: string;
  categoriaServicioId?: number;
};

export type ResultadoDisponibilidad = {
  fecha: string;
  horaInicio: string;
  horaFin: string | null;
  hayDisponibles: boolean;
  mensaje: string;
  tecnicos: DisponibilidadTecnico[];
};

type ApiError = {
  mensaje?: string;
  message?: string;
  title?: string;
  detail?: string;
};

async function leerError(response: Response, fallback: string): Promise<Error> {
  const problema = await response.json().catch(() => null) as ApiError | null;
  return new Error(
    problema?.mensaje
    ?? problema?.message
    ?? problema?.detail
    ?? problema?.title
    ?? fallback,
  );
}

export async function obtenerOpcionesAgenda(
  signal?: AbortSignal,
): Promise<AgendaOpciones> {
  const response = await fetch("/api/agenda/opciones", {
    credentials: "same-origin",
    signal,
  });

  if (!response.ok) {
    throw await leerError(response, "No fue posible cargar los técnicos y sus especialidades.");
  }

  return await response.json() as AgendaOpciones;
}

export async function actualizarEspecialidadesTecnico(
  empleadoId: number,
  categoriaServicioIds: number[],
): Promise<void> {
  const csrfToken = await getCsrfToken();
  const response = await fetch(
    `/api/agenda/tecnicos/${empleadoId}/especialidades`,
    {
      method: "PUT",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-TOKEN": csrfToken,
      },
      body: JSON.stringify({ categoriaServicioIds }),
    },
  );

  if (!response.ok) {
    throw await leerError(response, "No fue posible guardar las especialidades.");
  }
}

export async function consultarDisponibilidad(
  consulta: ConsultaDisponibilidad,
  signal?: AbortSignal,
): Promise<ResultadoDisponibilidad> {
  const parametros = new URLSearchParams({
    fecha: consulta.fecha,
    horaInicio: consulta.horaInicio,
  });
  if (consulta.horaFin) {
    parametros.set("horaFin", consulta.horaFin);
  }
  if (consulta.categoriaServicioId !== undefined) {
    parametros.set("categoriaServicioId", String(consulta.categoriaServicioId));
  }

  const response = await fetch(
    `/api/agenda/disponibilidad?${parametros.toString()}`,
    {
      credentials: "same-origin",
      signal,
    },
  );

  if (!response.ok) {
    throw await leerError(response, "No fue posible consultar la disponibilidad.");
  }

  return await response.json() as ResultadoDisponibilidad;
}

export type TecnicoCalendario = {
  empleadoId: number;
  nombre: string;
};

export type AsignacionCalendario = {
  ordenCompletaId: number;
  numeroOrden: string;
  empleadoId: number;
  fecha: string;
  horaInicio: string | null;
  horaFin: string | null;
  estado: string | null;
};

export type CalendarioTecnicos = {
  desde: string;
  hasta: string;
  tecnicos: TecnicoCalendario[];
  asignaciones: AsignacionCalendario[];
};

// Fechas en formato AAAA-MM-DD, ambas incluidas (máximo seis semanas).
export async function obtenerCalendarioTecnicos(
  desde: string,
  hasta: string,
  signal?: AbortSignal,
): Promise<CalendarioTecnicos> {
  const parametros = new URLSearchParams({ desde, hasta });
  const response = await fetch(`/api/agenda/calendario?${parametros.toString()}`, {
    credentials: "same-origin",
    signal,
  });

  if (!response.ok) {
    throw await leerError(response, "No fue posible cargar el calendario de técnicos.");
  }

  return await response.json() as CalendarioTecnicos;
}
