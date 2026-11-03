
export function fechaAgenda(fecha: string | null): string {
  if (!fecha) return "Sin fecha asignada";

  const parte = fecha.slice(0, 10);
  const componentes = parte.split("-").map(Number);

  if (
    componentes.length !== 3 ||
    componentes.some((valor) => !Number.isFinite(valor))
  ) {
    return parte;
  }

  const [anio, mes, dia] = componentes;
  const fechaLocal = new Date(anio, mes - 1, dia, 12);

  return new Intl.DateTimeFormat("es-CR", {
    day: "numeric",
    month: "long",
    year: "numeric",
  }).format(fechaLocal);
}

export function horaAgenda(hora: string | null): string {
  return hora ? hora.slice(0, 5) : "Sin hora asignada";
}

export function enlaceTelefono(
  telefono: string | null | undefined
): string | null {
  if (!telefono?.trim()) return null;

  const numero = telefono.replace(/[^+\d]/g, "");

  return /^\+?\d{7,15}$/.test(numero)
    ? `tel:${numero}`
    : null;
}
