export const MINUTOS_EXTRA_ENTRE_SERVICIOS = 15;

const duracionRegex = /(\d+(?:[.,]\d+)?)\s*(minutos?|mins?|m|horas?|hrs?|h)\b/gi;

export function parsearMinutos(tiempoEstimado: string | null | undefined): number | null {
  if (!tiempoEstimado) {
    return null;
  }

  let minutos = 0;
  let encontrado = false;
  for (const coincidencia of tiempoEstimado.matchAll(duracionRegex)) {
    const valor = Number(coincidencia[1].replace(",", "."));
    if (!Number.isFinite(valor) || valor <= 0) {
      return null;
    }
    minutos += coincidencia[2].toLowerCase().startsWith("h") ? valor * 60 : valor;
    encontrado = true;
  }

  return encontrado ? minutos : null;
}

export type ServicioConDuracion = {
  tiempoEstimado: string | null | undefined;
  cantidad: number;
};

// Suma tiempo x cantidad de cada servicio y 15 minutos entre un servicio y el siguiente.
export function calcularHoraFinEstimada(
  horaInicio: string | null | undefined,
  servicios: ServicioConDuracion[]
): string | null {
  const partes = horaInicio?.match(/^(\d{1,2}):(\d{2})/);
  if (!partes || servicios.length === 0) {
    return null;
  }

  let minutos = MINUTOS_EXTRA_ENTRE_SERVICIOS * (servicios.length - 1);
  for (const servicio of servicios) {
    const minutosServicio = parsearMinutos(servicio.tiempoEstimado);
    if (minutosServicio === null || !(servicio.cantidad > 0)) {
      return null;
    }
    minutos += minutosServicio * servicio.cantidad;
  }

  const total = (Number(partes[1]) * 60 + Number(partes[2]) + Math.ceil(minutos)) % 1440;
  const horas = String(Math.floor(total / 60)).padStart(2, "0");
  const mins = String(total % 60).padStart(2, "0");
  return `${horas}:${mins}`;
}
