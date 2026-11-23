import { useState } from "react";
import { PageHeading } from "../components/PageHeading";
import { formatearColones } from "../utils/formato";

interface Indicador {
  codigo: string;
  nombre: string;
  valor: number;
  cantidadRegistros: number;
  tieneDesglose: boolean;
}

interface ReporteData {
  tipo: string;
  fechaInicio: string;
  fechaFin: string;
  generadoUtc: string;
  sinDatos: boolean;
  indicadores: Indicador[];
}

type RegistroDesglose = Record<string, string | number | boolean | null>;

interface DesgloseData {
  indicadorCodigo: string;
  total: number;
  registros: RegistroDesglose[];
}

export function ReportesPage() {
  const [tipo, setTipo] = useState("financiero");
  const [desde, setDesde] = useState("");
  const [hasta, setHasta] = useState("");
  const [datos, setDatos] = useState<ReporteData | null>(null);
  const [cargando, setCargando] = useState(false);

  const [errorValidacion, setErrorValidacion] = useState("");
  const [errorServidor, setErrorServidor] = useState("");

  const [modalAbierto, setModalAbierto] = useState(false);
  const [desglose, setDesglose] = useState<DesgloseData | null>(null);
  const [cargandoDesglose, setCargandoDesglose] = useState(false);

  const generarReporte = async () => {
    setErrorValidacion("");
    setErrorServidor("");
    setDatos(null);

    if (!desde || !hasta) {
      setErrorValidacion("Por favor, seleccione una fecha de inicio y una fecha de fin.");
      return;
    }

    // CORREGIDO: >= para que no permita el mismo día
    if (desde >= hasta) {
      setErrorValidacion("La fecha de inicio debe ser anterior a la fecha de fin. No se permite el mismo día.");
      return;
    }

    setCargando(true);
    try {
      const res = await fetch(`/api/reportes/${tipo}?desde=${desde}&hasta=${hasta}`, {
        credentials: "include"
      });
      if (!res.ok) throw new Error("Error en la petición");
      const data = await res.json();
      setDatos(data);
    } catch {
      setErrorServidor("Error al conectar con el servidor. Asegúrese de estar logueado y que el Backend esté corriendo.");
    } finally {
      setCargando(false);
    }
  };

  const abrirDesglose = async (codigo: string) => {
    setCargandoDesglose(true);
    setModalAbierto(true);
    setDesglose(null);
    try {
      const res = await fetch(`/api/reportes/${tipo}/desglose/${codigo}?desde=${desde}&hasta=${hasta}`, { credentials: "include" });
      const data = await res.json();
      setDesglose(data);
    } catch {
      setModalAbierto(false);
      setErrorServidor("Error al cargar el desglose.");
    } finally {
      setCargandoDesglose(false);
    }
  };

  return (
    <div className="content">
      <PageHeading
        etiqueta="REPORTES"
        titulo="Reportes"
        descripcion="Consulte los indicadores operativos y financieros del período seleccionado."
      />

      <section className="data-list" style={{ padding: "24px", marginBottom: "24px" }}>
        <div style={{ display: "flex", gap: "20px", alignItems: "flex-end", flexWrap: "wrap" }}>
          <div className="form-field" style={{ margin: 0, minWidth: "180px" }}>
            <label htmlFor="tipo-reporte">Tipo de reporte</label>
            <select id="tipo-reporte" value={tipo} onChange={(e) => setTipo(e.target.value)}>
              <option value="financiero">Financiero</option>
              <option value="operativo">Operativo</option>
            </select>
          </div>

          {/* SIN EL max */}
          <div className="form-field" style={{ margin: 0 }}>
            <label htmlFor="fecha-desde">Desde</label>
            <input id="fecha-desde" type="date" value={desde} onChange={(e) => setDesde(e.target.value)} />
          </div>

          {/* SIN EL min */}
          <div className="form-field" style={{ margin: 0 }}>
            <label htmlFor="fecha-hasta">Hasta</label>
            <input id="fecha-hasta" type="date" value={hasta} onChange={(e) => setHasta(e.target.value)} />
          </div>

          <button type="button" className="primary-button" onClick={generarReporte} disabled={cargando} style={{ height: "42px" }}>
            {cargando ? "Generando..." : "Generar reporte"}
          </button>
        </div>

        {errorValidacion && (
          <div className="inline-error separado" role="alert" style={{ marginTop: "20px" }}>
            {errorValidacion}
          </div>
        )}

        {errorServidor && (
          <div className="inline-error separado" role="alert" style={{ marginTop: "20px" }}>
            {errorServidor}
          </div>
        )}
      </section>

      {datos && (
        <section className="data-list">
          <p className="list-summary" role="status" style={{ marginBottom: "16px" }}>
            <strong>Filtros aplicados:</strong> {datos.tipo} · Desde: {datos.fechaInicio} · Hasta: {datos.fechaFin}
            <br />
            <small>Generado el: {new Date(datos.generadoUtc).toLocaleString()}</small>
          </p>

          {datos.sinDatos ? (
            <div className="list-empty-state">
              <h3>No hay datos para el período seleccionado</h3>
              <p>Intente con un rango de fechas diferente.</p>
            </div>
          ) : (
            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(280px, 1fr))", gap: "20px", paddingBottom: "24px" }}>
              {datos.indicadores.map((ind) => (
                <div key={ind.codigo} className="data-list-table" style={{ padding: "24px", display: "flex", flexDirection: "column", justifyContent: "space-between", border: "1px solid #e5e5e5", borderRadius: "8px", background: "#fff" }}>
                  <div>
                    <h4 style={{ margin: "0 0 16px 0", color: "#444", fontSize: "13px", textTransform: "uppercase", letterSpacing: "0.5px" }}>{ind.nombre}</h4>
                    <p style={{ fontSize: "32px", fontWeight: "bold", margin: "0 0 24px 0", color: "#2e7d32" }}>
                      {ind.codigo.startsWith("fin.") ? `${formatearColones(ind.valor)}` : ind.valor}
                    </p>
                  </div>
                  <button
                    type="button"
                    className="secondary-button"
                    onClick={() => void abrirDesglose(ind.codigo)}
                    style={{ width: "100%" }}
                  >
                    Ver Desglose
                  </button>
                </div>
              ))}
            </div>
          )}
        </section>
      )}

      {modalAbierto && (
        <div className="modal-backdrop" onClick={() => setModalAbierto(false)}>
          <div className="modal-panel" role="dialog" aria-modal="true" onClick={(e) => e.stopPropagation()} style={{ maxWidth: "800px", width: "100%" }}>
            <h3 id="titulo-desglose" style={{ marginTop: 0 }}>Detalle del Indicador</h3>

            {cargandoDesglose ? (
              <p className="data-loading">Cargando desglose...</p>
            ) : desglose && (
              <>
                <div className="order-detail-facts estado-cuenta-resumen" style={{ marginBottom: "20px" }}>
                  <div>
                    <span>Total de Registros</span>
                    <strong>{desglose.registros.length}</strong>
                  </div>
                  <div>
                    <span>Monto Total</span>
                    <strong>{desglose.indicadorCodigo.startsWith("fin.") ? formatearColones(desglose.total) : desglose.total}</strong>
                  </div>
                </div>

                <div className="data-list-scroll" style={{ maxHeight: "400px", overflowY: "auto" }}>
                  <table className="data-list-table">
                    <thead>
                      <tr>
                        {desglose.registros.length > 0 && Object.keys(desglose.registros[0]).map((key) => (
                          <th key={key}>{key}</th>
                        ))}
                      </tr>
                    </thead>
                    <tbody>
                      {desglose.registros.map((reg, i) => (
                        <tr key={i}>
                          {Object.entries(reg).map(([key, val], j) => (
                            <td key={j}>
                              {typeof val === "number" && key.toLowerCase().includes("monto")
                                ? formatearColones(val)
                                : String(val)}
                            </td>
                          ))}
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>

                <div className="modal-acciones" style={{ marginTop: "20px", display: "flex", justifyContent: "flex-end" }}>
                  <button type="button" className="primary-button" onClick={() => setModalAbierto(false)}>
                    Cerrar
                  </button>
                </div>
              </>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
