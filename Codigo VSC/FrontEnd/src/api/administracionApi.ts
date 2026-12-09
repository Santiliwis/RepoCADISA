import { getCsrfToken } from "./authApi";

// EP-10 Administración y mantenimiento de datos (solo Administrador).

export type TipoRegistro = "usuario" | "cliente" | "tecnico";

export type EstadoFilaImportacion = "valida" | "duplicada" | "error" | "advertencia";

export type ErrorCampoImportacion = {
  fila: number;
  campo: string;
  valor: string;
  mensaje: string;
};

export type FilaImportacionCliente = {
  fila: number;
  estado: EstadoFilaImportacion;
  tipoCliente: string;
  identificacion: string;
  nombre: string;
  telefono: string;
  correo: string;
  ubicacion: string;
  condicionPago: string;
  detalle: string;
};

export type ResumenImportacionClientes = {
  usuario: string;
  fecha: string;
  totalFilas: number;
  importadas: number;
  duplicadasOmitidas: number;
  conError: number;
};

export type ResultadoImportacionClientes = {
  nombreArchivo: string;
  totalFilas: number;
  filasValidas: number;
  filasDuplicadas: number;
  filasConError: number;
  columnasFaltantes: string[];
  tieneErroresCriticos: boolean;
  puedeImportar: boolean;
  mensaje: string;
  filas: FilaImportacionCliente[];
  errores: ErrorCampoImportacion[];
  reporteErroresBase64: string | null;
  resumen?: ResumenImportacionClientes | null;
};

export type RegistroBitacoraAuditoria = {
  bitacoraId: number;
  fechaUtc: string;
  actorUsuarioId: number | null;
  usuario: string;
  usuarioAfectadoId: number | null;
  correoIntentado: string | null;
  categoria: string;
  entidad: string;
  operacion: string;
  valoresRelevantes: string;
};

export type BitacoraAuditoriaResponse = {
  registros: RegistroBitacoraAuditoria[];
  categoriasDisponibles: string[];
  totalMostrado: number;
};

export type FiltroBitacoraAuditoria = {
  categoria?: string;
  evento?: string;
  busqueda?: string;
  limite?: number;
};

async function leerRespuesta<T>(respuesta: Response, mensajePorDefecto: string): Promise<T> {
  const datos: unknown = await respuesta.json().catch(() => null);
  if (!respuesta.ok) {
    const problema = datos as { mensaje?: string; title?: string } | null;
    throw new Error(problema?.mensaje ?? problema?.title ?? mensajePorDefecto);
  }
  return datos as T;
}

// RM-10-02: activar o desactivar un usuario, cliente o técnico. Desactivar exige motivo.
export async function cambiarEstadoRegistro(
  tipo: TipoRegistro,
  id: number,
  activo: boolean,
  motivo: string,
): Promise<string> {
  const token = await getCsrfToken();
  const respuesta = await fetch(`/api/administracion/registros/${tipo}/${id}/estado`, {
    method: "PUT",
    credentials: "same-origin",
    headers: { "Content-Type": "application/json", "X-CSRF-TOKEN": token },
    body: JSON.stringify({ activo, motivo: motivo.trim() || null }),
  });
  const datos = await leerRespuesta<{ mensaje: string }>(respuesta, "No se pudo cambiar el estado.");
  return datos.mensaje;
}

// RM-10-01: descarga la plantilla Excel autorizada para importar clientes históricos.
export async function descargarPlantillaClientes(): Promise<void> {
  const respuesta = await fetch("/api/administracion/importaciones/clientes/plantilla", {
    method: "GET",
    credentials: "same-origin",
  });

  if (!respuesta.ok) {
    throw new Error("No se pudo descargar la plantilla de importación.");
  }

  const blob = await respuesta.blob();
  guardarBlob(blob, "plantilla-clientes-cadisa.xlsx");
}

// RM-10-01 (escenario 1): prevalida el archivo Excel sin modificar la base de datos.
export async function validarImportacionClientes(
  archivo: File,
): Promise<ResultadoImportacionClientes> {
  const token = await getCsrfToken();
  const form = new FormData();
  form.append("archivo", archivo);

  const respuesta = await fetch("/api/administracion/importaciones/clientes/validar", {
    method: "POST",
    credentials: "same-origin",
    headers: { "X-CSRF-TOKEN": token },
    body: form,
  });

  return leerRespuesta<ResultadoImportacionClientes>(
    respuesta,
    "No se pudo validar el archivo Excel.",
  );
}

// RM-10-01 (escenarios 2 y 3): ejecuta la importación transaccional o devuelve el reporte de errores.
export async function importarClientesExcel(
  archivo: File,
): Promise<{ importado: boolean; resultado: ResultadoImportacionClientes }> {
  const token = await getCsrfToken();
  const form = new FormData();
  form.append("archivo", archivo);

  const respuesta = await fetch("/api/administracion/importaciones/clientes/importar", {
    method: "POST",
    credentials: "same-origin",
    headers: { "X-CSRF-TOKEN": token },
    body: form,
  });

  const datos: unknown = await respuesta.json().catch(() => null);
  if (respuesta.status === 422 && datos && typeof datos === "object" && "errores" in datos) {
    return { importado: false, resultado: datos as ResultadoImportacionClientes };
  }

  if (!respuesta.ok) {
    const problema = datos as { mensaje?: string; title?: string } | null;
    throw new Error(problema?.mensaje ?? problema?.title ?? "No se pudo importar el archivo Excel.");
  }

  return { importado: true, resultado: datos as ResultadoImportacionClientes };
}

export function descargarReporteErroresExcel(base64: string, nombreBase = "reporte-errores-importacion.xlsx"): void {
  const binario = atob(base64);
  const bytes = new Uint8Array(binario.length);
  for (let i = 0; i < binario.length; i++) {
    bytes[i] = binario.charCodeAt(i);
  }
  const blob = new Blob([bytes], {
    type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
  });
  guardarBlob(blob, nombreBase);
}

// RQNF-013: consulta de la bitácora de auditoría de acciones críticas.
export async function consultarBitacoraAuditoria(
  filtro: FiltroBitacoraAuditoria = {},
): Promise<BitacoraAuditoriaResponse> {
  const params = new URLSearchParams();
  if (filtro.categoria?.trim()) params.set("categoria", filtro.categoria.trim());
  if (filtro.evento?.trim()) params.set("evento", filtro.evento.trim());
  if (filtro.busqueda?.trim()) params.set("busqueda", filtro.busqueda.trim());
  if (filtro.limite) params.set("limite", String(filtro.limite));

  const query = params.toString();
  const url = query
    ? `/api/administracion/bitacora?${query}`
    : "/api/administracion/bitacora";

  const respuesta = await fetch(url, {
    method: "GET",
    credentials: "same-origin",
  });

  return leerRespuesta<BitacoraAuditoriaResponse>(
    respuesta,
    "No se pudo consultar la bitácora de auditoría.",
  );
}

function guardarBlob(blob: Blob, nombreArchivo: string): void {
  const url = URL.createObjectURL(blob);
  const enlace = document.createElement("a");
  enlace.href = url;
  enlace.download = nombreArchivo;
  document.body.appendChild(enlace);
  enlace.click();
  enlace.remove();
  URL.revokeObjectURL(url);
}
