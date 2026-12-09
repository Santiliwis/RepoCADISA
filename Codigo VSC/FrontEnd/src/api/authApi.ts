
export interface Session {
  id: number;
  name: string;
  email: string;
  role: string;
}

export interface UserSummary extends Session {
  status: string;
}

export interface UserDetail extends UserSummary {
  cedula: string;
  nombre: string;
  apellido1: string;
  apellido2: string;
  tienePersona: boolean;
}

export interface ActualizarUsuario {
  cedula: string;
  nombre: string;
  apellido1: string;
  apellido2: string;
  email: string;
  role: string;
}

export interface CreatedUser extends Session {
  activationToken: string;
}

export interface RegistrarUsuario {
  cedula: string;
  nombre: string;
  apellido1: string;
  apellido2: string;
  email: string;
  role: string;
}

export class ValidationError extends Error {
  errores: Record<string, string>;

  constructor(
    mensaje: string,
    errores: Record<string, string>
  ) {
    super(mensaje);
    this.name = "ValidationError";
    this.errores = errores;
  }
}

export async function getCsrfToken(): Promise<string> {
  const response = await fetch("/api/auth/csrf", {
    credentials: "same-origin",
  });

  if (!response.ok) {
    throw new Error("No se pudo preparar la solicitud.");
  }

  const body = (await response.json()) as {
    token: string;
  };

  return body.token;
}

async function request<T>(
  path: string,
  method: string,
  body?: unknown
): Promise<T> {
  const token = await getCsrfToken();

  const response = await fetch(path, {
    method,
    credentials: "same-origin",
    headers: {
      "Content-Type": "application/json",
      "X-CSRF-TOKEN": token,
    },
    body:
      body === undefined
        ? undefined
        : JSON.stringify(body),
  });

  if (!response.ok) {
    const error = (await response.json().catch(() => null)) as {
      message?: string;
      mensaje?: string;
      detail?: string;
      errores?: Record<string, string>;
      trackingId?: string;
    } | null;

    const mensajeBase =
      error?.mensaje ??
      error?.message ??
      error?.detail ??
      "No se pudo completar la operación.";

    const mensaje = error?.trackingId
      ? `${mensajeBase} (Código de seguimiento: ${error.trackingId})`
      : mensajeBase;

    if (error?.errores) {
      throw new ValidationError(mensaje, error.errores);
    }

    throw new Error(mensaje);
  }

  return response.status === 204
    ? (undefined as T)
    : ((await response.json()) as T);
}

export async function getSession(): Promise<Session | null> {
  let ultimoError: unknown = null;

  for (let intento = 0; intento < 10; intento++) {
    try {
      const response = await fetch("/api/auth/me", {
        credentials: "same-origin",
      });

      if (response.status === 401) return null;

      if (!response.ok) {
        throw new Error("No se pudo comprobar la sesión.");
      }

      return (await response.json()) as Session;
    } catch (error) {
      ultimoError = error;
      await new Promise((resolve) =>
        setTimeout(resolve, 500)
      );
    }
  }

  throw ultimoError ??
    new Error("No se pudo comprobar la sesión.");
}

export function login(
  email: string,
  password: string
): Promise<Session> {
  return request("/api/auth/login", "POST", {
    email,
    password,
  });
}

export function logout(): Promise<void> {
  return request("/api/auth/logout", "POST");
}

export function activate(
  token: string,
  password: string
): Promise<void> {
  return request("/api/auth/activate", "POST", {
    token,
    password,
  });
}

export function forgotPassword(
  email: string
): Promise<{ mensaje: string }> {
  return request("/api/auth/forgot-password", "POST", {
    email,
  });
}

export function resetPassword(
  token: string,
  password: string
): Promise<void> {
  return request("/api/auth/reset-password", "POST", {
    token,
    password,
  });
}

export async function listUsers(): Promise<UserSummary[]> {
  const response = await fetch("/api/users", {
    credentials: "same-origin",
  });

  if (!response.ok) {
    throw new Error("No se pudieron cargar los usuarios.");
  }

  return (await response.json()) as UserSummary[];
}

export function createUser(
  datos: RegistrarUsuario
): Promise<CreatedUser> {
  return request("/api/users", "POST", datos);
}

export async function getUserDetail(
  id: number
): Promise<UserDetail> {
  const response = await fetch(`/api/users/${id}`, {
    credentials: "same-origin",
  });

  if (!response.ok) {
    throw new Error("No se pudieron cargar los datos del usuario.");
  }

  return (await response.json()) as UserDetail;
}

export function updateUser(
  id: number,
  datos: ActualizarUsuario
): Promise<UserSummary> {
  return request(`/api/users/${id}`, "PUT", datos);
}

export function assignRole(
  id: number,
  role: string
): Promise<void> {
  return request(`/api/users/${id}/role`, "PUT", {
    role,
  });
}

export function renewActivation(
  id: number
): Promise<{ activationToken: string }> {
  return request(
    `/api/users/${id}/activation`,
    "POST"
  );
}
