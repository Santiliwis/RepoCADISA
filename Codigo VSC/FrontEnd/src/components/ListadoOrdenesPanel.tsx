import { useEffect, useState } from "react";

import { MOSTRAR_HORA_FIN_ESTIMADA } from "../utils/funcionalidades";
import { OrdenAcciones } from "./OrdenAcciones";

import {
  asignarTecnico,
  obtenerDetalleSeguimientoOrden,
  obtenerEstadosOrden,
  obtenerOrdenesServicio,
  obtenerTecnicosActivos,
  type DetalleSeguimientoOrdenServicio,
  type FiltrosOrdenesServicio,
  type OrdenServicioResumen,
  type TecnicoDisponible,
} from "../api/ordenesApi";

import {
  buscarClientes,
  type ClienteBusquedaResultado,
} from "../api/clientesApi";

type Props = {
  puedeGestionar: boolean;
  puedeExportar: boolean;
  esTecnico: boolean;
  onCrear: () => void;
  onModificar: (numeroOrden: string) => void;
};

// Mismos estados cerrados que la API (EstadosOrden.Finales).
const ESTADOS_NO_EDITABLES = ["Finalizada", "Terminada", "Completada", "Cancelada", "Anulada"];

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

const filtrosVacios: FiltrosOrdenesServicio = {};

export function ListadoOrdenesPanel({
  puedeGestionar,
  puedeExportar,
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

  // Filtros
  const [filtros, setFiltros] = useState<FiltrosOrdenesServicio>(filtrosVacios);
  const [filtrosAplicados, setFiltrosAplicados] =
    useState<FiltrosOrdenesServicio>(filtrosVacios);

  const [clientes, setClientes] = useState<ClienteBusquedaResultado[]>([]);
  const [cargandoClientes, setCargandoClientes] = useState(false);
  const [textoCliente, setTextoCliente] = useState("");

  // 🔥 RM-05-01: Modal de asignación de técnico
  const [tecnicos, setTecnicos] = useState<TecnicoDisponible[]>([]);
  const [cargandoTecnicos, setCargandoTecnicos] = useState(false);
  const [modalAbierto, setModalAbierto] = useState(false);
  const [ordenParaAsignar, setOrdenParaAsignar] =
    useState<OrdenServicioResumen | null>(null);
  const [tecnicoSeleccionado, setTecnicoSeleccionado] = useState<number | "">("");
  const [motivoReasignacion, setMotivoReasignacion] = useState("");
  const [asignando, setAsignando] = useState(false);
  const [mensajeModal, setMensajeModal] = useState("");
  const [exitoMensaje, setExitoMensaje] = useState("");
  const [refrescar, setRefrescar] = useState(0);
  const [estadosDisponibles, setEstadosDisponibles] = useState<string[]>([]);

  useEffect(() => {
    let activo = true;
    void obtenerEstadosOrden().then((estados) => {
      if (activo) setEstadosDisponibles(estados);
    });
    return () => {
      activo = false;
    };
  }, []);

  // 🔥 MEJORA: Buscar clientes en tiempo real mientras se escribe
  useEffect(() => {
    let activo = true;

    // Si el texto está vacío, limpiamos la lista
    if (!textoCliente.trim()) {
      setClientes([]);
      return;
    }

    async function buscar() {
      try {
        setCargandoClientes(true);
        // Buscamos en el backend usando el texto que el usuario escribió
        const resultado = await buscarClientes(textoCliente, 1, 20);
        if (!activo) return;

        setClientes(resultado.clientes);
      } catch {
        // silencioso
      } finally {
        if (activo) setCargandoClientes(false);
      }
    }

    // Pequeño retraso (debounce) para no saturar el backend en cada tecla
    const timeoutId = setTimeout(() => {
      void buscar();
    }, 300);

    return () => {
      activo = false;
      clearTimeout(timeoutId);
    };
  }, [textoCliente]);

  // Cargar órdenes
  useEffect(() => {
    let activa = true;

    async function cargarOrdenes() {
      try {
        setCargando(true);
        const resultado = await obtenerOrdenesServicio(
          pagina,
          10,
          filtrosAplicados
        );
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
  }, [pagina, filtrosAplicados, refrescar]);

  function actualizarFiltro<K extends keyof FiltrosOrdenesServicio>(
    campo: K,
    valor: FiltrosOrdenesServicio[K]
  ) {
    setFiltros((actual) => ({ ...actual, [campo]: valor }));
  }

  function manejarCambioCliente(valor: string) {
    setTextoCliente(valor);
    const cliente = clientes.find(
      (c) => c.nombre.toLowerCase().trim() === valor.toLowerCase().trim()
    );
    actualizarFiltro("clienteId", cliente ? cliente.clienteID : undefined);
  }

  // 🔥 MEJORA: Busca por coincidencia parcial (ej. "Luisa" encuentra "Luisa Venegas")
  function buscar() {
    let clienteIdFinal = filtros.clienteId;

    if (textoCliente.trim() && !clienteIdFinal) {
      const query = textoCliente.toLowerCase().trim();
      // Buscamos clientes que contengan el texto escrito
      const coincidencias = clientes.filter((c) =>
        c.nombre.toLowerCase().includes(query)
      );

      if (coincidencias.length === 1) {
        // Si hay un solo resultado, lo asignamos automáticamente
        clienteIdFinal = coincidencias[0].clienteID;
      } else if (coincidencias.length > 1) {
        setError("Hay varios clientes que coinciden con ese nombre. Por favor, sea más específico o selecciónelo de la lista.");
        return;
      } else {
        setError("El nombre del cliente ingresado no coincide con ningún cliente registrado.");
        return;
      }
    }

    const filtrosParaValidar = { ...filtros, clienteId: clienteIdFinal };
    const tieneFiltros = Object.values(filtrosParaValidar).some(
      (valor) => valor !== undefined && valor !== null && valor !== ""
    );

    if (!tieneFiltros) {
      setError("Por favor, seleccione al menos un filtro para realizar la búsqueda.");
      return;
    }

    setError("");
    setPagina(1);
    setFiltrosAplicados(filtrosParaValidar);
  }

  function restablecer() {
    setFiltros(filtrosVacios);
    setFiltrosAplicados(filtrosVacios);
    setTextoCliente("");
    setPagina(1);
    setError("");
  }

  function manejarEnter(event: React.KeyboardEvent<HTMLInputElement>) {
    if (event.key === "Enter") {
      buscar();
    }
  }

  async function abrirDetalle(orden: OrdenServicioResumen) {
    setOrdenSeleccionada(null);
    setErrorDetalle("");
    try {
      setCargandoDetalle(true);
      setOrdenSeleccionada(
        await obtenerDetalleSeguimientoOrden(orden.ordenCompletaID)
      );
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

  async function abrirModalAsignar(orden: OrdenServicioResumen) {
    setOrdenParaAsignar(orden);
    setTecnicoSeleccionado("");
    setMotivoReasignacion("");
    setMensajeModal("");
    setExitoMensaje("");
    setModalAbierto(true);

    try {
      setCargandoTecnicos(true);
      const lista = await obtenerTecnicosActivos();
      setTecnicos(lista);
    } catch {
      setMensajeModal("No fue posible cargar la lista de técnicos.");
    } finally {
      setCargandoTecnicos(false);
    }
  }

  function cerrarModal() {
    setModalAbierto(false);
    setOrdenParaAsignar(null);
    setTecnicoSeleccionado("");
    setMotivoReasignacion("");
    setMensajeModal("");
    setExitoMensaje("");
  }

  async function confirmarAsignacion() {
    if (!ordenParaAsignar) return;

    if (!tecnicoSeleccionado) {
      setMensajeModal("Debe seleccionar un técnico.");
      return;
    }

    const esReasignacion = Boolean(
      ordenParaAsignar.tecnicoNombre && ordenParaAsignar.tecnicoNombre.trim()
    );

    if (esReasignacion && !motivoReasignacion.trim()) {
      setMensajeModal("Debe indicar el motivo de la reasignación.");
      return;
    }

    try {
      setAsignando(true);
      setMensajeModal("");

      const respuesta = await asignarTecnico(
        ordenParaAsignar.ordenCompletaID,
        {
          tecnicoId: Number(tecnicoSeleccionado),
          motivo: esReasignacion ? motivoReasignacion.trim() : null,
        }
      );

      setExitoMensaje(respuesta.mensaje);

      setTimeout(() => {
        cerrarModal();
        setRefrescar((n) => n + 1);
      }, 1500);
    } catch (cause) {
      setMensajeModal(
        cause instanceof Error
          ? cause.message
          : "No fue posible asignar el técnico."
      );
    } finally {
      setAsignando(false);
    }
  }

  const hayFiltrosActivos = Object.values(filtrosAplicados).some(
    (valor) => valor !== undefined && valor !== null && valor !== ""
  );

  function puedeAsignarTecnico(orden: OrdenServicioResumen): boolean {
    return puedeGestionar && !ESTADOS_NO_EDITABLES.includes(orden.estado);
  }

  function esReasignacion(orden: OrdenServicioResumen): boolean {
    return Boolean(orden.tecnicoNombre && orden.tecnicoNombre.trim());
  }

  return (
    <section className="order-tracking">
      <header className="order-tracking-heading">
        <div>
          <span className="eyebrow">OPERACIONES · SEGUIMIENTO</span>
          <h2>Órdenes de servicio</h2>
          <p>
            Consulte el avance de los trabajos, revise su detalle y dé
            seguimiento a cada orden.
          </p>
        </div>
        {puedeGestionar && (
          <button type="button" className="primary-button" onClick={onCrear}>
            Crear orden
          </button>
        )}
      </header>

      <div className="order-filters-card">
        <div className="order-filters-header">
          <h3>Filtros de búsqueda</h3>
          <p>Combine criterios para localizar órdenes específicas</p>
        </div>

        <div className="order-filters-grid">
          <div className="order-filter-field">
            <label htmlFor="filtroFechaInicio">Fecha</label>
            <input
              id="filtroFechaInicio"
              type="date"
              value={filtros.fechaInicio ?? ""}
              onChange={(e) =>
                actualizarFiltro("fechaInicio", e.target.value || undefined)
              }
            />
          </div>

          <div className="order-filter-field">
            <label htmlFor="filtroCliente">Cliente</label>
            <input
              id="filtroCliente"
              type="text"
              list="lista-clientes"
              placeholder={
                cargandoClientes
                  ? "Buscando clientes..."
                  : "Escriba el nombre del cliente"
              }
              value={textoCliente}
              onChange={(e) => manejarCambioCliente(e.target.value)}
              disabled={cargandoClientes}
              autoComplete="off"
            />
            <datalist id="lista-clientes">
              {clientes.map((cliente) => (
                <option key={cliente.clienteID} value={cliente.nombre} />
              ))}
            </datalist>
          </div>

          <div className="order-filter-field">
            <label htmlFor="filtroTecnico">ID Técnico</label>
            <input
              id="filtroTecnico"
              type="number"
              min="1"
              placeholder="Ej: 5"
              value={filtros.tecnicoId ?? ""}
              onChange={(e) =>
                actualizarFiltro(
                  "tecnicoId",
                  e.target.value ? Number(e.target.value) : undefined
                )
              }
            />
          </div>

          <div className="order-filter-field">
            <label htmlFor="filtroEstado">Estado</label>
            <select
              id="filtroEstado"
              value={filtros.estado ?? ""}
              onChange={(e) =>
                actualizarFiltro("estado", e.target.value || undefined)
              }
            >
              <option value="">Todos los estados</option>
              {estadosDisponibles.map((estado) => (
                <option key={estado} value={estado}>
                  {estado}
                </option>
              ))}
            </select>
          </div>

          <div className="order-filter-field">
            <label htmlFor="filtroNumero">Número de orden</label>
            <input
              id="filtroNumero"
              type="text"
              placeholder="Ej: ORD-001"
              value={filtros.numeroOrden ?? ""}
              onChange={(e) =>
                actualizarFiltro("numeroOrden", e.target.value || undefined)
              }
              onKeyDown={manejarEnter}
            />
          </div>
        </div>

        <div className="order-filters-footer">
          <button
            type="button"
            className="secondary-button"
            onClick={restablecer}
            disabled={!hayFiltrosActivos && !error}
          >
            Restablecer filtros
          </button>
          <button
            type="button"
            className="primary-button"
            onClick={buscar}
          >
            Buscar
          </button>
        </div>
      </div>

      <div className="order-list-toolbar">
        <span>
          {totalRegistros} {totalRegistros === 1 ? "orden" : "órdenes"}
          {hayFiltrosActivos ? " (filtradas)" : ""}
        </span>
      </div>

      {esTecnico && (
        <p className="order-role-note">
          Se muestran únicamente las órdenes asignadas a tu usuario. El API
          aplica este filtro en el servidor.
        </p>
      )}

      {error && (
        <div className="inline-error" role="alert" style={{ marginBottom: "1rem" }}>
          {error}
        </div>
      )}

      {cargando && (
        <p className="order-loading" role="status">
          Cargando órdenes...
        </p>
      )}

      {!cargando && !error && ordenes.length === 0 && (
        <div className="client-empty-state">
          <h3>No se encontraron órdenes</h3>
          <p>
            {hayFiltrosActivos
              ? "Ninguna orden cumple con los filtros seleccionados. Puede restablecer los filtros para ver todas las órdenes."
              : "Cuando existan órdenes registradas, aparecerán aquí."}
          </p>
          {hayFiltrosActivos && (
            <button
              type="button"
              className="primary-button"
              onClick={restablecer}
            >
              Restablecer filtros
            </button>
          )}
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
                    <td>
                      <strong>{orden.numeroOrden}</strong>
                    </td>
                    <td>{orden.clienteNombre}</td>
                    <td>{fechaLegible(orden.fechaServicio)}</td>
                    <td>{orden.tecnicoNombre ?? "Sin asignar"}</td>
                    <td>{dineroLegible(orden.montoEstimado)}</td>
                    <td>
                      <span className="order-state-pill">{orden.estado}</span>
                    </td>
                    <td className="order-row-actions">
                      <button
                        type="button"
                        className="secondary-button"
                        onClick={() => void abrirDetalle(orden)}
                      >
                        Ver detalle
                      </button>

                      {puedeAsignarTecnico(orden) && (
                        esReasignacion(orden) ? (
                          <button
                            type="button"
                            className="secondary-button"
                            onClick={() => void abrirModalAsignar(orden)}
                          >
                            Reasignar
                          </button>
                        ) : (
                          <button
                            type="button"
                            className="primary-button"
                            onClick={() => void abrirModalAsignar(orden)}
                          >
                            Asignar técnico
                          </button>
                        )
                      )}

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
            <span>
              Página {pagina} de {Math.max(totalPaginas, 1)}
            </span>
            <button
              type="button"
              className="secondary-button"
              onClick={() =>
                setPagina((actual) => Math.min(totalPaginas, actual + 1))
              }
              disabled={
                pagina >= totalPaginas || cargando || totalPaginas === 0
              }
            >
              Siguiente
            </button>
          </nav>
        </>
      )}

      {(cargandoDetalle || errorDetalle || ordenSeleccionada) && (
        <section
          className="order-detail-panel"
          aria-labelledby="detalleOrdenTitulo"
        >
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
          {cargandoDetalle && (
            <p role="status">Cargando detalle de la orden...</p>
          )}
          {errorDetalle && (
            <div className="inline-error" role="alert">
              {errorDetalle}
            </div>
          )}
          {ordenSeleccionada && puedeExportar && (
            <OrdenAcciones
              ordenId={ordenSeleccionada.ordenCompletaID}
              numeroOrden={ordenSeleccionada.numeroOrden}
            />
          )}
          {ordenSeleccionada && (
            <div className="order-detail-content">
              <div className="order-detail-facts">
                <div>
                  <span>Cliente</span>
                  <strong>{ordenSeleccionada.clienteNombre}</strong>
                </div>
                <div>
                  <span>Estado</span>
                  <strong>{ordenSeleccionada.estado}</strong>
                </div>
                <div>
                  <span>Fecha y hora</span>
                  <strong>
                    {fechaLegible(ordenSeleccionada.fechaServicio)} ·{" "}
                    {ordenSeleccionada.horaInicio?.slice(0, 5) ??
                      "Hora no registrada"}
                  </strong>
                </div>
                {MOSTRAR_HORA_FIN_ESTIMADA && (
                  <div>
                    <span>Hora de finalización estimada</span>
                    <strong>
                      {ordenSeleccionada.horaFinEstimada?.slice(0, 5) ??
                        "No disponible"}
                    </strong>
                  </div>
                )}
                <div>
                  <span>Monto estimado</span>
                  <strong>
                    {dineroLegible(ordenSeleccionada.montoEstimado)}
                  </strong>
                </div>
                <div className="order-detail-wide">
                  <span>Dirección</span>
                  <strong>
                    {ordenSeleccionada.direcciones.find(
                      (direccion) =>
                        direccion.direccionID ===
                        ordenSeleccionada.direccionID
                    )?.descripcion ?? "Dirección no disponible"}
                  </strong>
                </div>
                <div className="order-detail-wide">
                  <span>Observaciones</span>
                  <strong>
                    {ordenSeleccionada.observaciones || "Sin observaciones"}
                  </strong>
                </div>
              </div>

              <div className="order-detail-section">
                <h4>Servicios</h4>
                {ordenSeleccionada.servicios.length === 0 ? (
                  <p>No hay servicios registrados.</p>
                ) : (
                  <ul className="order-detail-list">
                    {ordenSeleccionada.servicios.map((servicio, indice) => (
                      <li key={`${servicio.servicioID}-${indice}`}>
                        <span>
                          {servicio.codigoServicio} · {servicio.nombreServicio}
                        </span>
                        <strong>Cantidad: {servicio.cantidad}</strong>
                      </li>
                    ))}
                  </ul>
                )}
              </div>

              <div className="order-detail-section">
                <h4>Asignaciones</h4>
                {ordenSeleccionada.asignaciones.length === 0 ? (
                  <p>La orden no tiene asignaciones registradas.</p>
                ) : (
                  <ul className="order-detail-list">
                    {ordenSeleccionada.asignaciones.map(
                      (asignacion, indice) => (
                        <li key={`${asignacion.tecnicoNombre}-${indice}`}>
                          <span>
                            {asignacion.tecnicoNombre} · {asignacion.estado}
                          </span>
                          <strong>
                            {fechaLegible(asignacion.fechaAsignacion)}
                          </strong>
                        </li>
                      )
                    )}
                  </ul>
                )}
              </div>

              <div className="order-detail-section">
                <h4>Historial de estados</h4>
                {ordenSeleccionada.historialEstados.length === 0 ? (
                  <p>No hay cambios de estado registrados.</p>
                ) : (
                  <ol className="order-detail-list order-history-list">
                    {ordenSeleccionada.historialEstados.map(
                      (cambio, indice) => (
                        <li key={`${cambio.fechaCambio}-${indice}`}>
                          <span>
                            {cambio.estadoAnterior ?? "Creada"} →{" "}
                            {cambio.estadoNuevo}
                            {cambio.motivo ? ` · ${cambio.motivo}` : ""}
                          </span>
                          <strong>
                            {fechaLegible(cambio.fechaCambio)} · {cambio.usuario}
                          </strong>
                        </li>
                      )
                    )}
                  </ol>
                )}
              </div>

              <div className="order-detail-section">
                <h4>Documentos</h4>
                {ordenSeleccionada.documentos.length === 0 ? (
                  <p>No hay documentos relacionados.</p>
                ) : (
                  <ul className="order-detail-list">
                    {ordenSeleccionada.documentos.map((documento, indice) => (
                      <li key={`${documento.url}-${indice}`}>
                        <a
                          href={documento.url}
                          target="_blank"
                          rel="noreferrer"
                        >
                          {documento.nombre}
                        </a>
                        <strong>
                          {fechaLegible(documento.fechaRegistro)}
                        </strong>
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

      {/* ============================================== */}
      {/* 🔥 RM-05-01: MODAL DE ASIGNAR / REASIGNAR     */}
      {/* ============================================== */}
      {modalAbierto && ordenParaAsignar && (
        <div
          className="modal-backdrop"
          onClick={cerrarModal}
          style={{
            position: "fixed",
            inset: 0,
            background: "rgba(0,0,0,0.5)",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            zIndex: 1000,
          }}
        >
          <div
            className="modal-panel"
            onClick={(e) => e.stopPropagation()}
            style={{
              background: "#fff",
              borderRadius: 12,
              padding: 24,
              maxWidth: 500,
              width: "90%",
              maxHeight: "90vh",
              overflowY: "auto",
            }}
          >
            <h3 style={{ marginTop: 0, marginBottom: 4 }}>
              {esReasignacion(ordenParaAsignar)
                ? "Reasignar técnico"
                : "Asignar técnico"}
            </h3>
            <p style={{ marginTop: 0, color: "#647071", fontSize: 13 }}>
              Orden <strong>{ordenParaAsignar.numeroOrden}</strong>
              {esReasignacion(ordenParaAsignar) && (
                <>
                  {" "}
                  · Actual: <strong>{ordenParaAsignar.tecnicoNombre}</strong>
                </>
              )}
            </p>

            {exitoMensaje && (
              <div className="inline-success" style={{ marginBottom: 12 }}>
                {exitoMensaje}
              </div>
            )}

            {mensajeModal && (
              <div className="inline-error" style={{ marginBottom: 12 }}>
                {mensajeModal}
              </div>
            )}

            <div className="form-field" style={{ marginBottom: 16 }}>
              <label htmlFor="modal-tecnico">Técnico</label>
              <select
                id="modal-tecnico"
                value={tecnicoSeleccionado}
                onChange={(e) =>
                  setTecnicoSeleccionado(
                    e.target.value ? Number(e.target.value) : ""
                  )
                }
                disabled={cargandoTecnicos || asignando}
              >
                <option value="">
                  {cargandoTecnicos
                    ? "Cargando técnicos..."
                    : "Seleccione un técnico"}
                </option>
                {tecnicos.map((t) => (
                  <option key={t.empleadoId} value={t.empleadoId}>
                    {t.nombre}
                  </option>
                ))}
              </select>
            </div>

            {esReasignacion(ordenParaAsignar) && (
              <div className="form-field" style={{ marginBottom: 16 }}>
                <label htmlFor="modal-motivo">
                  Motivo de la reasignación *
                </label>
                <textarea
                  id="modal-motivo"
                  rows={3}
                  value={motivoReasignacion}
                  onChange={(e) => setMotivoReasignacion(e.target.value)}
                  disabled={asignando}
                  placeholder="Explique por qué se cambia el técnico"
                />
              </div>
            )}

            <div
              style={{
                display: "flex",
                justifyContent: "flex-end",
                gap: 10,
                marginTop: 20,
              }}
            >
              <button
                type="button"
                className="secondary-button"
                onClick={cerrarModal}
                disabled={asignando}
              >
                Cancelar
              </button>
              <button
                type="button"
                className="primary-button"
                onClick={() => void confirmarAsignacion()}
                disabled={asignando || !tecnicoSeleccionado}
              >
                {asignando ? "Asignando..." : "Confirmar"}
              </button>
            </div>
          </div>
        </div>
      )}
    </section>
  );
}
