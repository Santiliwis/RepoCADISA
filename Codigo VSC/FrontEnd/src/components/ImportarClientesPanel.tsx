import { useState, type ChangeEvent } from "react";
import * as XLSX from "xlsx"; // <-- ESTA IMPORTACIÓN ES VITAL
import {
  descargarPlantillaClientes,
  descargarReporteErroresExcel,
  importarClientesExcel,
  validarImportacionClientes,
  type EstadoFilaImportacion,
  type ResultadoImportacionClientes,
} from "../api/administracionApi";
import { fechaInstanteLegible } from "../utils/formato";

const ETIQUETA_ESTADO_FILA: Record<EstadoFilaImportacion, string> = {
  valida: "Válida",
  duplicada: "Duplicada",
  error: "Con error",
  advertencia: "Con advertencia",
};

const CLASE_ESTADO_FILA: Record<EstadoFilaImportacion, string> = {
  valida: "status-pill status-active",
  duplicada: "status-pill status-pending",
  error: "status-pill status-inactive",
  advertencia: "status-pill status-pending",
};

// RM-10-01: importación de clientes históricos desde Excel (.xlsx) con prevalidación y reporte.
export function ImportarClientesPanel() {
  const [archivo, setArchivo] = useState<File | null>(null);
  const [resultado, setResultado] = useState<ResultadoImportacionClientes | null>(null);
  const [procesando, setProcesando] = useState<"plantilla" | "validando" | "importando" | null>(null);
  const [errorGeneral, setErrorGeneral] = useState("");

  function seleccionarArchivo(evento: ChangeEvent<HTMLInputElement>) {
    const nuevo = evento.target.files?.[0] ?? null;
    setArchivo(nuevo);
    setResultado(null);
    setErrorGeneral("");
  }

  async function manejarDescargaPlantilla() {
    try {
      setProcesando("plantilla");
      setErrorGeneral("");
      await descargarPlantillaClientes();
    } catch (e) {
      setErrorGeneral(e instanceof Error ? e.message : "No se pudo descargar la plantilla.");
    } finally {
      setProcesando(null);
    }
  }

  // --- FUNCIÓN MÁGICA: Limpia el Excel antes de enviarlo al backend ---
  async function limpiarExcel(archivoOriginal: File): Promise<File> {
    return new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = (e) => {
        try {
          const dataBuffer = e.target?.result;
          const workbook = XLSX.read(dataBuffer, { type: 'array' });
          const worksheet = workbook.Sheets[workbook.SheetNames[0]];
          const rawData = XLSX.utils.sheet_to_json(worksheet, { raw: false }) as any[];

          const cleanedData = rawData.map((row) => {
            // 1. Arreglar Condición de Pago (Ignorar mayúsculas/minúsculas y acentos)
            if (row.CondicionPago) {
              const pagoStr = String(row.CondicionPago).trim().toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
              if (pagoStr === 'credito') {
                row.CondicionPago = 'Crédito';
              } else {
                row.CondicionPago = 'Contado'; // Por defecto, si escriben otra cosa, se pone Contado
              }
            }

            // 2. Arreglar Identificación (quitar espacios, letras, etc.)
            if (row.Identificacion) {
              row.Identificacion = String(row.Identificacion).replace(/[^0-9]/g, '');
            }
            return row;
          });

          const newWorksheet = XLSX.utils.json_to_sheet(cleanedData);
          const newWorkbook = XLSX.utils.book_new();
          XLSX.utils.book_append_sheet(newWorkbook, newWorksheet, "Clientes");
          const excelBuffer = XLSX.write(newWorkbook, { bookType: "xlsx", type: "array" });

          const fileToSend = new File([excelBuffer], archivoOriginal.name, {
            type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          });

          resolve(fileToSend);
        } catch (error) {
          reject(new Error("Error al procesar y limpiar el archivo Excel."));
        }
      };
      reader.onerror = () => reject(new Error("Error al leer el archivo."));
      reader.readAsArrayBuffer(archivoOriginal);
    });
  }

  async function manejarPrevalidacion() {
    if (!archivo) {
      setErrorGeneral("Seleccione primero un archivo Excel (.xlsx).");
      return;
    }

    try {
      setProcesando("validando");
      setErrorGeneral("");

      const archivoLimpio = await limpiarExcel(archivo);
      const datos = await validarImportacionClientes(archivoLimpio);
      setResultado(datos);
    } catch (e) {
      setErrorGeneral(e instanceof Error ? e.message : "No se pudo validar el archivo.");
    } finally {
      setProcesando(null);
    }
  }

  async function manejarImportacion() {
    if (!archivo) {
      setErrorGeneral("Seleccione primero un archivo Excel (.xlsx).");
      return;
    }

    try {
      setProcesando("importando");
      setErrorGeneral("");

      const archivoLimpio = await limpiarExcel(archivo);
      const { importado, resultado: datos } = await importarClientesExcel(archivoLimpio);
      setResultado(datos);
      if (!importado) {
        setErrorGeneral(datos.mensaje);
      }
    } catch (e) {
      setErrorGeneral(e instanceof Error ? e.message : "No se pudo ejecutar la importación.");
    } finally {
      setProcesando(null);
    }
  }

  const ocupado = procesando !== null;

  return (
    <section id="importar-clientes" className="client-panel importacion-panel">
      <div className="importacion-guia">
        <div>
          <h3>Plantilla autorizada de migración</h3>
          <p className="muted-copy">
            Descargue el archivo base, complete los expedientes históricos (persona física o jurídica)
            y valide el lote antes de aplicarlo. La prevalidación no modifica la base de datos.
          </p>
        </div>
        <button
          type="button"
          className="secondary-button"
          onClick={() => void manejarDescargaPlantilla()}
          disabled={ocupado}
        >
          {procesando === "plantilla" ? "Descargando..." : "Descargar plantilla Excel (.xlsx)"}
        </button>
      </div>

      {errorGeneral && (
        <div className="inline-error separado" role="alert">
          {errorGeneral}
        </div>
      )}

      <div className="importacion-carga">
        <div className="form-field importacion-campo-archivo">
          <label htmlFor="archivo-excel-clientes">Archivo Excel (.xlsx)</label>
          <input
            id="archivo-excel-clientes"
            type="file"
            accept=".xlsx,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            onChange={seleccionarArchivo}
            disabled={ocupado}
          />
          <small className="buscador-cliente-ayuda">
            Columnas requeridas: TipoCliente, Identificacion, Nombre, PrimerApellido, SegundoApellido,
            RazonSocial, Telefono, Correo, Provincia, Canton, Distrito, DireccionExacta y CondicionPago.
          </small>
        </div>

        <div className="search-actions importacion-acciones">
          <button
            type="button"
            className="secondary-button"
            onClick={() => void manejarPrevalidacion()}
            disabled={!archivo || ocupado}
          >
            {procesando === "validando" ? "Validando..." : "Validar archivo"}
          </button>
          <button
            type="button"
            className="primary-button"
            onClick={() => void manejarImportacion()}
            disabled={!archivo || ocupado || (resultado !== null && !resultado.puedeImportar && resultado.resumen !== null)}
          >
            {procesando === "importando"
              ? "Importando..."
              : resultado?.puedeImportar
                ? `Confirmar e importar (${resultado.filasValidas})`
                : "Importar clientes"}
          </button>
        </div>
      </div>

      {resultado && (
        <div className="importacion-resultados">
          {resultado.resumen ? (
            <div className="notice separado" role="status">
              <strong>{resultado.mensaje}</strong>
              <div className="importacion-resumen-meta">
                <span><strong>Administrador:</strong> {resultado.resumen.usuario}</span>
                <span><strong>Fecha:</strong> {fechaInstanteLegible(resultado.resumen.fecha)}</span>
                <span><strong>Total en archivo:</strong> {resultado.resumen.totalFilas}</span>
                <span><strong>Importadas:</strong> {resultado.resumen.importadas}</span>
                <span><strong>Duplicadas omitidas:</strong> {resultado.resumen.duplicadasOmitidas}</span>
              </div>
            </div>
          ) : resultado.tieneErroresCriticos ? (
            <div className="inline-error separado" role="alert">
              <strong>{resultado.mensaje}</strong>
              {resultado.columnasFaltantes.length > 0 && (
                <p className="importacion-detalle-alerta">
                  Columnas ausentes: {resultado.columnasFaltantes.join(", ")}.
                </p>
              )}
            </div>
          ) : (
            <div className="notice separado" role="status">
              <strong>{resultado.mensaje}</strong>
            </div>
          )}

          <div className="importacion-contadores" aria-label="Resumen de filas del lote">
            <div className="importacion-contador">
              <span>Total de filas</span>
              <strong>{resultado.totalFilas}</strong>
            </div>
            <div className="importacion-contador importacion-contador-valida">
              <span>Válidas</span>
              <strong>{resultado.filasValidas}</strong>
            </div>
            <div className="importacion-contador importacion-contador-duplicada">
              <span>Duplicadas</span>
              <strong>{resultado.filasDuplicadas}</strong>
            </div>
            <div className="importacion-contador importacion-contador-error">
              <span>Con error</span>
              <strong>{resultado.filasConError}</strong>
            </div>
          </div>

          {resultado.reporteErroresBase64 && (
            <div className="importacion-barra-reporte">
              <p className="muted-copy">
                Se encontraron observaciones por fila y campo. Puede descargar el detalle en Excel para corregir el archivo.
              </p>
              <button
                type="button"
                className="secondary-button"
                onClick={() =>
                  descargarReporteErroresExcel(
                    resultado.reporteErroresBase64!,
                    `reporte-${resultado.nombreArchivo.replace(/\.xlsx$/i, "")}.xlsx`,
                  )
                }
              >
                Descargar reporte por fila y campo (.xlsx)
              </button>
            </div>
          )}

          {resultado.errores.length > 0 && (
            <div className="importacion-bloque-tabla">
              <h4>Errores detectados por fila y campo ({resultado.errores.length})</h4>
              <div className="table-scroll">
                <table className="data-table">
                  <thead>
                    <tr>
                      <th>Fila</th>
                      <th>Campo</th>
                      <th>Valor indicado</th>
                      <th>Detalle del error</th>
                    </tr>
                  </thead>
                  <tbody>
                    {resultado.errores.map((err, idx) => (
                      <tr key={`${err.fila}-${err.campo}-${idx}`}>
                        <td>{err.fila}</td>
                        <td><strong>{err.campo}</strong></td>
                        <td>{err.valor || "—"}</td>
                        <td>{err.mensaje}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {resultado.filas.length > 0 && (
            <div className="importacion-bloque-tabla">
              <h4>Resultado de prevalidación por fila ({resultado.filas.length})</h4>
              <div className="table-scroll">
                <table className="data-table">
                  <thead>
                    <tr>
                      <th>Fila</th>
                      <th>Estado</th>
                      <th>Tipo</th>
                      <th>Identificación</th>
                      <th>Cliente</th>
                      <th>Contacto</th>
                      <th>Ubicación</th>
                      <th>Pago</th>
                      <th>Observación</th>
                    </tr>
                  </thead>
                  <tbody>
                    {resultado.filas.map((fila) => (
                      <tr key={fila.fila}>
                        <td>{fila.fila}</td>
                        <td>
                          <span className={CLASE_ESTADO_FILA[fila.estado]}>
                            {ETIQUETA_ESTADO_FILA[fila.estado]}
                          </span>
                        </td>
                        <td>{fila.tipoCliente || "—"}</td>
                        <td>{fila.identificacion || "—"}</td>
                        <td><strong>{fila.nombre || "—"}</strong></td>
                        <td>
                          <div>{fila.telefono || "—"}</div>
                          <small className="muted-copy">{fila.correo || "—"}</small>
                        </td>
                        <td>{fila.ubicacion || "—"}</td>
                        <td>{fila.condicionPago || "—"}</td>
                        <td>{fila.detalle}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </div>
      )}
    </section>
  );
}
