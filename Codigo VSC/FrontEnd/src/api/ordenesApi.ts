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