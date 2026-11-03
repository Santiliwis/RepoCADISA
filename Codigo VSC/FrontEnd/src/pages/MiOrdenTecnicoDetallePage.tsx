
import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import {
  obtenerDetalleSeguimientoOrden,
  type DetalleSeguimientoOrdenServicio,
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
  const [cargando, setCargando] = useState(true);

  useEffect(() => {
    let activo = true;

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

  const direccion = orden?.direcciones.find(
    (item) => item.direccionID === orden.direccionID
  );

  const telefono = enlaceTelefono(orden?.telefonoContacto);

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
        descripcion="Información del trabajo y acciones permitidas para el técnico."
      />

      {cargando && (
        <p role="status">Cargando detalle...</p>
      )}

      {error && (
        <div role="alert" className="inline-error">
          {error}
        </div>
      )}

      {!cargando && orden && (
        <article className="tecnico-card tecnico-card-detail">
          <div className="tecnico-card-heading">
            <div>
              <strong>
                {orden.clienteNombre || "Cliente sin nombre"}
              </strong>

              <p>
                {fechaAgenda(orden.fechaServicio)} ·{" "}
                {horaAgenda(orden.horaInicio)}
              </p>
            </div>

            <span className={claseEstadoOrden(orden.estado)}>
              {orden.estado || "Sin estado"}
            </span>
          </div>

          <dl className="tecnico-card-data">
            <div>
              <dt>Dirección de servicio</dt>
              <dd>
                {direccion?.descripcion || "No registrada"}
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
                {orden.prioridad || "No registrada"}
              </dd>
            </div>

            <div>
              <dt>Notas del trabajo</dt>
              <dd className="tecnico-notas">
                {orden.observaciones || "Sin notas"}
              </dd>
            </div>
          </dl>

          <section
            className="tecnico-services"
            aria-label="Servicios de la orden"
          >
            <h2>Servicios solicitados</h2>

            {orden.servicios.length === 0 ? (
              <p>Sin servicios registrados</p>
            ) : (
              <ul>
                {orden.servicios.map((servicio) => (
                  <li
                    key={`${servicio.servicioID}-${servicio.codigoServicio}`}
                  >
                    <span>{servicio.nombreServicio}</span>

                    <strong>
                      Cantidad: {servicio.cantidad}
                    </strong>
                  </li>
                ))}
              </ul>
            )}
          </section>

          {telefono && (
            <a
              className="primary-button tecnico-call"
              href={telefono}
            >
              Llamar al cliente
            </a>
          )}

          <p className="tecnico-helper">
            Esta vista es de consulta: no permite
            modificar ni reasignar órdenes.
          </p>
        </article>
      )}
    </div>
  );
}
