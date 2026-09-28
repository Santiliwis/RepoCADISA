import { getCsrfToken } from "./authApi";

export type cambiarContraseñaRequest = {
  ContraseñaActual: string;
  ContraseñaNueva: string;
};

export type cambiarContraseñaResponse = {
  mensaje: string;
  criteriosIncumplidos?: string[];
};

export async function cambiarContraseña(
  solicitud: cambiarContraseñaRequest,
): Promise<cambiarContraseñaResponse> {
  const token = await getCsrfToken();
  const response = await fetch("/api/usuarios/cambiar-contraseña", {
    method: "PUT",
    credentials: "same-origin",
    headers: { "Content-Type": "application/json", "X-CSRF-TOKEN": token },
    body: JSON.stringify(solicitud),
  });
  const datos = await response.json().catch(() => null) as cambiarContraseñaResponse | null;
  if (!response.ok) {
    throw new Error(datos?.mensaje ?? "No fue posible cambiar la contraseña.");
  }
  return datos ?? { mensaje: "Contraseña actualizada." };
}
