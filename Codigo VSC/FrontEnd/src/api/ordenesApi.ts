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

// ─────────────────────────────────────────────
// Nuevos tipos para exportación / impresión
// ─────────────────────────────────────────────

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

type ApiErrorResponse = {
  mensaje?: string;
  message?: string;
  detail?: string;
  errores?: Record<string, string[]>;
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


// =========================================================
// RM-04-01 - CREAR ORDEN DE SERVICIO
// =========================================================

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
    const errorDatos =
      datos as ApiErrorResponse | null;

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


// =========================================================
// EXPORTAR / IMPRIMIR ORDEN
// =========================================================

export async function obtenerOrden(
  id: number | string,
): Promise<OrdenResumen> {
  const response = await fetch(
    `/api/ordenes/${id}`,
    { credentials: "same-origin" }
  );

  if (response.status === 404) {
    throw new Error("La orden no existe.");
  }
  if (response.status === 403) {
    throw new Error("No tiene permiso para ver esta orden.");
  }
  if (!response.ok) {
    throw new Error("No se pudo cargar la orden.");
  }

  return response.json();
}

export async function descargarPdfOrden(
  id: number | string,
): Promise<void> {
  const response = await fetch(
    `/api/ordenes/${id}/exportar`,
    { credentials: "same-origin" }
  );

  if (response.status === 403) {
    throw new Error("No tiene permiso para exportar esta orden.");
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
  a.download = `orden-${id}.pdf`;
  document.body.appendChild(a);
  a.click();
  a.remove();
  URL.revokeObjectURL(url);
}
