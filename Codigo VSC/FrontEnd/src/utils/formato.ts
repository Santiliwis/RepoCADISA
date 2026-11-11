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

// Instantes que la API guarda en UTC (facturas y pagos): se muestran en hora de Costa Rica.
const fechaCostaRica = new Intl.DateTimeFormat("es-CR", {
  dateStyle: "medium",
  timeZone: "America/Costa_Rica",
});

const isoCostaRica = new Intl.DateTimeFormat("en-CA", {
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
  timeZone: "America/Costa_Rica",
});

function instanteUtc(fecha: string): Date {
  return new Date(/(?:[zZ]|[+-]\d{2}:\d{2})$/.test(fecha) ? fecha : `${fecha}Z`);
}

export function fechaInstanteLegible(fecha: string | null): string {
  if (!fecha) return "—";
  const valor = instanteUtc(fecha);
  return Number.isNaN(valor.getTime()) ? fecha : fechaCostaRica.format(valor);
}

// Día en Costa Rica (AAAA-MM-DD) de un instante UTC de la API.
export function diaCostaRica(fecha: string): string {
  const valor = instanteUtc(fecha);
  return Number.isNaN(valor.getTime()) ? "" : isoCostaRica.format(valor);
}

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
