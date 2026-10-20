import type { SystemStatus } from "../types/systemStatus";

export async function getSystemStatus(
  signal?: AbortSignal
): Promise<SystemStatus> {
  const response = await fetch("/api/system/status", {
    headers: { Accept: "application/json" },
    signal,
  });

  if (!response.ok) {
    throw new Error(
      "No fue posible consultar el estado del sistema."
    );
  }

  return response.json() as Promise<SystemStatus>;
}