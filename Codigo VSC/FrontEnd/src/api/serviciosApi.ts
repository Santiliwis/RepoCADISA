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


// OBTENER CATEGORÍAS DE SERVICIO
export async function obtenerCategoriasServicio():
  Promise<CategoriaServicio[]> {

  const response = await fetch(
    `${API_URL}/api/servicios/categorias`,
    {
      credentials: "same-origin",
    }
  );

  const datos = await response.json().catch(() => null) as
    CategoriaServicio[] |
    {
      mensaje?: string;
      message?: string;
      detail?: string;
    } |
    null;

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


// REGISTRAR SERVICIO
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

  const datos = await response.json().catch(() => null) as {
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