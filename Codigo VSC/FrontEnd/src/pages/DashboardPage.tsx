import {
  Link,
  useRouteLoaderData,
} from "react-router-dom";

import type {
  Session,
} from "../api/authApi";

export function DashboardPage() {
  const session =
    useRouteLoaderData("app") as Session;

  const puedeGestionar =
    [
      "Administrador",
      "Operaciones",
    ].includes(session.role);

  return (
    <div className="page">
      <div className="page-heading">
        <p className="overline">
          GESTIÓN OPERATIVA
        </p>

        <h1>
          Buen día,{" "}
          {session.name.split(" ")[0]}
        </h1>

        <p>
          Seleccione el área en la que
          va a trabajar.
        </p>
      </div>

      <div className="work-list">
        {puedeGestionar && (
          <Link
            to="/clientes"
            className="work-row"
          >
            <span>
              <strong>
                Clientes
              </strong>

              <small>
                Expedientes y datos de contacto
              </small>
            </span>

            <span aria-hidden="true">
              →
            </span>
          </Link>
        )}

        {puedeGestionar && (
          <Link
            to="/servicios"
            className="work-row"
          >
            <span>
              <strong>
                Servicios
              </strong>

              <small>
                Catálogo de servicios de limpieza
              </small>
            </span>

            <span aria-hidden="true">
              →
            </span>
          </Link>
        )}

        {session.role ===
          "Administrador" && (
          <Link
            to="/usuarios"
            className="work-row"
          >
            <span>
              <strong>
                Usuarios
              </strong>

              <small>
                Cuentas y permisos de acceso
              </small>
            </span>

            <span aria-hidden="true">
              →
            </span>
          </Link>
        )}

        <Link
          to="/mi-cuenta"
          className="work-row"
        >
          <span>
            <strong>
              Mi cuenta
            </strong>

            <small>
              Contraseña y seguridad del acceso
            </small>
          </span>

          <span aria-hidden="true">
            →
          </span>
        </Link>
      </div>
    </div>
  );
}