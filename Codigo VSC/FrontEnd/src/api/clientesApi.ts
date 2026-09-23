export type Provincia = {
  provinciaID: number;
  nombreProvincia: string;
};

export type Canton = {
  cantonID: number;
  provinciaID: number;
  nombreCanton: string;
};

export type Distrito = {
  distritoID: number;
  cantonID: number;
  nombreDistrito: string;
};

export type TipoPago = {
  tipoPagoID: number;
  descripcion: string;
};

export type RegistrarClienteRequest = {
  tipoClienteID: number;
  cedula: string;
  nombre: string;
  apellido1: string;
  apellido2: string;
  razonSocial: string;
  telefono: string;
  correo: string;
  distritoID: number;
  direccionExacta: string;
  tipoPagoID: number;
  estadoID?: number;
};

export type RegistrarClienteResponse = {
  clienteId: number;
  mensaje: string;
};

const API_URL = "https://localhost:7043";

async function procesarRespuesta<T>(
  response: Response
): Promise<T> {
  const datos = await response.json();

  if (!response.ok) {
    throw new Error(
      datos.mensaje ??
        "Ocurrió un error al procesar la solicitud."
    );
  }

  return datos as T;
}

export async function obtenerProvincias(): Promise<Provincia[]> {
  const response = await fetch(
    `${API_URL}/api/catalogos/provincias`
  );

  return procesarRespuesta<Provincia[]>(response);
}

export async function obtenerCantones(
  provinciaId: number
): Promise<Canton[]> {
  const response = await fetch(
    `${API_URL}/api/catalogos/cantones?provinciaId=${provinciaId}`
  );

  return procesarRespuesta<Canton[]>(response);
}

export async function obtenerDistritos(
  cantonId: number
): Promise<Distrito[]> {
  const response = await fetch(
    `${API_URL}/api/catalogos/distritos?cantonId=${cantonId}`
  );

  return procesarRespuesta<Distrito[]>(response);
}

export async function obtenerTiposPago(): Promise<TipoPago[]> {
  const response = await fetch(
    `${API_URL}/api/catalogos/tipos-pago`
  );

  return procesarRespuesta<TipoPago[]>(response);
}

export async function registrarCliente(
  cliente: RegistrarClienteRequest
): Promise<RegistrarClienteResponse> {
  const response = await fetch(
    `${API_URL}/api/clientes`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify(cliente),
    }
  );

  return procesarRespuesta<RegistrarClienteResponse>(
    response
  );
}