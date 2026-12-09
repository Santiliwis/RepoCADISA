import { isRouteErrorResponse, Link, useRouteError } from "react-router-dom";

export function ErrorPage() {
  const error = useRouteError();

  let codigo = "Error inesperado";
  let detalle = "Ocurrió un problema al cargar esta pantalla. Intente recargar o volver al inicio.";

  if (isRouteErrorResponse(error)) {
    codigo = `Error ${error.status}`;
    if (error.status === 404) {
      detalle = "La página solicitada no existe o fue movida.";
    } else if (error.status === 401 || error.status === 403) {
      detalle = "No cuenta con permisos para acceder a este recurso.";
    }
  }

  return (
    <main className="error-page" role="alert">
      <section className="error-page-card">
        <span className="eyebrow">SGO-CADISA</span>
        <h1>{codigo}</h1>
        <p>{detalle}</p>
        <div className="error-page-actions">
          <button
            type="button"
            className="primary-button"
            onClick={() => window.location.reload()}
          >
            Reintentar
          </button>
          <Link to="/" className="secondary-button">
            Ir al inicio
          </Link>
        </div>
      </section>
    </main>
  );
}
