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
  // Otros listados (servicios, clientes, usuarios, empleados y facturas) usan los mismos colores.
  activo: "finalizada",
  inactivo: "otro",
  bloqueado: "cancelada",
  pagada: "finalizada",
  abonada: "asignada",
  vencida: "cancelada",
};

export function esEstadoCerrado(estado: string): boolean {
  return ESTADOS_CERRADOS.some((cerrado) => cerrado.toLocaleLowerCase("es") === estado.trim().toLocaleLowerCase("es"));
}

// Clase CSS del color de cada estado; un estado desconocido usa el tono neutro.
export function claseEstado(estado: string | null | undefined): string {
  const tono = TONOS[(estado ?? "").trim().toLocaleLowerCase("es")] ?? "otro";
  return `status-pill estado-${tono}`;
}

export const claseEstadoOrden = claseEstado;
