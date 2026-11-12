import { getCsrfToken } from "./authApi";

// RM-07-01, RM-08-01 y RM-08-02. La API solo atiende al Administrador y al rol Facturación.

export type EstadoFactura = "Pendiente" | "Abonada" | "Pagada" | "Anulada";

export const MEDIOS_PAGO = ["Efectivo", "Transferencia", "Tarjeta"] as const;
export type MedioPago = (typeof MEDIOS_PAGO)[number];

export type FacturaResumen = {
  facturaID: number;
  numeroFactura: string;
  clienteID: number;
  clienteNombre: string;
  fechaEmision: string;
  fechaVencimiento: string | null;
  total: number;
  abonado: number;
  saldoPendiente: number;
  estado: EstadoFactura;
};

export type PagoFactura = {
  fecha: string;
  medioPago: string;
  referencia: string;
  monto: number;
};

export type FacturaDetalle = {
  facturaID: number;
  numeroFactura: string;
  ordenCompletaID: number;
  numeroOrden: string;
  clienteID: number;
  clienteNombre: string;
  clienteIdentificacion: string;
  fechaEmision: string;
  fechaVencimiento: string | null;
  estado: EstadoFactura;
  subtotal: number;
  impuestos: number;
  total: number;
  saldoPendiente: number;
  abonado: number;
  pagos: PagoFactura[];
  detalles: {
    descripcion: string;
    cantidad: number;
    precioUnitario: number;
    subtotalLinea: number;
  }[];
};

export type MovimientoEstadoCuenta = {
  fecha: string;
  documento: string;
  tipo: "Factura" | "Pago";
  cargo: number;
  abono: number;
  saldoAcumulado: number;
};

export type EstadoCuenta = {
  clienteID: number;
  clienteNombre: string;
  saldoTotal: number;
  movimientos: MovimientoEstadoCuenta[];
};

export type OrdenPorFacturar = {
  ordenCompletaID: number;
  numeroOrden: string;
  clienteID: number;
  clienteNombre: string;
  fechaServicio: string | null;
  montoEstimado: number | null;
  estado: string;
};

export type RegistrarPagoRequest = {
  monto: number;
  medioPago: MedioPago;
  referencia: string;
  fecha: string;
};

export type RegistrarPagoResponse = {
  exitoso: boolean;
  mensaje: string;
  saldoRestante: number;
  estadoFactura: EstadoFactura;
};

// Resultado de generar: la factura nueva o, si la orden ya tenía una, la existente.
export type ResultadoGenerarFactura = {
  facturaId: number;
  numeroFactura: string;
  yaExistia: boolean;
  mensaje: string;
};

const BASE = "/api/facturacion";

async function leerRespuesta<T>(respuesta: Response, mensajePorDefecto: string): Promise<T> {
  const datos: unknown = await respuesta.json().catch(() => null);

  if (!respuesta.ok) {
    const problema = datos as { mensaje?: string } | null;
    if (problema?.mensaje) throw new Error(problema.mensaje);
    // Un 404 sin mensaje es una ruta que la API no conoce: sigue corriendo una versión anterior.
    if (respuesta.status === 404) {
      throw new Error("La API no está actualizada. Reiníciela después de actualizar el código.");
    }
    throw new Error(mensajePorDefecto);
  }

  return datos as T;
}

async function enviar(url: string, cuerpo?: unknown): Promise<Response> {
  const token = await getCsrfToken();
  return fetch(url, {
    method: "POST",
    credentials: "same-origin",
    headers: { "Content-Type": "application/json", "X-CSRF-TOKEN": token },
    body: cuerpo === undefined ? undefined : JSON.stringify(cuerpo),
  });
}

export async function obtenerFacturas(estado?: EstadoFactura | ""): Promise<FacturaResumen[]> {
  const consulta = estado ? `?estado=${encodeURIComponent(estado)}` : "";
  const respuesta = await fetch(`${BASE}/facturas${consulta}`, { credentials: "same-origin" });
  return leerRespuesta(respuesta, "No se pudieron cargar las facturas.");
}

export async function obtenerFactura(facturaId: number): Promise<FacturaDetalle> {
  const respuesta = await fetch(`${BASE}/facturas/${facturaId}`, { credentials: "same-origin" });
  return leerRespuesta(respuesta, "No se pudo cargar la factura.");
}

export async function obtenerEstadoCuenta(clienteId: number): Promise<EstadoCuenta> {
  const respuesta = await fetch(`${BASE}/estado-cuenta/${clienteId}`, { credentials: "same-origin" });
  return leerRespuesta(respuesta, "No se encontró el estado de cuenta de este cliente.");
}

export async function obtenerOrdenesPorFacturar(): Promise<OrdenPorFacturar[]> {
  const respuesta = await fetch(`${BASE}/ordenes-por-facturar`, { credentials: "same-origin" });
  return leerRespuesta(respuesta, "No se pudieron cargar las órdenes por facturar.");
}

export async function generarFactura(ordenCompletaId: number): Promise<ResultadoGenerarFactura> {
  const respuesta = await enviar(`${BASE}/ordenes/${ordenCompletaId}/factura`);

  if (respuesta.status === 409) {
    const existente = (await respuesta.json()) as { facturaId: number; numeroFactura: string; mensaje: string };
    return { ...existente, yaExistia: true };
  }

  const creada = await leerRespuesta<{ facturaId: number; numeroFactura: string; mensaje: string }>(
    respuesta,
    "No se pudo generar la factura.",
  );
  return { ...creada, yaExistia: false };
}

export async function registrarPago(facturaId: number, pago: RegistrarPagoRequest): Promise<RegistrarPagoResponse> {
  const respuesta = await enviar(`${BASE}/facturas/${facturaId}/pagos`, pago);
  return leerRespuesta(respuesta, "No se pudo registrar el pago.");
}

export async function descargarPdfFactura(facturaId: number, numeroFactura: string): Promise<void> {
  const respuesta = await fetch(`${BASE}/facturas/${facturaId}/pdf`, { credentials: "same-origin" });

  if (!respuesta.ok) {
    const datos = (await respuesta.json().catch(() => null)) as { mensaje?: string; title?: string } | null;
    throw new Error(datos?.mensaje ?? datos?.title ?? "No se pudo generar el PDF de la factura.");
  }

  const url = URL.createObjectURL(await respuesta.blob());
  const enlace = document.createElement("a");
  enlace.href = url;
  enlace.download = `factura-${numeroFactura}.pdf`;
  document.body.appendChild(enlace);
  enlace.click();
  enlace.remove();
  URL.revokeObjectURL(url);
}
