export type agregarUsuarioRequest = {
    EstadoId: number;
    EmpleadoId: number;
    RolId: string;
    PasswordHash: string; 
}

export type agregarUsuarioResponse = {
    UsuarioId: number;
    mensaje: string;
    PasswordHash: string; 
}

export type agregarCorreoRequest={
    Correo: string;
    TipoCorreo: string;
    Cedula: string;
}
export type agregarTelefonoRequest={
    NumeroTelefono: string;
    TipoNumero: string;
    Cedula: string;
}

export type verUsuarioRequest = {
    usuario: agregarUsuarioRequest;
    telefono: agregarTelefonoRequest;
    correo: agregarCorreoRequest;
};



export type cambiarContraseñaRequest = {
    UsuarioId: number;
    ContraseñaActual: string;
    ContraseñaNueva: string;
};

export type cambiarContraseñaResponse = {
    mensaje: string;
    criteriosIncumplidos?: string[];
};

export type verificarContraseñaRequest = {
    usuarioId: number;
    contraseñaActual: string;
};

export type verificarContraseñaResponse = {
    mensaje: string;
};

;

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

export async function obtenerUsuario(
    UsuarioId: number
): Promise<agregarUsuarioResponse> {
    const response = await fetch(
        `${API_URL}/api/usuarios/obtener-usuario?UsuarioId=${UsuarioId}`
    );
    return procesarRespuesta<agregarUsuarioResponse>(response);
}

export async function agregarUsuario(
    solicitud: agregarUsuarioRequest
): Promise<agregarUsuarioResponse> {
    const response = await fetch(
        `${API_URL}/api/usuarios/agregar-usuario`,
        {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
            },
            body: JSON.stringify(solicitud),
        }
    );

    return procesarRespuesta<agregarUsuarioResponse>(
        response
    );
}

export async function ObtenerContraseña(
    solicitud: agregarUsuarioResponse
): Promise<agregarUsuarioResponse> {
    const response = await fetch(
        `${API_URL}/api/usuarios/obtener-contraseña`,
        {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
            },
            body: JSON.stringify(solicitud),
        }
    );

    return procesarRespuesta<agregarUsuarioResponse>(
        response
    );
}

export async function cambiarContraseña(
    solicitud: cambiarContraseñaRequest
): Promise<cambiarContraseñaResponse> {
    const response = await fetch(
        `${API_URL}/api/usuarios/cambiar-contraseña`,
        {
            method: "PUT",
            headers: {
                "Content-Type": "application/json",
            },
            body: JSON.stringify(solicitud),
        }
    );

    return procesarRespuesta<cambiarContraseñaResponse>(
        response
    );
}

export async function verificarContraseña(
    solicitud: verificarContraseñaRequest
): Promise<verificarContraseñaResponse> {
    const response = await fetch(
        `${API_URL}/api/usuarios/verificar-contraseña`,
        {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
            },
            body: JSON.stringify(solicitud),
        }
    );

    return procesarRespuesta<verificarContraseñaResponse>(
        response
    );
}
