export interface Session {
  id: number;
  name: string;
  email: string;
  role: string;
}

export interface UserSummary extends Session {
  status: string;
}

export interface CreatedUser extends Session {
  activationToken: string;
}

export async function getCsrfToken(): Promise<string> {
  const response = await fetch("/api/auth/csrf", { credentials: "same-origin" });
  if (!response.ok) throw new Error("No se pudo preparar la solicitud.");
  const body = (await response.json()) as { token: string };
  return body.token;
}

async function request<T>(path: string, method: string, body?: unknown): Promise<T> {
  const token = await getCsrfToken();
  const response = await fetch(path, {
    method,
    credentials: "same-origin",
    headers: { "Content-Type": "application/json", "X-CSRF-TOKEN": token },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!response.ok) {
    const error = await response.json().catch(() => null) as { message?: string; detail?: string } | null;
    throw new Error(error?.message ?? error?.detail ?? "No se pudo completar la operación.");
  }
  return response.status === 204 ? undefined as T : await response.json() as T;
}

export async function getSession(): Promise<Session | null> {
  const response = await fetch("/api/auth/me", { credentials: "same-origin" });
  if (response.status === 401) return null;
  if (!response.ok) throw new Error("No se pudo comprobar la sesión.");
  return response.json() as Promise<Session>;
}

export function login(email: string, password: string): Promise<Session> {
  return request("/api/auth/login", "POST", { email, password });
}

export function logout(): Promise<void> {
  return request("/api/auth/logout", "POST");
}

export function activate(token: string, password: string): Promise<void> {
  return request("/api/auth/activate", "POST", { token, password });
}

export async function listUsers(): Promise<UserSummary[]> {
  const response = await fetch("/api/users", { credentials: "same-origin" });
  if (!response.ok) throw new Error("No se pudieron cargar los usuarios.");
  return response.json() as Promise<UserSummary[]>;
}

export function createUser(name: string, email: string, role: string): Promise<CreatedUser> {
  return request("/api/users", "POST", { name, email, role });
}

export function assignRole(id: number, role: string): Promise<void> {
  return request(`/api/users/${id}/role`, "PUT", { role });
}

export function renewActivation(id: number): Promise<{ activationToken: string }> {
  return request(`/api/users/${id}/activation`, "POST");
}
