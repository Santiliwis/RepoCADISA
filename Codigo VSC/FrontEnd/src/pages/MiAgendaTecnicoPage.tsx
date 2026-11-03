
import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import {
  obtenerMiAgendaTecnico,
  type MiAgendaTecnico,
  type MiOrdenTecnico,
} from "../api/ordenesApi";
import { PageHeading } from "../components/PageHeading";
import { claseEstadoOrden } from "../utils/estadosOrden";
import {
  enlaceTelefono,
  fechaAgenda,
  horaAgenda,
} from "../utils/formatoAgendaTecnico";
import "../styles/mi-agenda-tecnico.css";

function TarjetaOrden({ orden }: { orden: MiOrdenTecnico }) {
  const telefono = enlaceTelefono(orden.telefonoContacto);

  return (
    <article className="tecnico-card">
      <div className="tecnico-card-heading">
        <div>
          <strong>{orden.numeroOrden}</strong>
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
          <dt>Dirección</dt>
          <dd>{orden.direccion || "No registrada"}</dd>
        </div>

        <div>
          <dt>Cliente</dt>
          <dd>{orden.clienteNombre || "No registrado"}</dd>
        </div>

        <div>
          <dt>Contacto</dt>
          <dd>
            {telefono ? (
              <a href={telefono}>
                {orden.telefonoContacto}
              </a>
            ) : (
              orden.telefonoContacto ||
              "Sin teléfono registrado"
            )}
          </dd>
        </div>

        <div>
          <dt>Servicios</dt>
          <dd>
            {orden.servicios.length > 0
              ? orden.servicios
                  .map(
                    (servicio) =>
                      `${servicio.nombreServicio} (${servicio.cantidad})`
                  )
                  .join(", ")
              : "Sin servicios registrados"}
          </dd>
        </div>

        <div>
          <dt>Notas</dt>
          <dd className="tecnico-notas">
            {orden.observaciones || "Sin notas"}
          </dd>
        </div>
      </dl>

      <Link
        className="secondary-button tecnico-detalle-link"
        to={`/mi-agenda/${orden.ordenCompletaID}`}
      >
        Ver detalle de la orden
      </Link>
    </article>
  );
}

export function MiAgendaTecnicoPage() {
  const [pagina, setPagina] = useState(1);

  const [datos, setDatos] =
    useState<MiAgendaTecnico | null>(null);

  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let activo = true;

    obtenerMiAgendaTecnico(pagina)
      .then((respuesta) => {
        if (activo) {
          setDatos(respuesta);
        }
      })
      .catch((causa: unknown) => {
        if (activo) {
          setError(
            causa instanceof Error
              ? causa.message
              : "No fue posible cargar la agenda."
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
  }, [pagina]);

  function irPagina(nuevaPagina: number) {
    setError("");
    setCargando(true);
    setDatos(null);
    setPagina(nuevaPagina);
  }

  return (
    <div className="content mi-agenda-page">
      <PageHeading
        etiqueta="TÉCNICOS EN CAMPO"
        titulo="Mi agenda"
        descripcion="Consulte los trabajos que tiene asignados y sus datos de contacto."
      />

      {error && (
        <div className="inline-error" role="alert">
          {error}
        </div>
      )}

      {cargando && (
        <p role="status">
          Cargando órdenes asignadas...
        </p>
      )}

      {!cargando && datos?.ordenes.length === 0 && (
        <p className="tecnico-empty">
          No tiene órdenes asignadas en esta página.
        </p>
      )}

      {!cargando && datos && (
        <>
          <p className="tecnico-total">
            {datos.totalRegistros} órdenes asignadas
          </p>

          <div className="tecnico-cards">
            {datos.ordenes.map((orden) => (
              <TarjetaOrden
                key={orden.ordenCompletaID}
                orden={orden}
              />
            ))}
          </div>

          {datos.totalPaginas > 1 && (
            <nav
              className="tecnico-pagination"
              aria-label="Páginas de órdenes"
            >
              <button
                type="button"
                className="secondary-button"
                disabled={pagina === 1}
                onClick={() => irPagina(pagina - 1)}
              >
                Anterior
              </button>

              <span>
                Página {datos.pagina} de{" "}
                {datos.totalPaginas}
              </span>

              <button
                type="button"
                className="secondary-button"
                disabled={
                  pagina >= datos.totalPaginas
                }
                onClick={() => irPagina(pagina + 1)}
              >
                Siguiente
              </button>
            </nav>
          )}
        </>
      )}
    </div>
  );
}
