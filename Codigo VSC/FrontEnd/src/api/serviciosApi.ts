import { getCsrfToken } from "./authApi";

export type CategoriaServicio = {
  categoriaServicioID: number;
  descripcionCategoriaServicio: string;
  tipoOrden?: number | null;
};

export type RegistrarServicioRequest = {
  codigo: string;
  nombre: string;
  descripcion: string;
  categoriaServicioID: number;
  unidadCobro: string;
  precioBase: number;
  impuesto: number;
  estado: string;
};

export type RegistrarServicioResponse = {
  servicioId: number;
  mensaje: string;
};

export type ServicioDetalle = {
  servicioId: number;
  codigo: string;
  nombre: string;
  descripcion: string;
  categoriaServicioID: number;
  unidadCobro: string;
  precioBase: number;
  impuesto: number;
  estado: string;
};

export type ServicioActivo = {
  servicioId: number;
  codigo: string;
  nombre: string;
  unidadCobro: string;
  precioBase: number;
  impuesto: number;
  tiempoEstimado?: string | null;
};

export type ServicioListado = {
  servicioId: number;
  codigo: string;
  nombre: string;
  categoriaServicioID: number;
  categoria: string;
  unidadCobro: string;
  precioBase: number;
  impuesto: number;
  tiempoEstimado?: string | null;
  estado: string;
};

export type ActualizarServicioRequest = {
  descripcion: string;
  categoriaServicioID: number;
  unidadCobro: string;
  precioBase: number;
  impuesto: number;
  estado: string;
};

export type CambioServicio = {
  campo: string;
  valorAnterior: string;
  valorNuevo: string;
};

export type ActualizarServicioResponse = {
  mensaje: string;
  cambios: CambioServicio[];
};

export class ServicioValidationError extends Error {
  errores: Record<string, string>;

  constructor(
    mensaje: string,
    errores: Record<string, string>
  ) {
    super(mensaje);
    this.name = "ServicioValidationError";
    this.errores = errores;
  }
}

const API_URL = "";


// =========================================================
// OBTENER CATEGORÍAS
// =========================================================

export async function obtenerCategoriasServicio():
Promise<CategoriaServicio[]> {
  const response = await fetch(
    `${API_URL}/api/servicios/categorias`,
    {
      credentials: "same-origin",
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as
      | CategoriaServicio[]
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
      "No fue posible cargar las categorías de servicio."
    );
  }

  return datos as CategoriaServicio[];
}


// =========================================================
// OBTENER SERVICIOS ACTIVOS
// RM-04-01
// =========================================================

export async function obtenerServiciosActivos():
Promise<ServicioActivo[]> {
  const response = await fetch(
    `${API_URL}/api/servicios/activos`,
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
// LISTAR TODOS LOS SERVICIOS (activos e inactivos)
// =========================================================

export async function obtenerServicios(signal?: AbortSignal): Promise<ServicioListado[]> {
  const response = await fetch(`${API_URL}/api/servicios`, {
    credentials: "same-origin",
    signal,
  });

  if (!response.ok) {
    const problema = await response.json().catch(() => null) as {
      mensaje?: string;
      detail?: string;
    } | null;
    throw new Error(
      problema?.mensaje ?? problema?.detail ?? "No fue posible cargar los servicios."
    );
  }

  return await response.json() as ServicioListado[];
}


// =========================================================
// REGISTRAR SERVICIO
// =========================================================

export async function registrarServicio(
  servicio: RegistrarServicioRequest
): Promise<RegistrarServicioResponse> {
  const csrfToken = await getCsrfToken();

  const response = await fetch(
    `${API_URL}/api/servicios`,
    {
      method: "POST",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-TOKEN": csrfToken,
      },
      body: JSON.stringify(servicio),
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as {
      mensaje?: string;
      message?: string;
      detail?: string;
      errores?: Record<string, string>;
      servicioId?: number;
    } | null;

  if (!response.ok) {
    const mensaje =
      datos?.mensaje ??
      datos?.message ??
      datos?.detail ??
      "No fue posible registrar el servicio.";

    if (datos?.errores) {
      throw new ServicioValidationError(
        mensaje,
        datos.errores
      );
    }

    throw new Error(mensaje);
  }

  return datos as RegistrarServicioResponse;
}


// =========================================================
// OBTENER SERVICIO POR ID
// =========================================================

export async function obtenerServicioPorId(
  servicioId: number
): Promise<ServicioDetalle> {
  const response = await fetch(
    `${API_URL}/api/servicios/${servicioId}`,
    {
      credentials: "same-origin",
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as
      | ServicioDetalle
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
      "No fue posible cargar el servicio."
    );
  }

  return datos as ServicioDetalle;
}


// =========================================================
// ACTUALIZAR SERVICIO
// =========================================================

export async function actualizarServicio(
  servicioId: number,
  servicio: ActualizarServicioRequest
): Promise<ActualizarServicioResponse> {
  const csrfToken = await getCsrfToken();

  const response = await fetch(
    `${API_URL}/api/servicios/${servicioId}`,
    {
      method: "PUT",
      credentials: "same-origin",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-TOKEN": csrfToken,
      },
      body: JSON.stringify(servicio),
    }
  );

  const datos = await response
    .json()
    .catch(() => null) as {
      mensaje?: string;
      message?: string;
      detail?: string;
      errores?: Record<string, string>;
      cambios?: CambioServicio[];
    } | null;

  if (!response.ok) {
    const mensaje =
      datos?.mensaje ??
      datos?.message ??
      datos?.detail ??
      "No fue posible actualizar el servicio.";

    if (datos?.errores) {
      throw new ServicioValidationError(
        mensaje,
        datos.errores
      );
    }

    throw new Error(mensaje);
  }

  return datos as ActualizarServicioResponse;
}