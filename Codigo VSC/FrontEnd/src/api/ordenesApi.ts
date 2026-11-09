import { getCsrfToken } from "./authApi";

export type CrearOrdenServicioDetalleRequest = {
  servicioID: number;
  cantidad: number;
};

export type CrearOrdenServicioRequest = {
  clienteID: number;
  direccionID: number;
  fechaServicio: string;
  horaInicio: string;
  prioridad: string;
  observaciones: string;
  servicios: CrearOrdenServicioDetalleRequest[];
};

export type ServicioActivo = {
  servicioId: number;
  codigo: string;
  nombre: string;
  unidadCobro: string;
  precioBase: number;
  impuesto: number;
};

export type CrearOrdenServicioResponse = {
  exitoso: boolean;
  ordenCompletaID: number;
  numeroOrden: string;
  montoEstimado: number;
  estado: string;
  mensaje: string;
  errores: Record<string, string[]>;
};

export interface ServicioOrden {
  codigo: string;
  nombre: string;
  cantidad: number;
  precioUnitario: number;
  impuesto: number;
  total: number;
}

export interface OrdenResumen {
  ordenId: number;
  numero: string;
  fechaCreacion: string;
  clienteNombre: string;
  clienteIdentificacion: string;
  direccion: string;
  estado: string;
  tecnico: string;
  observaciones: string | null;
  servicios: ServicioOrden[];
}

export type DireccionOrdenServicio = {
  direccionID: number;
  descripcion: string;
};

export type DetalleOrdenServicio = {
  servicioID: number;
  nombreServicio: string;
  codigoServicio: string;
  cantidad: number;
  tiempoEstimado?: string | null;
};

export type OrdenServicioDetalle = {
  ordenCompletaID: number;
  numeroOrden: string;
  clienteID: number;
  clienteNombre: string;
  telefonoContacto?: string | null;
  estado: string;
  direccionID: number;
  direcciones: DireccionOrdenServicio[];
  fechaServicio: string | null;
  horaInicio: string | null;
  horaFinEstimada?: string | null;
  prioridad: string;
  observaciones: string | null;
  servicios: DetalleOrdenServicio[];
};

export type ActualizarOrdenServicioRequest = {
  direccionID: number;
  fechaServicio: string;
  horaInicio: string;
  observaciones: string;
  estado: string;
  motivoReprogramacion?: string;
  servicios: CrearOrdenServicioDetalleRequest[];
};

export type CambioOrdenServicio = {
  campo: string;
  valorAnterior: string;
  valorNuevo: string;
};

export type ActualizarOrdenServicioResponse = {
  mensaje: string;
  estado: string;
  cambios: CambioOrdenServicio[];
};

export type OrdenServicioResumen = {
  ordenCompletaID: number;
  numeroOrden: string;
  clienteNombre: string;
  fechaServicio: string | null;
  tecnicoNombre: string | null;
  montoEstimado: number | null;
  estado: string;
};

export type ResultadoOrdenesServicio = {
  ordenes: OrdenServicioResumen[];
  pagina: number;
  tamanoPagina: number;
  totalRegistros: number;
  totalPaginas: number;
};

export type FiltrosOrdenesServicio = {
  numeroOrden?: string;
  fechaInicio?: string;
  fechaFin?: string;
  clienteId?: number;
  tecnicoId?: number;
  estado?: string;
  ordenCompletaID?: number;
};

export type AsignacionOrdenServicio = {
  tecnicoNombre: string;
  estado: string;
  fechaAsignacion: string | null;
};

export type CambioEstadoOrdenServicio = {
  estadoAnterior: string | null;
  estadoNuevo: string;
  fechaCambio: string;
  motivo: string | null;
  usuario: string;
};

export type DocumentoOrdenServicio = {
  nombre: string;
  url: string;
  fechaRegistro: string;
};

// SPRINT 3 - TAREA 1
// Agenda del técnico.

export type MiOrdenTecnico = {
  ordenCompletaID: number;
  numeroOrden: string;
  fechaServicio: string | null;
  horaInicio: string | null;
  estado: string;
  direccion: string;
  clienteNombre: string;
  telefonoContacto: string | null;
  observaciones: string | null;
  servicios: DetalleOrdenServicio[];
};

export type MiAgendaTecnico = {
  ordenes: MiOrdenTecnico[];
  pagina: number;
  tamanoPagina: number;
  totalRegistros: number;
  totalPaginas: number;
};

export type DetalleSeguimientoOrdenServicio =
  OrdenServicioDetalle & {
    montoEstimado: number | null;
    asignaciones: AsignacionOrdenServicio[];
    historialEstados: CambioEstadoOrdenServicio[];
    documentos: DocumentoOrdenServicio[];
  };

// RM-05-01: Asignar técnico.

export type AsignarTecnicoRequest = {
  tecnicoId: number;
  motivo?: string | null;
};

export type AsignarTecnicoResponse = {
  exitoso: boolean;
  mensaje: string;
  ordenCompletaID: number;
  numeroOrden: string;
  estado: string;
  tecnicoNombre: string;
  fechaAsignacion: string;
  tecnicoAnterior: string | null;
};

export type TecnicoDisponible = {
  empleadoId: number;
  nombre: string;
};

// ==========================================
// SPRINT 3 - TAREA 2
// ACTUALIZAR ESTADO DE ORDEN DEL TÉCNICO
// ==========================================

export type EstadoOrdenTecnico =
  | "Asignada"
  | "En proceso"
  | "Finalizada"
  | "Reprogramada";

export type CambiarEstadoOrdenTecnicoRequest = {
  estado: EstadoOrdenTecnico;
  motivo?: string | null;
};

export type ResultadoCambioEstadoOrdenTecnico =
  | "actualizada"
  | "ordenNoEncontrada"
  | "transicionInvalida"
  | "motivoRequerido"
  | "estadoNoConfigurado"
  | "conflicto";

export type CambiarEstadoOrdenTecnicoResponse = {
  exitoso: boolean;
  resultado: ResultadoCambioEstadoOrdenTecnico;
  mensaje: string;
  ordenCompletaID: number;
  numeroOrden: string;
  estadoAnterior: string | null;
  estadoNuevo: string | null;
  fechaCambioUtc: string | null;
  usuarioID: number | null;
  motivo: string | null;
  siguientesEstadosPermitidos: string[];
  pendienteDeOperaciones: boolean;
};

// Permite mostrar los estados siguientes
// cuando el backend rechaza una transición.

export class CambioEstadoTecnicoError extends Error {
  readonly status: number;
  readonly detalle: CambiarEstadoOrdenTecnicoResponse | null;

  constructor(
    mensaje: string,
    status: number,
    detalle: CambiarEstadoOrdenTecnicoResponse | null
  ) {
    super(mensaje);
    this.name = "CambioEstadoTecnicoError";
    this.status = status;
    this.detalle = detalle;
  }
}

// ==========================================
// FIN TIPOS SPRINT 3 - TAREA 2
// ==========================================

type ApiErrorResponse = {
  mensaje?: string;
  message?: string;
  detail?: string;
  errores?: Record<string, string[]>;
  trackingId?: string;
};

export class OrdenValidationError extends Error {
  errores: Record<string, string[]>;

  constructor(
    mensaje: string,
    errores: Record<string, string[]>
  ) {
    super(mensaje);
    this.name = "OrdenValidationError";
    this.errores = errores;
  }
}

const API_URL = "";

async function leerRespuesta<T>(
  response: Response,
  mensajePorDefecto: string
): Promise<T> {
  const datos: unknown = await response
    .json()
    .catch(() => null);

  if (!response.ok) {
    const problema = datos as ApiErrorResponse | null;

    throw new Error(
      problema?.mensaje ??
      problema?.message ??
      problema?.detail ??
      mensajePorDefecto
    );
  }

  return datos as T;
}

// Obtener órdenes de servicio.

export async function obtenerOrdenesServicio(
  pagina = 1,
  tamanoPagina = 10,
  filtros: FiltrosOrdenesServicio = {}
): Promise<ResultadoOrdenesServicio> {
  const parametros = new URLSearchParams({
    pagina: String(pagina),
    tamanoPagina: String(tamanoPagina),
  });

  if (filtros.numeroOrden?.trim()) {
    parametros.set(
      "numeroOrden",
      filtros.numeroOrden.trim()
    );
  }

  if (filtros.fechaInicio) {
    parametros.set("fechaInicio", filtros.fechaInicio);
  }

  if (filtros.fechaFin) {
    parametros.set("fechaFin", filtros.fechaFin);
  }

  if (filtros.clienteId != null) {
    parametros.set(
      "clienteId",
      String(filtros.clienteId)
    );
  }

  if (filtros.tecnicoId != null) {
    parametros.set(
      "tecnicoId",
      String(filtros.tecnicoId)
    );
  }

  if (filtros.estado) {
    parametros.set("estado", filtros.estado);
  }

  if (filtros.ordenCompletaID != null) {
    parametros.set(
      "ordenCompletaID",
      String(filtros.ordenCompletaID)
    );
  }

  const response = await fetch(
    `${API_URL}/api/ordenes?${parametros.toString()}`,
    { credentials: "same-origin" }
  );

  return leerRespuesta(
    response,
    "No fue posible cargar las órdenes de servicio."
  );
}

// SPRINT 3 - TAREA 1
// Obtener las órdenes asignadas al técnico.

export async function obtenerMiAgendaTecnico(
  pagina = 1,
  tamanoPagina = 10
): Promise<MiAgendaTecnico> {
  const parametros = new URLSearchParams({
    pagina: String(pagina),
    tamanoPagina: String(tamanoPagina),
  });

  const response = await fetch(
    `${API_URL}/api/ordenes/mi-agenda?${parametros.toString()}`,
    { credentials: "same-origin" }
  );

  return leerRespuesta(
    response,
    "No fue posible cargar sus órdenes asignadas."
  );
}

// SPRINT 3 - TAREA 1
// Consultar el detalle de una orden.

export async function obtenerDetalleSeguimientoOrden(
  ordenId: number
): Promise<DetalleSeguimientoOrdenServicio> {
  const response = await fetch(
    `${API_URL}/api/ordenes/${ordenId}/detalle`,
    { credentials: "same-origin" }
  );

  return leerRespuesta(
    response,
    "No fue posible cargar el detalle de la orden."
  );
}

// ==========================================
// SPRINT 3 - TAREA 2
// CAMBIAR ESTADO DE LA ORDEN
// ==========================================

export async function cambiarEstadoOrdenTecnico(
  ordenCompletaId: number,
  request: CambiarEstadoOrdenTecnicoRequest
): Promise<CambiarEstadoOrdenTecnicoResponse> {
  if (!Number.isSafeInteger(ordenCompletaId) ||
      ordenCompletaId <= 0) {
    throw new Error("El identificador de la orden no es válido.");
  }

  // Obtener token antifalsificación.
  const csrfToken = await getCsrfToken();

  // Solicitar el cambio al servidor.
  const response = await fetch(
    `${API_URL}/api/ordenes/${ordenCompletaId}/estado-tecnico`,
    {
      method: "PATCH",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-TOKEN": csrfToken,
      },
      body: JSON.stringify({
        estado: request.estado,
        motivo: request.motivo?.trim() || null,
      }),
    }
  );

  const datos: unknown = await response
    .json()
    .catch(() => null);

  if (!response.ok) {
    const problema = datos as
      | Partial<CambiarEstadoOrdenTecnicoResponse>
      | null;

    const errorGeneral = datos as ApiErrorResponse | null;

    let mensaje =
      problema?.mensaje ??
      errorGeneral?.message ??
      errorGeneral?.detail ??
      "No fue posible actualizar el estado de la orden.";

    // Si el servidor devuelve las transiciones
    // permitidas, se muestran al técnico.
    if (
      problema?.siguientesEstadosPermitidos?.length &&
      !mensaje.toLowerCase().includes("transiciones permitidas")
    ) {
      mensaje +=
        " Estados permitidos: " +
        problema.siguientesEstadosPermitidos.join(", ") +
        ".";
    }

    throw new CambioEstadoTecnicoError(
      mensaje,
      response.status,
      problema?.resultado
        ? datos as CambiarEstadoOrdenTecnicoResponse
        : null
    );
  }

  return datos as CambiarEstadoOrdenTecnicoResponse;
}

// ==========================================
// FIN DE LA NUEVA FUNCIONALIDAD
// ==========================================

// RM-05-01: Asignar o reasignar técnico.

export async function asignarTecnico(
  ordenCompletaId: number,
  request: AsignarTecnicoRequest
): Promise<AsignarTecnicoResponse> {
  const csrfToken = await getCsrfToken();

  const response = await fetch(
    `${API_URL}/api/ordenes/${ordenCompletaId}/asignar-tecnico`,
    {
      method: "POST",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-TOKEN": csrfToken,
      },
      body: JSON.stringify({
        tecnicoId: request.tecnicoId,
        motivo: request.motivo ?? null,
      }),
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as
    | AsignarTecnicoResponse
    | ApiErrorResponse
    | null;

  if (!response.ok) {
    const errorDatos = datos as ApiErrorResponse | null;

    throw new Error(
      errorDatos?.mensaje ??
      errorDatos?.message ??
      errorDatos?.detail ??
      "No fue posible asignar el técnico."
    );
  }

  return datos as AsignarTecnicoResponse;
}

// RM-05-01: Obtener técnicos activos.

export async function obtenerTecnicosActivos():
  Promise<TecnicoDisponible[]> {
  const response = await fetch(
    `${API_URL}/api/ordenes/tecnicos-disponibles`,
    { credentials: "same-origin" }
  );

  if (!response.ok) {
    return [];
  }

  return response.json();
}

// Consultar estados reales de las órdenes.

export async function obtenerEstadosOrden():
  Promise<string[]> {
  const response = await fetch(
    `${API_URL}/api/ordenes/estados`,
    { credentials: "same-origin" }
  );

  if (!response.ok) {
    return [];
  }

  return response.json();
}

// Crear una orden de servicio.

export async function crearOrdenServicio(
  orden: CrearOrdenServicioRequest
): Promise<CrearOrdenServicioResponse> {
  const csrfToken = await getCsrfToken();

  const response = await fetch(
    `${API_URL}/api/ordenes`,
    {
      method: "POST",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-TOKEN": csrfToken,
      },
      body: JSON.stringify(orden),
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as
    | CrearOrdenServicioResponse
    | ApiErrorResponse
    | null;

  if (!response.ok) {
    const errorDatos = datos as ApiErrorResponse | null;

    const mensaje =
      errorDatos?.mensaje ??
      errorDatos?.message ??
      errorDatos?.detail ??
      "No fue posible crear la orden de servicio.";

    if (errorDatos?.errores) {
      throw new OrdenValidationError(
        mensaje,
        errorDatos.errores
      );
    }

    throw new Error(mensaje);
  }

  return datos as CrearOrdenServicioResponse;
}

// Buscar una orden por número.

export async function buscarOrdenServicio(
  numeroOrden: string
): Promise<OrdenServicioDetalle> {
  const parametros = new URLSearchParams({
    numeroOrden
  });

  const response = await fetch(
    `${API_URL}/api/ordenes/buscar?${parametros.toString()}`,
    { credentials: "same-origin" }
  );

  const datos = await response
    .json()
    .catch(() => null) as
    | OrdenServicioDetalle
    | ApiErrorResponse
    | null;

  if (!response.ok) {
    const errorDatos = datos as ApiErrorResponse | null;

    throw new Error(
      errorDatos?.mensaje ??
      errorDatos?.message ??
      errorDatos?.detail ??
      "No fue posible buscar la orden de servicio."
    );
  }

  return datos as OrdenServicioDetalle;
}

// Modificar orden de servicio.

export async function actualizarOrdenServicio(
  ordenId: number,
  orden: ActualizarOrdenServicioRequest
): Promise<ActualizarOrdenServicioResponse> {
  const csrfToken = await getCsrfToken();

  const response = await fetch(
    `${API_URL}/api/ordenes/${ordenId}`,
    {
      method: "PUT",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-TOKEN": csrfToken,
      },
      body: JSON.stringify(orden),
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as
    | ActualizarOrdenServicioResponse
    | ApiErrorResponse
    | null;

  if (!response.ok) {
    const errorDatos = datos as ApiErrorResponse | null;

    const mensaje =
      errorDatos?.mensaje ??
      errorDatos?.message ??
      errorDatos?.detail ??
      "No fue posible actualizar la orden de servicio.";

    const mensajeConSeguimiento =
      errorDatos?.trackingId
        ? `${mensaje} (Código de seguimiento: ${errorDatos.trackingId})`
        : mensaje;

    if (errorDatos?.errores) {
      throw new OrdenValidationError(
        mensajeConSeguimiento,
        errorDatos.errores
      );
    }

    throw new Error(mensajeConSeguimiento);
  }

  return datos as ActualizarOrdenServicioResponse;
}

// Obtener servicios activos.

export async function obtenerServiciosActivos():
  Promise<ServicioActivo[]> {
  const response = await fetch(
    "/api/servicios/activos",
    {
      credentials: "same-origin",
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as
    | ServicioActivo[]
    | {
        mensaje?: string;
        message?: string;
        detail?: string;
      }
    | null;

  if (!response.ok) {
    const problema = datos as {
      mensaje?: string;
      message?: string;
      detail?: string;
    } | null;

    throw new Error(
      problema?.mensaje ??
      problema?.message ??
      problema?.detail ??
      "No fue posible cargar los servicios activos."
    );
  }

  return datos as ServicioActivo[];
}

// Obtener una orden para exportación.

export async function obtenerOrden(
  id: number | string
): Promise<OrdenResumen> {
  const response = await fetch(
    `/api/ordenes/${id}`,
    { credentials: "same-origin" }
  );

  if (response.status === 404) {
    throw new Error("La orden no existe.");
  }

  if (response.status === 403) {
    throw new Error(
      "No tiene permiso para ver esta orden."
    );
  }

  if (!response.ok) {
    throw new Error("No se pudo cargar la orden.");
  }

  return response.json();
}

// Descargar PDF de la orden.

export async function descargarPdfOrden(
  id: number | string,
  numeroOrden: string
): Promise<void> {
  const response = await fetch(
    `/api/ordenes/${id}/exportar`,
    { credentials: "same-origin" }
  );

  if (response.status === 403) {
    throw new Error(
      "No tiene permiso para exportar esta orden."
    );
  }

  if (response.status === 404) {
    throw new Error("La orden no existe.");
  }

  if (!response.ok) {
    throw new Error("No se pudo generar el PDF.");
  }

  const blob = await response.blob();
  const url = URL.createObjectURL(blob);

  const a = document.createElement("a");
  a.href = url;
  a.download = `orden-${numeroOrden}.pdf`;

  document.body.appendChild(a);
  a.click();
  a.remove();

  URL.revokeObjectURL(url);
}

// ==========================================
// SPRINT 3 - RM-03-03
// OBSERVACIONES Y EVIDENCIAS DEL TÉCNICO
// ==========================================

export type FotoObservacionOrdenResponse = {
  id: number;
  nombre: string;
  url: string;
};

export type ObservacionOrdenResponse = {
  id: number;
  texto: string;
  autor: string;
  fechaObservacion: string;
  fechaRegistroUtc: string;
  fotografias: FotoObservacionOrdenResponse[];
};

export type CrearObservacionOrdenRequest = {
  texto: string;
  fechaObservacion: string; // yyyy-MM-dd
  fotografias: File[];
};

export const TAMANO_MAXIMO_FOTOGRAFIA = 5 * 1024 * 1024;
export const MAXIMO_FOTOGRAFIAS_OBSERVACION = 5;
export const FORMATOS_FOTOGRAFIA = "JPG, JPEG, PNG y WEBP";

// Devuelve el problema sin alterar el texto ni los archivos seleccionados.
export function validarFotografiasObservacion(
  fotografias: readonly File[]
): string | null {
  if (fotografias.length > MAXIMO_FOTOGRAFIAS_OBSERVACION) {
    return `Puede adjuntar hasta ${MAXIMO_FOTOGRAFIAS_OBSERVACION} fotografías.`;
  }

  for (const foto of fotografias) {
    const extension = foto.name.split(".").pop()?.toLowerCase() ?? "";
    const tipo = foto.type.toLowerCase();
    const permitido =
      ((extension === "jpg" || extension === "jpeg") && tipo === "image/jpeg") ||
      (extension === "png" && tipo === "image/png") ||
      (extension === "webp" && tipo === "image/webp");

    if (!permitido || foto.size <= 0 || foto.size > TAMANO_MAXIMO_FOTOGRAFIA) {
      return `Archivo no permitido: ${foto.name}. Formatos aceptados: ${FORMATOS_FOTOGRAFIA}; tamaño máximo: 5 MB por fotografía.`;
    }
  }

  return null;
}

// Consultar el historial de observaciones de la orden asignada.
export async function obtenerObservacionesOrden(
  ordenCompletaId: number
): Promise<ObservacionOrdenResponse[]> {
  if (!Number.isSafeInteger(ordenCompletaId) || ordenCompletaId <= 0) {
    throw new Error("El identificador de la orden no es válido.");
  }

  const response = await fetch(
    `${API_URL}/api/ordenes/${ordenCompletaId}/observaciones`,
    { credentials: "same-origin" }
  );

  return leerRespuesta<ObservacionOrdenResponse[]>(
    response,
    "No fue posible consultar las observaciones de la orden."
  );
}

// Guardar observación con fotografías opcionales en una sola solicitud.
export async function registrarObservacionOrden(
  ordenCompletaId: number,
  request: CrearObservacionOrdenRequest
): Promise<ObservacionOrdenResponse> {
  if (!Number.isSafeInteger(ordenCompletaId) || ordenCompletaId <= 0) {
    throw new Error("El identificador de la orden no es válido.");
  }

  const texto = request.texto.trim();
  if (texto.length < 1 || texto.length > 3000) {
    throw new Error("La observación debe contener entre 1 y 3000 caracteres.");
  }

  if (!/^\d{4}-\d{2}-\d{2}$/.test(request.fechaObservacion)) {
    throw new Error("Debe indicar la fecha de la observación.");
  }

  const errorFoto = validarFotografiasObservacion(request.fotografias);
  if (errorFoto) throw new Error(errorFoto);

  const form = new FormData();
  form.append("texto", texto);
  form.append("fechaObservacion", request.fechaObservacion);
  request.fotografias.forEach((foto) => form.append("fotografias", foto));

  const csrfToken = await getCsrfToken();
  const response = await fetch(
    `${API_URL}/api/ordenes/${ordenCompletaId}/observaciones`,
    {
      method: "POST",
      credentials: "same-origin",
      headers: { "X-CSRF-TOKEN": csrfToken },
      // No definir Content-Type: el navegador añade el boundary multipart.
      body: form,
    }
  );

  return leerRespuesta<ObservacionOrdenResponse>(
    response,
    "No fue posible registrar la observación."
  );
}

// La fotografía se sirve por un endpoint autenticado.
export function obtenerUrlFotoObservacion(
  ordenCompletaId: number,
  fotoId: number
): string {
  return `${API_URL}/api/ordenes/${ordenCompletaId}/observaciones/fotos/${fotoId}`;
}
