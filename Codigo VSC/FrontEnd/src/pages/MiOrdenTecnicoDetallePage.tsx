
import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";

import {
  cambiarEstadoOrdenTecnico,
  obtenerDetalleSeguimientoOrden,
  type DetalleSeguimientoOrdenServicio,
  type EstadoOrdenTecnico,
} from "../api/ordenesApi";

import { PageHeading } from "../components/PageHeading";
import { claseEstadoOrden } from "../utils/estadosOrden";

import {
  enlaceTelefono,
  fechaAgenda,
  horaAgenda,
} from "../utils/formatoAgendaTecnico";

import "../styles/mi-agenda-tecnico.css";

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

        </article>
      )}
    </div>
  );
}

