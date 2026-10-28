// Formatos comunes de la interfaz (montos en colones y fechas de servicio).

const colones = new Intl.NumberFormat("es-CR", {
  style: "currency",
  currency: "CRC",
});

// La API envía la fecha y hora local del servicio con desfase cero; formatear en
// UTC evita que el navegador la corra seis horas.
const fechaCorta = new Intl.DateTimeFormat("es-CR", {
  dateStyle: "medium",
  timeZone: "UTC",
});

const fechaConHora = new Intl.DateTimeFormat("es-CR", {
  dateStyle: "medium",
  timeStyle: "short",
  timeZone: "UTC",
});

export function formatearColones(valor: number): string {
  return colones.format(valor);
}

export function dineroLegible(valor: number | null): string {
  return valor === null ? "No disponible" : formatearColones(valor);
}

export function fechaLegible(fecha: string | null): string {
  if (!fecha) return "Fecha no registrada";
  const valor = new Date(fecha);
  return Number.isNaN(valor.getTime()) ? fecha : fechaCorta.format(valor);
}

export function fechaHoraServicio(fecha: string): string {
  const valor = new Date(fecha);
  return Number.isNaN(valor.getTime()) ? fecha : fechaConHora.format(valor);
}
