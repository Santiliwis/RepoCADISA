import { useEffect, useState } from "react";

import { MOSTRAR_HORA_FIN_ESTIMADA } from "../utils/funcionalidades";

import {
  obtenerDetalleSeguimientoOrden,
  obtenerOrdenesServicio,
  type DetalleSeguimientoOrdenServicio,
  type OrdenServicioResumen,
} from "../api/ordenesApi";

type Props = {
  puedeGestionar: boolean;
  esTecnico: boolean;
  onCrear: () => void;
  onModificar: (numeroOrden: string) => void;
};

function fechaLegible(fecha: string | null): string {
  if (!fecha) return "Fecha no registrada";
  const valor = new Date(fecha);
  if (Number.isNaN(valor.getTime())) return fecha;

  return new Intl.DateTimeFormat("es-CR", {
    dateStyle: "medium",
    timeZone: "UTC",
  }).format(valor);
}

function dineroLegible(valor: number | null): string {
  if (valor === null) return "No disponible";
  return new Intl.NumberFormat("es-CR", {
    style: "currency",
    currency: "CRC",
  }).format(valor);
}

export function ListadoOrdenesPanel({
  puedeGestionar,
  esTecnico,
  onCrear,
  onModificar,
}: Props) {
  const [ordenes, setOrdenes] = useState<OrdenServicioResumen[]>([]);
  const [pagina, setPagina] = useState(1);
  const [totalPaginas, setTotalPaginas] = useState(0);
  const [totalRegistros, setTotalRegistros] = useState(0);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState("");
  const [ordenSeleccionada, setOrdenSeleccionada] =
    useState<DetalleSeguimientoOrdenServicio | null>(null);
  const [cargandoDetalle, setCargandoDetalle] = useState(false);
  const [errorDetalle, setErrorDetalle] = useState("");

  useEffect(() => {
    let activa = true;

    async function cargarOrdenes() {
      try {
        setCargando(true);
        setError("");
        const resultado = await obtenerOrdenesServicio(pagina, 10);
        if (!activa) return;
        setOrdenes(resultado.ordenes);
        setPagina(resultado.pagina);
        setTotalPaginas(resultado.totalPaginas);
        setTotalRegistros(resultado.totalRegistros);
      } catch (cause) {
        if (!activa) return;
        setError(
          cause instanceof Error
            ? cause.message
            : "No fue posible cargar las órdenes de servicio."
        );
        setOrdenes([]);
      } finally {
        if (activa) setCargando(false);
      }
    }

    void cargarOrdenes();
    return () => {
      activa = false;
    };
  }, [pagina]);

  async function abrirDetalle(orden: OrdenServicioResumen) {
    setOrdenSeleccionada(null);
    setErrorDetalle("");
    try {
      setCargandoDetalle(true);
      setOrdenSeleccionada(await obtenerDetalleSeguimientoOrden(orden.ordenCompletaID));
    } catch (cause) {
      setErrorDetalle(
        cause instanceof Error
          ? cause.message
          : "No fue posible cargar el detalle de la orden."
      );
    } finally {
      setCargandoDetalle(false);
    }
  }


  return (
    <section className="order-tracking">
      <header className="order-tracking-heading">
        <div>
          <span className="eyebrow">OPERACIONES · SEGUIMIENTO</span>
          <h2>Órdenes de servicio</h2>
          <p>
            Consulte el avance de los trabajos, revise su detalle y dé seguimiento a cada orden.
          </p>
        </div>
        {puedeGestionar && (
          <button type="button" className="primary-button" onClick={onCrear}>
            Crear orden
          </button>
        )}
      </header>

      <div className="order-list-toolbar">
        <span>{totalRegistros} {totalRegistros === 1 ? "orden" : "órdenes"}</span>
      </div>

      {esTecnico && (
        <p className="order-role-note">
          Se muestran únicamente las órdenes asignadas a tu usuario. El API debe aplicar este filtro en el servidor.
        </p>
      )}

      {error && <div className="inline-error" role="alert">{error}</div>}
      {cargando && <p className="order-loading" role="status">Cargando órdenes...</p>}
      {!cargando && !error && ordenes.length === 0 && (
        <div className="client-empty-state">
          <h3>No hay órdenes para mostrar</h3>
          <p>Cuando existan órdenes que coincidan con este filtro, aparecerán aquí.</p>
        </div>
      )}

      {!cargando && ordenes.length > 0 && (
        <>
          <div className="order-list-scroll">
            <table className="order-list-table">
              <thead>
                <tr>
                  <th>Número</th>
                  <th>Cliente</th>
                  <th>Fecha</th>
                  <th>Técnico</th>
                  <th>Monto estimado</th>
                  <th>Estado</th>
                  <th>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {ordenes.map((orden) => (
                  <tr key={orden.ordenCompletaID}>
                    <td><strong>{orden.numeroOrden}</strong></td>
                    <td>{orden.clienteNombre}</td>
                    <td>{fechaLegible(orden.fechaServicio)}</td>
                    <td>{orden.tecnicoNombre ?? "Sin asignar"}</td>
                    <td>{dineroLegible(orden.montoEstimado)}</td>
                    <td><span className="order-state-pill">{orden.estado}</span></td>
                    <td className="order-row-actions">
                      <button
                        type="button"
                        className="secondary-button"
                        onClick={() => void abrirDetalle(orden)}
                      >
                        Ver detalle
                      </button>
                      {puedeGestionar && (
                        <button
                          type="button"
                          className="secondary-button"
                          onClick={() => onModificar(orden.numeroOrden)}
                        >
                          Modificar
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <nav className="order-pagination" aria-label="Paginación de órdenes">
            <button
              type="button"
              className="secondary-button"
              onClick={() => setPagina((actual) => Math.max(1, actual - 1))}
              disabled={pagina <= 1 || cargando}
            >
              Anterior
            </button>
            <span>Página {pagina} de {Math.max(totalPaginas, 1)}</span>
            <button
              type="button"
              className="secondary-button"
              onClick={() => setPagina((actual) => Math.min(totalPaginas, actual + 1))}
              disabled={pagina >= totalPaginas || cargando || totalPaginas === 0}
            >
              Siguiente
            </button>
          </nav>
        </>
      )}

      {(cargandoDetalle || errorDetalle || ordenSeleccionada) && (
        <section className="order-detail-panel" aria-labelledby="detalleOrdenTitulo">
          <div className="order-detail-heading">
            <h3 id="detalleOrdenTitulo">
              {ordenSeleccionada
                ? `Detalle · ${ordenSeleccionada.numeroOrden}`
                : "Detalle de la orden"}
            </h3>
            <button
              type="button"
              className="secondary-button"
              onClick={() => setOrdenSeleccionada(null)}
              disabled={cargandoDetalle}
            >
              Cerrar detalle
            </button>
          </div>
          {cargandoDetalle && <p role="status">Cargando detalle de la orden...</p>}
          {errorDetalle && <div className="inline-error" role="alert">{errorDetalle}</div>}
          {ordenSeleccionada && (
            <div className="order-detail-content">
              <div className="order-detail-facts">
                <div><span>Cliente</span><strong>{ordenSeleccionada.clienteNombre}</strong></div>
                <div><span>Estado</span><strong>{ordenSeleccionada.estado}</strong></div>
                <div><span>Fecha</span><strong>{fechaLegible(ordenSeleccionada.fechaServicio)}</strong></div>
                <div><span>Hora de inicio</span><strong>{ordenSeleccionada.horaInicio?.slice(0, 5) ?? "No registrada"}</strong></div>
                {MOSTRAR_HORA_FIN_ESTIMADA && (
                  <div><span>Hora de finalización estimada</span><strong>{ordenSeleccionada.horaFinEstimada?.slice(0, 5) ?? "No disponible"}</strong></div>
                )}
                <div><span>Monto estimado</span><strong>{dineroLegible(ordenSeleccionada.montoEstimado)}</strong></div>
                <div className="order-detail-wide">
                  <span>Dirección</span>
                  <strong>
                    {ordenSeleccionada.direcciones.find(
                      (direccion) => direccion.direccionID === ordenSeleccionada.direccionID
                    )?.descripcion ?? "Dirección no disponible"}
                  </strong>
                </div>
                <div className="order-detail-wide">
                  <span>Observaciones</span>
                  <strong>{ordenSeleccionada.observaciones || "Sin observaciones"}</strong>
                </div>
              </div>

              <div className="order-detail-section">
                <h4>Servicios</h4>
                {ordenSeleccionada.servicios.length === 0
                  ? <p>No hay servicios registrados.</p>
                  : (
                    <ul className="order-detail-list">
                      {ordenSeleccionada.servicios.map((servicio, indice) => (
                        <li key={`${servicio.servicioID}-${indice}`}>
                          <span>{servicio.codigoServicio} · {servicio.nombreServicio}</span>
                          <strong>Cantidad: {servicio.cantidad}</strong>
                        </li>
                      ))}
                    </ul>
                  )}
              </div>

              <div className="order-detail-section">
                <h4>Asignaciones</h4>
                {ordenSeleccionada.asignaciones.length === 0
                  ? <p>La orden no tiene asignaciones registradas.</p>
                  : (
                    <ul className="order-detail-list">
                      {ordenSeleccionada.asignaciones.map((asignacion, indice) => (
                        <li key={`${asignacion.tecnicoNombre}-${indice}`}>
                          <span>{asignacion.tecnicoNombre} · {asignacion.estado}</span>
                          <strong>{fechaLegible(asignacion.fechaAsignacion)}</strong>
                        </li>
                      ))}
                    </ul>
                  )}
              </div>

              <div className="order-detail-section">
                <h4>Historial de estados</h4>
                {ordenSeleccionada.historialEstados.length === 0
                  ? <p>No hay cambios de estado registrados.</p>
                  : (
                    <ol className="order-detail-list order-history-list">
                      {ordenSeleccionada.historialEstados.map((cambio, indice) => (
                        <li key={`${cambio.fechaCambio}-${indice}`}>
                          <span>
                            {cambio.estadoAnterior ?? "Creada"} → {cambio.estadoNuevo}
                            {cambio.motivo ? ` · ${cambio.motivo}` : ""}
                          </span>
                          <strong>{fechaLegible(cambio.fechaCambio)} · {cambio.usuario}</strong>
                        </li>
                      ))}
                    </ol>
                  )}
              </div>

              <div className="order-detail-section">
                <h4>Documentos</h4>
                {ordenSeleccionada.documentos.length === 0
                  ? <p>No hay documentos relacionados.</p>
                  : (
                    <ul className="order-detail-list">
                      {ordenSeleccionada.documentos.map((documento, indice) => (
                        <li key={`${documento.url}-${indice}`}>
                          <a href={documento.url} target="_blank" rel="noreferrer">
                            {documento.nombre}
                          </a>
                          <strong>{fechaLegible(documento.fechaRegistro)}</strong>
                        </li>
                      ))}
                    </ul>
                  )}
              </div>

              {puedeGestionar && (
                <div className="order-detail-footer">
                  <button
                    type="button"
                    className="primary-button"
                    onClick={() => onModificar(ordenSeleccionada.numeroOrden)}
                  >
                    Modificar
                  </button>
                </div>
              )}
            </div>
          )}
        </section>
      )}
    </section>
  );
}

