import { useEffect, useState, type FormEvent } from "react";
import { Link, useParams } from "react-router-dom";

import {
  cambiarEstadoOrdenTecnico,
  obtenerDetalleSeguimientoOrden,
  obtenerObservacionesOrden,
  obtenerUrlFotoObservacion,
  registrarObservacionOrden,
  validarFotografiasObservacion,
  FORMATOS_FOTOGRAFIA,
  MAXIMO_FOTOGRAFIAS_OBSERVACION,
  type DetalleSeguimientoOrdenServicio,
  type EstadoOrdenTecnico,
  type ObservacionOrdenResponse,
} from "../api/ordenesApi";

import { PageHeading } from "../components/PageHeading";
import { claseEstadoOrden } from "../utils/estadosOrden";

import {
  enlaceTelefono,
  fechaAgenda,
  horaAgenda,
} from "../utils/formatoAgendaTecnico";

import "../styles/mi-agenda-tecnico.css";

// Se usa la fecha local, sin convertir a UTC, para evitar cambios de día.
function fechaLocalActual(): string {
  const fecha = new Date();
  const anio = fecha.getFullYear();
  const mes = String(fecha.getMonth() + 1).padStart(2, "0");
  const dia = String(fecha.getDate()).padStart(2, "0");
  return `${anio}-${mes}-${dia}`;
}

export function MiOrdenTecnicoDetallePage() {
  const { id } = useParams();
  const ordenId = Number(id);

  const [orden, setOrden] =
    useState<DetalleSeguimientoOrdenServicio | null>(null);

  const [error, setError] = useState("");
  const [mensaje, setMensaje] = useState("");

  const [cargando, setCargando] = useState(true);
  const [guardando, setGuardando] = useState(false);

  // Sprint 3 - Tarea 2
  const [
    mostrarReprogramacion,
    setMostrarReprogramacion,
  ] = useState(false);

  const [
    motivoReprogramacion,
    setMotivoReprogramacion,
  ] = useState("");

  // Sprint 3 - RM-03-03: observaciones y evidencias.
  const [observaciones, setObservaciones] =
    useState<ObservacionOrdenResponse[]>([]);
  const [cargandoObservaciones, setCargandoObservaciones] = useState(false);
  const [errorHistorial, setErrorHistorial] = useState("");
  const [textoObservacion, setTextoObservacion] = useState("");
  const [fechaObservacion, setFechaObservacion] =
    useState(fechaLocalActual);
  const [fotografiasObservacion, setFotografiasObservacion] =
    useState<File[]>([]);
  const [errorObservacion, setErrorObservacion] = useState("");
  const [mensajeObservacion, setMensajeObservacion] = useState("");
  const [guardandoObservacion, setGuardandoObservacion] = useState(false);

  // =========================================
  // CARGAR DETALLE DE LA ORDEN
  // =========================================

  useEffect(() => {
    let activo = true;

    setCargando(true);
    setError("");
    setMensaje("");
    setOrden(null);
    setMostrarReprogramacion(false);
    setMotivoReprogramacion("");

    if (!Number.isSafeInteger(ordenId) || ordenId <= 0) {
      setError("La orden solicitada no es válida.");
      setCargando(false);
      return;
    }

    obtenerDetalleSeguimientoOrden(ordenId)
      .then((respuesta) => {
        if (activo) {
          setOrden(respuesta);
        }
      })
      .catch((causa: unknown) => {
        if (activo) {
          setError(
            causa instanceof Error
              ? causa.message
              : "No se pudo consultar la orden."
          );
        }
      })
      .finally(() => {
        if (activo) {
          setCargando(false);
        }
      });

    return () => {
      activo = false;
    };
  }, [ordenId]);

  // =========================================
  // HISTORIAL DE OBSERVACIONES
  // =========================================

  useEffect(() => {
    let activo = true;
    setObservaciones([]);
    setErrorHistorial("");
    setErrorObservacion("");
    setMensajeObservacion("");
    setTextoObservacion("");
    setFechaObservacion(fechaLocalActual());
    setFotografiasObservacion([]);

    if (!Number.isSafeInteger(ordenId) || ordenId <= 0) {
      setCargandoObservaciones(false);
      return;
    }

    setCargandoObservaciones(true);
    // Una falla en el historial no debe impedir cargar el detalle.
    void Promise.resolve()
      .then(() => obtenerObservacionesOrden(ordenId))
      .then((historial) => {
        if (activo) setObservaciones(historial);
      })
      .catch((causa: unknown) => {
        if (activo) {
          setErrorHistorial(
            causa instanceof Error
              ? causa.message
              : "No fue posible consultar las observaciones."
          );
        }
      })
      .finally(() => {
        if (activo) setCargandoObservaciones(false);
      });

    return () => { activo = false; };
  }, [ordenId]);

  async function recargarObservaciones() {
    setCargandoObservaciones(true);
    setErrorHistorial("");
    try {
      const historial = await obtenerObservacionesOrden(ordenId);
      setObservaciones(historial);
    } catch (causa: unknown) {
      setErrorHistorial(
        causa instanceof Error
          ? causa.message
          : "No fue posible actualizar el historial."
      );
    } finally {
      setCargandoObservaciones(false);
    }
  }

  function seleccionarFotografias(archivos: FileList | null) {
    if (!archivos?.length) return;

    // Las fotos ya seleccionadas permanecen intactas si la nueva
    // selección contiene un archivo no permitido.
    const propuesta = [...fotografiasObservacion, ...Array.from(archivos)];
    const problema = validarFotografiasObservacion(propuesta);
    if (problema) {
      setErrorObservacion(problema);
      return;
    }
    setFotografiasObservacion(propuesta);
    setErrorObservacion("");
  }

  async function guardarObservacion(evento: FormEvent<HTMLFormElement>) {
    evento.preventDefault();
    if (!orden || guardandoObservacion) return;

    const texto = textoObservacion.trim();
    if (!texto || texto.length > 3000) {
      setErrorObservacion("La observación debe contener entre 1 y 3000 caracteres.");
      return;
    }
    if (!/^\d{4}-\d{2}-\d{2}$/.test(fechaObservacion)) {
      setErrorObservacion("Debe indicar una fecha válida.");
      return;
    }
    const problemaFoto = validarFotografiasObservacion(fotografiasObservacion);
    if (problemaFoto) {
      setErrorObservacion(problemaFoto);
      return;
    }

    setGuardandoObservacion(true);
    setErrorObservacion("");
    setMensajeObservacion("");

    try {
      const nueva = await registrarObservacionOrden(orden.ordenCompletaID, {
        texto,
        fechaObservacion,
        fotografias: fotografiasObservacion,
      });

      setObservaciones((actual) => [
        nueva,
        ...actual.filter((item) => item.id !== nueva.id),
      ]);
      setTextoObservacion("");
      setFotografiasObservacion([]);
      setFechaObservacion(fechaLocalActual());
      setMensajeObservacion("La observación y sus evidencias se guardaron correctamente.");
      // El registro ya está confirmado; una falla del historial no lo revierte.
      void recargarObservaciones();
    } catch (causa: unknown) {
      // No limpiar ningún campo del formulario si se produce un error.
      setErrorObservacion(
        causa instanceof Error
          ? causa.message
          : "No fue posible guardar la observación."
      );
    } finally {
      setGuardandoObservacion(false);
    }
  }

  // =========================================
  // CAMBIAR ESTADO DE LA ORDEN
  // =========================================

  async function actualizarEstado(
    nuevoEstado: EstadoOrdenTecnico
  ) {
    if (!orden || guardando) {
      return;
    }

    const motivo =
      nuevoEstado === "Reprogramada"
        ? motivoReprogramacion.trim()
        : null;

    // La reprogramación requiere justificación.
    if (
      nuevoEstado === "Reprogramada" &&
      !motivo
    ) {
      setError(
        "Debe indicar el motivo de la reprogramación."
      );
      return;
    }

    setGuardando(true);
    setError("");
    setMensaje("");

    try {
      // El servidor valida que la orden
      // pertenezca al técnico y que el
      // cambio de estado esté permitido.
      const resultado = await cambiarEstadoOrdenTecnico(
        orden.ordenCompletaID,
        {
          estado: nuevoEstado,
          motivo,
        }
      );

      // Actualizar visualmente el estado guardado.
      setOrden((actual) =>
        actual
          ? {
              ...actual,
              estado:
                resultado.estadoNuevo ?? nuevoEstado,
            }
          : actual
      );

      setMensaje(resultado.mensaje);

      setMostrarReprogramacion(false);
      setMotivoReprogramacion("");

      // Actualizar el detalle y el historial
      // con la información real del servidor.
      try {
        const detalleActualizado =
          await obtenerDetalleSeguimientoOrden(
            orden.ordenCompletaID
          );

        setOrden(detalleActualizado);
      } catch {
        setError(
          "El estado se guardó correctamente, pero no se pudo actualizar el detalle. Recargue la página."
        );
      }
    } catch (causa: unknown) {
      // Los errores 400, 403, 404 y 409
      // se muestran al técnico.
      setError(
        causa instanceof Error
          ? causa.message
          : "No fue posible actualizar el estado de la orden."
      );
    } finally {
      setGuardando(false);
    }
  }

  // =========================================
  // DATOS Y TRANSICIONES DISPONIBLES
  // =========================================

  const direccion = orden?.direcciones.find(
    (item) => item.direccionID === orden.direccionID
  );

  const telefono = enlaceTelefono(
    orden?.telefonoContacto
  );

  const estadoActual =
    orden?.estado.trim().toLocaleLowerCase("es") ?? "";

  const puedeIniciar = estadoActual === "asignada";

  const puedeFinalizar =
    estadoActual === "en proceso";

  const puedeReprogramar =
    puedeIniciar || puedeFinalizar;

  // =========================================
  // INTERFAZ
  // =========================================

  return (
    <div className="content mi-agenda-page">
      <div className="tecnico-back">
        <Link
          className="secondary-button"
          to="/mi-agenda"
        >
          ‹ Volver a mi agenda
        </Link>
      </div>

      <PageHeading
        etiqueta="DETALLE DE TRABAJO"
        titulo={
          orden
            ? `Orden ${orden.numeroOrden}`
            : "Detalle de orden"
        }
        descripcion="Consulte el trabajo asignado y actualice su estado."
      />

      {cargando && (
        <p role="status">
          Cargando detalle...
        </p>
      )}

      {error && (
        <div
          className="inline-error"
          role="alert"
        >
          {error}
        </div>
      )}

      {mensaje && (
        <div
          className="tecnico-success"
          role="status"
        >
          {mensaje}
        </div>
      )}

      {!cargando && orden && (
        <article className="tecnico-card tecnico-card-detail">

          {/* DATOS GENERALES */}

          <div className="tecnico-card-heading">
            <div>
              <strong>
                {orden.clienteNombre ||
                  "Cliente sin nombre"}
              </strong>

              <p>
                {fechaAgenda(orden.fechaServicio)}
                {" · "}
                {horaAgenda(orden.horaInicio)}
              </p>
            </div>

            <span
              className={claseEstadoOrden(
                orden.estado
              )}
            >
              {orden.estado || "Sin estado"}
            </span>
          </div>

          {/* INFORMACIÓN DEL TRABAJO */}

          <dl className="tecnico-card-data">
            <div>
              <dt>Dirección de servicio</dt>
              <dd>
                {direccion?.descripcion ||
                  "No registrada"}
              </dd>
            </div>

            <div>
              <dt>Contacto del cliente</dt>
              <dd>
                {orden.telefonoContacto ||
                  "Sin teléfono registrado"}
              </dd>
            </div>

            <div>
              <dt>Prioridad</dt>
              <dd>
                {orden.prioridad ||
                  "No registrada"}
              </dd>
            </div>

            <div>
              <dt>Notas del trabajo</dt>
              <dd className="tecnico-notas">
                {orden.observaciones ||
                  "Sin notas"}
              </dd>
            </div>
          </dl>

          {/* SERVICIOS SOLICITADOS */}

          <section
            className="tecnico-services"
            aria-label="Servicios de la orden"
          >
            <h2>Servicios solicitados</h2>

            {orden.servicios.length === 0 ? (
              <p>
                Sin servicios registrados
              </p>
            ) : (
              <ul>
                {orden.servicios.map(
                  (servicio) => (
                    <li
                      key={`${servicio.servicioID}-${servicio.codigoServicio}`}
                    >
                      <span>
                        {servicio.nombreServicio}
                      </span>

                      <strong>
                        Cantidad: {servicio.cantidad}
                      </strong>
                    </li>
                  )
                )}
              </ul>
            )}
          </section>

          {/* CONTACTAR AL CLIENTE */}

          {telefono && (
            <a
              className="primary-button tecnico-call"
              href={telefono}
            >
              Llamar al cliente
            </a>
          )}

          {/* =====================================
              SPRINT 3 - TAREA 2
              ACTUALIZACIÓN DEL ESTADO
              ===================================== */}

          <section
            className="tecnico-estado-section"
            aria-label="Actualizar estado del trabajo"
          >
            <h2>
              Actualizar estado del trabajo
            </h2>

            <p className="tecnico-estado-actual">
              Estado actual:{" "}
              <strong>
                {orden.estado}
              </strong>
            </p>

            {/* ASIGNADA -> EN PROCESO */}

            {puedeIniciar && (
              <button
                type="button"
                className="primary-button tecnico-accion"
                disabled={guardando}
                onClick={() =>
                  void actualizarEstado("En proceso")
                }
              >
                {guardando
                  ? "Guardando..."
                  : "Iniciar trabajo"}
              </button>
            )}

            {/* EN PROCESO -> FINALIZADA */}

            {puedeFinalizar && (
              <button
                type="button"
                className="primary-button tecnico-accion"
                disabled={guardando}
                onClick={() =>
                  void actualizarEstado("Finalizada")
                }
              >
                {guardando
                  ? "Guardando..."
                  : "Finalizar trabajo"}
              </button>
            )}

            {/* SOLICITAR REPROGRAMACIÓN */}

            {puedeReprogramar && (
              <>
                {!mostrarReprogramacion && (
                  <button
                    type="button"
                    className="secondary-button tecnico-accion"
                    disabled={guardando}
                    onClick={() => {
                      setError("");
                      setMostrarReprogramacion(true);
                    }}
                  >
                    Solicitar reprogramación
                  </button>
                )}

                {mostrarReprogramacion && (
                  <div className="tecnico-reprogramacion">
                    <h3>
                      Solicitar reprogramación
                    </h3>

                    <p>
                      Indique por qué no se puede
                      realizar el trabajo.
                    </p>

                    <label
                      htmlFor="motivo-reprogramacion"
                    >
                      Motivo de reprogramación *
                    </label>

                    <textarea
                      id="motivo-reprogramacion"
                      className="tecnico-motivo"
                      value={motivoReprogramacion}
                      onChange={(event) =>
                        setMotivoReprogramacion(
                          event.target.value
                        )
                      }
                      rows={4}
                      maxLength={1000}
                      disabled={guardando}
                      placeholder="Describa el motivo..."
                    />

                    <div className="tecnico-acciones-formulario">
                      <button
                        type="button"
                        className="primary-button"
                        disabled={
                          guardando ||
                          !motivoReprogramacion.trim()
                        }
                        onClick={() =>
                          void actualizarEstado(
                            "Reprogramada"
                          )
                        }
                      >
                        {guardando
                          ? "Guardando..."
                          : "Enviar solicitud"}
                      </button>

                      <button
                        type="button"
                        className="secondary-button"
                        disabled={guardando}
                        onClick={() => {
                          setMostrarReprogramacion(false);
                          setMotivoReprogramacion("");
                          setError("");
                        }}
                      >
                        Cancelar
                      </button>
                    </div>
                  </div>
                )}
              </>
            )}

            {/* ÓRDENES SIN ACCIONES DISPONIBLES */}

            {!puedeIniciar &&
              !puedeFinalizar && (
                <p className="tecnico-helper">
                  Esta orden no tiene cambios
                  de estado disponibles para
                  el técnico.
                </p>
              )}

            {guardando && (
              <p role="status">
                Actualizando el estado
                de la orden...
              </p>
            )}
          </section>

          <p className="tecnico-helper">
            Los cambios quedan registrados
            con la fecha y el usuario que
            realizó la actualización.
          </p>

          {/* RM-03-03: FORMULARIO DE OBSERVACIONES */}
          <section
            className="tecnico-estado-section"
            aria-label="Observaciones y evidencias del servicio"
          >
            <h2>Observaciones y evidencias</h2>
            <p className="tecnico-helper">
              Registre los hallazgos del servicio. Las fotografías son opcionales.
            </p>

            <form
              className="tecnico-reprogramacion"
              onSubmit={(evento) => void guardarObservacion(evento)}
            >
              <label htmlFor="texto-observacion">Observación *</label>
              <textarea
                id="texto-observacion"
                className="tecnico-motivo"
                rows={4}
                maxLength={3000}
                required
                disabled={guardandoObservacion}
                value={textoObservacion}
                onChange={(evento) => setTextoObservacion(evento.target.value)}
                placeholder="Describa los hallazgos del servicio..."
              />
              <p className="tecnico-helper">
                {textoObservacion.length}/3000 caracteres
              </p>

              <label htmlFor="fecha-observacion">Fecha de la observación *</label>
              <input
                id="fecha-observacion"
                type="date"
                className="tecnico-motivo"
                style={{ minHeight: 44 }}
                required
                disabled={guardandoObservacion}
                value={fechaObservacion}
                onChange={(evento) => setFechaObservacion(evento.target.value)}
              />

              <label htmlFor="fotos-observacion">Fotografías (opcional)</label>
              <input
                id="fotos-observacion"
                type="file"
                multiple
                accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp"
                disabled={guardandoObservacion}
                onChange={(evento) => {
                  seleccionarFotografias(evento.target.files);
                  // Permitir volver a elegir el mismo archivo tras un rechazo.
                  evento.target.value = "";
                }}
              />
              <p className="tecnico-helper">
                {FORMATOS_FOTOGRAFIA}. Máximo 5 MB por archivo;
                hasta {MAXIMO_FOTOGRAFIAS_OBSERVACION} fotografías.
              </p>

              {fotografiasObservacion.length > 0 && (
                <ul aria-label="Fotografías seleccionadas">
                  {fotografiasObservacion.map((foto, indice) => (
                    <li key={`${foto.name}-${foto.lastModified}-${indice}`}>
                      <span>{foto.name} ({(foto.size / 1024 / 1024).toFixed(2)} MB)</span>{" "}
                      <button
                        type="button"
                        className="secondary-button"
                        disabled={guardandoObservacion}
                        onClick={() => setFotografiasObservacion((actual) =>
                          actual.filter((_, posicion) => posicion !== indice)
                        )}
                        aria-label={`Quitar ${foto.name}`}
                      >
                        Quitar
                      </button>
                    </li>
                  ))}
                </ul>
              )}

              {errorObservacion && (
                <div className="inline-error" role="alert">
                  {errorObservacion}
                </div>
              )}
              {mensajeObservacion && (
                <div className="tecnico-success" role="status">
                  {mensajeObservacion}
                </div>
              )}

              <div className="tecnico-acciones-formulario">
                <button
                  type="submit"
                  className="primary-button"
                  disabled={guardandoObservacion || !textoObservacion.trim() || !fechaObservacion}
                >
                  {guardandoObservacion ? "Guardando observación..." : "Guardar observación"}
                </button>
              </div>
            </form>
          </section>

          {/* RM-03-03: HISTORIAL DE OBSERVACIONES */}
          <section
            className="tecnico-estado-section"
            aria-label="Historial de observaciones"
          >
            <h2>Historial de observaciones</h2>
            {cargandoObservaciones && <p role="status">Cargando observaciones...</p>}
            {errorHistorial && (
              <div className="inline-error" role="alert">
                {errorHistorial}
                <button
                  type="button"
                  className="secondary-button"
                  onClick={() => void recargarObservaciones()}
                >
                  Reintentar
                </button>
              </div>
            )}
            {!cargandoObservaciones && !errorHistorial && observaciones.length === 0 && (
              <p className="tecnico-helper">Todavía no hay observaciones registradas.</p>
            )}
            {observaciones.length > 0 && (
              <ul style={{ width: "100%", listStyle: "none", padding: 0, margin: 0 }}>
                {observaciones.map((item) => (
                  <li
                    key={item.id}
                    className="tecnico-reprogramacion"
                    style={{ marginBottom: 12, alignItems: "stretch" }}
                  >
                    <strong>{item.autor || "Técnico"}</strong>
                    <span className="tecnico-helper">
                      {fechaAgenda(item.fechaObservacion)} · Registro: {new Date(item.fechaRegistroUtc).toLocaleString("es-CR")}
                    </span>
                    <p style={{ whiteSpace: "pre-wrap", overflowWrap: "anywhere", margin: 0 }}>
                      {item.texto}
                    </p>
                    {item.fotografias.length > 0 && (
                      <div style={{ display: "flex", flexWrap: "wrap", gap: 12 }}>
                        {item.fotografias.map((foto) => {
                          const url = foto.url || obtenerUrlFotoObservacion(ordenId, foto.id);
                          return (
                            <a key={foto.id} href={url} target="_blank" rel="noopener noreferrer" title={foto.nombre}>
                              <img
                                src={url}
                                alt={`Evidencia: ${foto.nombre}`}
                                loading="lazy"
                                style={{ width: 132, height: 100, objectFit: "cover", borderRadius: 8 }}
                              />
                            </a>
                          );
                        })}
                      </div>
                    )}
                  </li>
                ))}
              </ul>
            )}
          </section>

        </article>
      )}
    </div>
  );
}

