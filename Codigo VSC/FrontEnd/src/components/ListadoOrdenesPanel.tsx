import { useEffect, useRef, useState } from "react";

import { MOSTRAR_HORA_FIN_ESTIMADA } from "../utils/funcionalidades";
import { obtenerOpcionesAgenda, type TecnicoEspecialidades } from "../api/agendaApi";
import { BarraFiltros, CampoFiltro } from "./BarraFiltros";
import { MenuAcciones, type AccionMenu } from "./MenuAcciones";
import { OrdenAcciones } from "./OrdenAcciones";
import { Paginacion } from "./Paginacion";
import { claseEstadoOrden, esEstadoCerrado } from "../utils/estadosOrden";
import { dineroLegible, fechaLegible } from "../utils/formato";

import {
  asignarTecnico,
  descargarPdfOrden,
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
  onModificar: (numeroOrden: string) => void;
};


const filtrosVacios: FiltrosOrdenesServicio = {};

export function ListadoOrdenesPanel({
  puedeGestionar,
  puedeExportar,
  esTecnico,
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

  // RM-05-01: Modal de asignación de técnico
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
  const [tecnicosFiltro, setTecnicosFiltro] = useState<TecnicoEspecialidades[]>([]);
  const tituloDetalleRef = useRef<HTMLHeadingElement>(null);

  // 2.11: al abrir un detalle, llevar la vista hasta él y el foco a su título
  // (en celular el detalle queda debajo de la lista).
  useEffect(() => {
    if (!ordenSeleccionada) return;
    tituloDetalleRef.current?.scrollIntoView?.({ behavior: "smooth", block: "start" });
    tituloDetalleRef.current?.focus({ preventScroll: true });
  }, [ordenSeleccionada]);

  useEffect(() => {
    let activo = true;
    void obtenerEstadosOrden().then((estados) => {
      if (activo) setEstadosDisponibles(estados);
    });
    // El técnico solo ve sus propias órdenes: no necesita la lista. Se usan los
    // empleados técnicos activos de la agenda (no hace falta que tengan cuenta de usuario).
    if (!esTecnico) {
      obtenerOpcionesAgenda()
        .then((opciones) => {
          if (activo) setTecnicosFiltro(opciones.tecnicos);
        })
        .catch(() => undefined);
    }
    return () => {
      activo = false;
    };
  }, [esTecnico]);

  // Buscar clientes en tiempo real mientras se escribe
  useEffect(() => {
    let activo = true;

    if (!textoCliente.trim()) {
      setClientes([]);
      return;
    }

    async function buscar() {
      try {
        setCargandoClientes(true);
        const resultado = await buscarClientes(textoCliente, 1, 20);
        if (!activo) return;
        setClientes(resultado.clientes);
      } catch {
        // silencioso
      } finally {
        if (activo) setCargandoClientes(false);
      }
    }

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



  function buscar() {
    let clienteIdFinal = filtros.clienteId;

    if (textoCliente.trim() && !clienteIdFinal) {
      const query = textoCliente.toLowerCase().trim();
      const coincidencias = clientes.filter((c) =>
        c.nombre.toLowerCase().includes(query)
      );

      if (coincidencias.length === 1) {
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

  useEffect(() => {
    if (!modalAbierto) return;
    const cerrarConEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") cerrarModal();
    };
    window.addEventListener("keydown", cerrarConEscape);
    return () => window.removeEventListener("keydown", cerrarConEscape);
  }, [modalAbierto]);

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
    return puedeGestionar && !esEstadoCerrado(orden.estado);
  }

  function esReasignacion(orden: OrdenServicioResumen): boolean {
    return Boolean(orden.tecnicoNombre && orden.tecnicoNombre.trim());
  }

  return (
    <section className="data-list" aria-label="Listado de órdenes">
      <BarraFiltros
        etiqueta="Filtrar órdenes"
        onBuscar={buscar}
        onLimpiar={restablecer}
        puedeLimpiar={hayFiltrosActivos || Boolean(error)}
        filtrosActivos={[filtros.fechaInicio, filtros.tecnicoId, filtros.estado].filter(Boolean).length}
        masFiltros={
          <>
            <CampoFiltro id="filtroFechaInicio" etiqueta="Fecha" ancho="corto">
              <input
                id="filtroFechaInicio"
                type="date"
                value={filtros.fechaInicio ?? ""}
                onChange={(e) =>
                  actualizarFiltro("fechaInicio", e.target.value || undefined)
                }
              />
            </CampoFiltro>

            {!esTecnico && (
              <CampoFiltro id="filtroTecnico" etiqueta="Técnico">
                <select
                  id="filtroTecnico"
                  value={filtros.tecnicoId ?? ""}
                  onChange={(e) =>
                    actualizarFiltro(
                      "tecnicoId",
                      e.target.value ? Number(e.target.value) : undefined
                    )
                  }
                >
                  <option value="">Todos los técnicos</option>
                  {tecnicosFiltro.map((tecnico) => (
                    <option key={tecnico.empleadoId} value={tecnico.empleadoId}>
                      {tecnico.nombre}
                    </option>
                  ))}
                </select>
              </CampoFiltro>
            )}

            <CampoFiltro id="filtroEstado" etiqueta="Estado">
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
            </CampoFiltro>
          </>
        }
      >
        <CampoFiltro id="filtroNumero" etiqueta="N.º de orden" ancho="corto">
          <input
            id="filtroNumero"
            type="text"
            placeholder="ORD-000001"
            value={filtros.numeroOrden ?? ""}
            onChange={(e) =>
              actualizarFiltro("numeroOrden", e.target.value || undefined)
            }
          />
        </CampoFiltro>

        <CampoFiltro id="filtroCliente" etiqueta="Cliente" ancho="largo">
          <input
            id="filtroCliente"
            type="text"
            list="lista-clientes"
            placeholder={cargandoClientes ? "Buscando clientes..." : "Nombre del cliente"}
            value={textoCliente}
            onChange={(e) => manejarCambioCliente(e.target.value)}
            autoComplete="off"
          />
          <datalist id="lista-clientes">
            {clientes.map((cliente) => (
              <option key={cliente.clienteID} value={cliente.nombre} />
            ))}
          </datalist>
        </CampoFiltro>

      </BarraFiltros>

      <p className="list-summary" role="status">
        {totalRegistros} {totalRegistros === 1 ? "orden" : "órdenes"}
        {hayFiltrosActivos ? " (filtradas)" : ""}
      </p>

      {esTecnico && (
        <p className="order-role-note">
          Se muestran únicamente las órdenes asignadas a tu usuario. El API
          aplica este filtro en el servidor.
        </p>
      )}

      {error && (
        <div className="inline-error separado" role="alert">
          {error}
        </div>
      )}

      {cargando && (
        <p className="data-loading" role="status">
          Cargando órdenes...
        </p>
      )}

      {!cargando && !error && ordenes.length === 0 && (
        <div className="list-empty-state">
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
          <div className="data-list-scroll">
            <table className="data-list-table">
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
                    {/* data-label: en celular cada fila se muestra como tarjeta con etiquetas */}
                    <td className="celda-principal">
                      <strong>{orden.numeroOrden}</strong>
                    </td>
                    <td className="celda-titulo" data-label="Cliente">{orden.clienteNombre}</td>
                    <td data-label="Fecha">{fechaLegible(orden.fechaServicio)}</td>
                    <td data-label="Técnico">{orden.tecnicoNombre ?? "Sin asignar"}</td>
                    <td data-label="Monto">{dineroLegible(orden.montoEstimado)}</td>
                    <td className="celda-estado">
                      <span className={claseEstadoOrden(orden.estado)}>{orden.estado}</span>
                    </td>
                    <td className="data-list-actions">
                      <MenuAcciones
                        etiquetaMenu={`Más acciones para ${orden.numeroOrden}`}
                        acciones={[
                          {
                            etiqueta: "Ver detalle",
                            onClick: () => void abrirDetalle(orden),
                          },
                          ...(puedeAsignarTecnico(orden)
                            ? [
                                {
                                  etiqueta: esReasignacion(orden) ? "Reasignar" : "Asignar técnico",
                                  primaria: !esReasignacion(orden),
                                  onClick: () => void abrirModalAsignar(orden),
                                },
                              ]
                            : []),
                          ...(puedeGestionar
                            ? [
                                {
                                  etiqueta: "Modificar",
                                  onClick: () => onModificar(orden.numeroOrden),
                                },
                              ]
                            : []),
                          ...(puedeExportar
                            ? [
                                {
                                  etiqueta: "Exportar PDF",
                                  onClick: () =>
                                    void descargarPdfOrden(orden.ordenCompletaID, orden.numeroOrden).catch((err) =>
                                      setError(err instanceof Error ? err.message : "No fue posible exportar el PDF."),
                                    ),
                                },
                                {
                                  etiqueta: "Imprimir",
                                  onClick: () => {
                                    window.open(`/ordenes/${orden.ordenCompletaID}/imprimir`, "_blank", "noopener,noreferrer");
                                  },
                                },
                              ]
                            : []),
                        ] satisfies AccionMenu[]}
                      />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <Paginacion
            etiqueta="Paginación de órdenes"
            pagina={pagina}
            totalPaginas={totalPaginas}
            onCambiar={setPagina}
            deshabilitado={cargando}
          />
        </>
      )}

      {(cargandoDetalle || errorDetalle || ordenSeleccionada) && (
        <section
          className="order-detail-panel"
          aria-labelledby="detalleOrdenTitulo"
        >
          <div className="order-detail-heading">
            <h3 id="detalleOrdenTitulo" ref={tituloDetalleRef} tabIndex={-1}>
              {ordenSeleccionada
                ? `Detalle · ${ordenSeleccionada.numeroOrden}`
                : "Detalle de la orden"}
            </h3>
            <div className="order-detail-heading-acciones">
              {ordenSeleccionada && puedeExportar && (
                <OrdenAcciones
                  ordenId={ordenSeleccionada.ordenCompletaID}
                  numeroOrden={ordenSeleccionada.numeroOrden}
                />
              )}

              <button
                type="button"
                className="secondary-button"
                onClick={() => setOrdenSeleccionada(null)}
                disabled={cargandoDetalle}
              >
                Cerrar detalle
              </button>
            </div>
          </div>
          {cargandoDetalle && (
            <p role="status">Cargando detalle de la orden...</p>
          )}
          {errorDetalle && (
            <div className="inline-error" role="alert">
              {errorDetalle}
            </div>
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
                  <strong>
                    <span className={claseEstadoOrden(ordenSeleccionada.estado)}>
                      {ordenSeleccionada.estado}
                    </span>
                  </strong>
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
      {/* RM-05-01: MODAL DE ASIGNAR / REASIGNAR     */}
      {/* ============================================== */}
      {modalAbierto && ordenParaAsignar && (
        <div
          className="modal-backdrop"
          onClick={cerrarModal}
        >
          <div
            className="modal-panel"
            role="dialog"
            aria-modal="true"
            aria-labelledby="titulo-asignar-tecnico"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 id="titulo-asignar-tecnico">
              {esReasignacion(ordenParaAsignar)
                ? "Reasignar técnico"
                : "Asignar técnico"}
            </h3>
            <p className="modal-subtitulo">
              Orden <strong>{ordenParaAsignar.numeroOrden}</strong>
              {esReasignacion(ordenParaAsignar) && (
                <>
                  {" "}
                  · Actual: <strong>{ordenParaAsignar.tecnicoNombre}</strong>
                </>
              )}
            </p>

            {exitoMensaje && (
              <div className="inline-success separado">
                {exitoMensaje}
              </div>
            )}

            {mensajeModal && (
              <div className="inline-error separado">
                {mensajeModal}
              </div>
            )}

            <div className="form-field modal-campo">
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
              <div className="form-field modal-campo">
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

            <div className="modal-acciones">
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
