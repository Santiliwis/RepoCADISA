// Mismos estados cerrados que la API (EstadosOrden.Finales en el backend).
export const ESTADOS_CERRADOS = ["Finalizada", "Terminada", "Completada", "Cancelada", "Anulada"];

const TONOS: Record<string, string> = {
  pendiente: "pendiente",
  asignada: "asignada",
  "en progreso": "en-progreso",
  "en proceso": "en-progreso",
  reprogramada: "reprogramada",
  finalizada: "finalizada",
  terminada: "finalizada",
  completada: "finalizada",
  cancelada: "cancelada",
  anulada: "cancelada",
};

export function esEstadoCerrado(estado: string): boolean {
  return ESTADOS_CERRADOS.some((cerrado) => cerrado.toLocaleLowerCase("es") === estado.trim().toLocaleLowerCase("es"));
}

// Clase CSS del color de cada estado; un estado desconocido usa el tono neutro.
export function claseEstadoOrden(estado: string): string {
  const tono = TONOS[estado.trim().toLocaleLowerCase("es")] ?? "otro";
  return `order-state-pill estado-${tono}`;
}
