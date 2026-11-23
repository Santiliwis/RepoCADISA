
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

type RegistroDesglose = Record<
  string,
  string | number | boolean | null
>;

interface DesgloseData {
  indicadorCodigo: string;
  total: number;
  registros: RegistroDesglose[];
}

export function ReportesPage() {
  const [tipo, setTipo] = useState("financiero");
  const [desde, setDesde] = useState("");
  const [hasta, setHasta] = useState("");

  const [datos, setDatos] =
    useState<ReporteData | null>(null);

  const [cargando, setCargando] = useState(false);

  const [exportando, setExportando] =
    useState<"pdf" | "excel" | null>(null);

  const [errorValidacion, setErrorValidacion] =
    useState("");

  const [errorServidor, setErrorServidor] =
    useState("");

  const [modalAbierto, setModalAbierto] =
    useState(false);

  const [desglose, setDesglose] =
    useState<DesgloseData | null>(null);

  const [cargandoDesglose, setCargandoDesglose] =
    useState(false);

  // ==============================================
  // GENERAR REPORTE
  // ==============================================

  const generarReporte = async () => {
    setErrorValidacion("");
    setErrorServidor("");
    setDatos(null);

    if (!desde || !hasta) {
      setErrorValidacion(
        "Por favor, seleccione una fecha de inicio y una fecha de fin."
      );
      return;
    }

    if (desde > hasta) {
      setErrorValidacion(
        "La fecha de inicio no puede ser mayor que la fecha de fin."
      );
      return;
    }

    const dias =
      (Date.parse(hasta) - Date.parse(desde)) /
      86400000;

    if (dias > 366) {
      setErrorValidacion(
        "El rango máximo permitido es de un año."
      );
      return;
    }

    setCargando(true);

    try {
      const url =
        `/api/reportes/${tipo}` +
        `?desde=${desde}&hasta=${hasta}`;

      const res = await fetch(url, {
        credentials: "include",
      });

      if (!res.ok) {
        throw new Error(
          "No se pudo generar el reporte."
        );
      }

      const data: ReporteData = await res.json();

      setDatos(data);
    } catch {
      setErrorServidor(
        "Error al conectar con el servidor. " +
        "Verifique su sesión y que el backend esté funcionando."
      );
    } finally {
      setCargando(false);
    }
  };

  // ==============================================
  // RM-09-02: EXPORTAR PDF Y EXCEL
  // ==============================================

  const descargarReporte = async (
    formato: "pdf" | "excel"
  ) => {
    if (!datos || exportando) return;

    setErrorServidor("");
    setExportando(formato);

    try {
      // Se utilizan los filtros del reporte
      // generado, no los que el usuario haya
      // modificado posteriormente.
      const url =
        `/api/reportes/${datos.tipo}` +
        `/exportar/${formato}` +
        `?desde=${datos.fechaInicio}` +
        `&hasta=${datos.fechaFin}`;

      const respuesta = await fetch(url, {
        credentials: "include",
      });

      if (!respuesta.ok) {
        if (respuesta.status === 401) {
          throw new Error(
            "Su sesión ha expirado. Inicie sesión nuevamente."
          );
        }

        if (respuesta.status === 403) {
          throw new Error(
            "No tiene permisos para exportar este reporte."
          );
        }

        throw new Error(
          "No se pudo exportar el reporte. " +
          "Compruebe la conexión y vuelva a intentarlo."
        );
      }

      const archivo = await respuesta.blob();

      const enlace = document.createElement("a");
      const urlArchivo = URL.createObjectURL(archivo);

      const extension =
        formato === "pdf" ? "pdf" : "xlsx";

      enlace.href = urlArchivo;

      enlace.download =
        `cadisa-reporte-${datos.tipo}-` +
        `${datos.fechaInicio}-` +
        `${datos.fechaFin}.${extension}`;

      document.body.appendChild(enlace);
      enlace.click();
      enlace.remove();

      window.setTimeout(() => {
        URL.revokeObjectURL(urlArchivo);
      }, 1000);
    } catch (error) {
      setErrorServidor(
        error instanceof Error
          ? error.message
          : "No se pudo exportar el reporte."
      );
    } finally {
      setExportando(null);
    }
  };

  // ==============================================
  // DESGLOSE DEL INDICADOR
  // ==============================================

  const abrirDesglose = async (codigo: string) => {
    setCargandoDesglose(true);
    setModalAbierto(true);
    setDesglose(null);

    try {
      const tipoReporte = datos?.tipo ?? tipo;
      const fechaDesde = datos?.fechaInicio ?? desde;
      const fechaHasta = datos?.fechaFin ?? hasta;

      const url =
        `/api/reportes/${tipoReporte}` +
        `/desglose/${codigo}` +
        `?desde=${fechaDesde}` +
        `&hasta=${fechaHasta}`;

      const res = await fetch(url, {
        credentials: "include",
      });

      if (!res.ok) {
        throw new Error(
          "No se pudo obtener el desglose."
        );
      }

      const data: DesgloseData = await res.json();

      setDesglose(data);
    } catch {
      setModalAbierto(false);
      setErrorServidor(
        "Error al cargar el desglose."
      );
    } finally {
      setCargandoDesglose(false);
    }
  };

  // ==============================================
  // INTERFAZ DE REPORTES
  // ==============================================

  return (
    <div className="content">
      <PageHeading
        etiqueta="REPORTES"
        titulo="Reportes"
        descripcion="Consulte los indicadores operativos y financieros del período seleccionado."
      />

      <section
        className="data-list"
        style={{
          padding: "24px",
          marginBottom: "24px",
        }}
      >
        <div
          style={{
            display: "flex",
            gap: "20px",
            alignItems: "flex-end",
            flexWrap: "wrap",
          }}
        >
          <div
            className="form-field"
            style={{
              margin: 0,
              minWidth: "180px",
            }}
          >
            <label htmlFor="tipo-reporte">
              Tipo de reporte
            </label>

            <select
              id="tipo-reporte"
              value={tipo}
              onChange={(e) =>
                setTipo(e.target.value)
              }
            >
              <option value="financiero">
                Financiero
              </option>

              <option value="operativo">
                Operativo
              </option>
            </select>
          </div>

          <div
            className="form-field"
            style={{ margin: 0 }}
          >
            <label htmlFor="fecha-desde">
              Desde
            </label>

            <input
              id="fecha-desde"
              type="date"
              value={desde}
              onChange={(e) =>
                setDesde(e.target.value)
              }
            />
          </div>

          <div
            className="form-field"
            style={{ margin: 0 }}
          >
            <label htmlFor="fecha-hasta">
              Hasta
            </label>

            <input
              id="fecha-hasta"
              type="date"
              value={hasta}
              onChange={(e) =>
                setHasta(e.target.value)
              }
            />
          </div>

          <button
            type="button"
            className="primary-button"
            onClick={generarReporte}
            disabled={cargando}
            style={{ height: "42px" }}
          >
            {cargando
              ? "Generando..."
              : "Generar reporte"}
          </button>
        </div>

        {errorValidacion && (
          <div
            className="inline-error separado"
            role="alert"
            style={{ marginTop: "20px" }}
          >
            {errorValidacion}
          </div>
        )}

        {errorServidor && (
          <div
            className="inline-error separado"
            role="alert"
            style={{ marginTop: "20px" }}
          >
            {errorServidor}
          </div>
        )}
      </section>

      {/* RESULTADO DEL REPORTE */}

      {datos && (
        <section className="data-list">
          <div
            style={{
              display: "flex",
              justifyContent: "space-between",
              alignItems: "center",
              gap: "12px",
              flexWrap: "wrap",
              marginBottom: "16px",
            }}
          >
            <p
              className="list-summary"
              role="status"
              style={{ margin: 0 }}
            >
              <strong>
                Filtros aplicados:
              </strong>{" "}
              {datos.tipo} · Desde:{" "}
              {datos.fechaInicio} · Hasta:{" "}
              {datos.fechaFin}

              <br />

              <small>
                Generado el:{" "}
                {new Date(
                  datos.generadoUtc
                ).toLocaleString()}
              </small>
            </p>

            {/* BOTONES RM-09-02 */}

            <div
              style={{
                display: "flex",
                gap: "10px",
                flexWrap: "wrap",
              }}
            >
              <button
                type="button"
                className="secondary-button"
                disabled={exportando !== null}
                onClick={() =>
                  void descargarReporte("pdf")
                }
              >
                {exportando === "pdf"
                  ? "Exportando PDF..."
                  : "Exportar PDF"}
              </button>

              <button
                type="button"
                className="secondary-button"
                disabled={exportando !== null}
                onClick={() =>
                  void descargarReporte("excel")
                }
              >
                {exportando === "excel"
                  ? "Exportando Excel..."
                  : "Exportar Excel"}
              </button>
            </div>
          </div>

          {datos.sinDatos ? (
            <div className="list-empty-state">
              <h3>
                No hay datos para el período seleccionado
              </h3>

              <p>
                Intente con un rango de fechas diferente.
              </p>
            </div>
          ) : (
            <div
              style={{
                display: "grid",
                gridTemplateColumns:
                  "repeat(auto-fill, minmax(280px, 1fr))",
                gap: "20px",
                paddingBottom: "24px",
              }}
            >
              {datos.indicadores.map((ind) => (
                <div
                  key={ind.codigo}
                  className="data-list-table"
                  style={{
                    padding: "24px",
                    display: "flex",
                    flexDirection: "column",
                    justifyContent:
                      "space-between",
                    border:
                      "1px solid #e5e5e5",
                    borderRadius: "8px",
                    background: "#fff",
                  }}
                >
                  <div>
                    <h4
                      style={{
                        margin:
                          "0 0 16px 0",
                        color: "#444",
                        fontSize: "13px",
                        textTransform:
                          "uppercase",
                        letterSpacing:
                          "0.5px",
                      }}
                    >
                      {ind.nombre}
                    </h4>

                    <p
                      style={{
                        fontSize: "32px",
                        fontWeight: "bold",
                        margin:
                          "0 0 24px 0",
                        color: "#2e7d32",
                      }}
                    >
                      {ind.codigo.startsWith("fin.")
                        ? formatearColones(ind.valor)
                        : ind.valor}
                    </p>
                  </div>

                  <button
                    type="button"
                    className="secondary-button"
                    onClick={() =>
                      void abrirDesglose(
                        ind.codigo
                      )
                    }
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

      {/* MODAL DE DESGLOSE */}

      {modalAbierto && (
        <div
          className="modal-backdrop"
          onClick={() =>
            setModalAbierto(false)
          }
        >
          <div
            className="modal-panel"
            role="dialog"
            aria-modal="true"
            aria-labelledby="titulo-desglose"
            onClick={(e) =>
              e.stopPropagation()
            }
            style={{
              maxWidth: "800px",
              width: "100%",
            }}
          >
            <h3
              id="titulo-desglose"
              style={{ marginTop: 0 }}
            >
              Detalle del Indicador
            </h3>

            {cargandoDesglose ? (
              <p className="data-loading">
                Cargando desglose...
              </p>
            ) : (
              desglose && (
                <>
                  <div
                    className="order-detail-facts estado-cuenta-resumen"
                    style={{
                      marginBottom: "20px",
                    }}
                  >
                    <div>
                      <span>
                        Total de Registros
                      </span>

                      <strong>
                        {desglose.registros.length}
                      </strong>
                    </div>

                    <div>
                      <span>
                        Total
                      </span>

                      <strong>
                        {desglose.indicadorCodigo.startsWith(
                          "fin."
                        )
                          ? formatearColones(
                              desglose.total
                            )
                          : desglose.total}
                      </strong>
                    </div>
                  </div>

                  <div
                    className="data-list-scroll"
                    style={{
                      maxHeight: "400px",
                      overflowY: "auto",
                    }}
                  >
                    <table className="data-list-table">
                      <thead>
                        <tr>
                          {desglose.registros.length >
                            0 &&
                            Object.keys(
                              desglose.registros[0]
                            ).map((key) => (
                              <th key={key}>
                                {key}
                              </th>
                            ))}
                        </tr>
                      </thead>

                      <tbody>
                        {desglose.registros.map(
                          (reg, i) => (
                            <tr key={i}>
                              {Object.entries(reg).map(
                                ([key, val], j) => (
                                  <td key={j}>
                                    {typeof val ===
                                      "number" &&
                                    key
                                      .toLowerCase()
                                      .includes("monto")
                                      ? formatearColones(
                                          val
                                        )
                                      : String(val)}
                                  </td>
                                )
                              )}
                            </tr>
                          )
                        )}
                      </tbody>
                    </table>
                  </div>

                  <div
                    className="modal-acciones"
                    style={{
                      marginTop: "20px",
                      display: "flex",
                      justifyContent:
                        "flex-end",
                    }}
                  >
                    <button
                      type="button"
                      className="primary-button"
                      onClick={() =>
                        setModalAbierto(false)
                      }
                    >
                      Cerrar
                    </button>
                  </div>
                </>
              )
            )}
          </div>
        </div>
      )}
    </div>
  );
}
