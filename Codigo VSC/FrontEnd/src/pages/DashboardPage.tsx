import {
  Link,
  useRouteLoaderData,
} from "react-router-dom";

import type {
  Session,
} from "../api/authApi";

type AreaDeTrabajo = {
  to: string;
  titulo: string;
  descripcion: string;
  roles?: string[];
};

const gestion = ["Administrador", "Operaciones"];

// Mismos roles que la navegación lateral (AppLayout) y que la API.
const areas: AreaDeTrabajo[] = [
  { to: "/ordenes", titulo: "Órdenes", descripcion: "Seguimiento, impresión y asignación de trabajos", roles: [...gestion, "Técnico"] },
  { to: "/agenda", titulo: "Agenda", descripcion: "Disponibilidad y especialidades de técnicos", roles: gestion },
  { to: "/clientes", titulo: "Clientes", descripcion: "Expedientes y datos de contacto", roles: gestion },
  { to: "/servicios", titulo: "Servicios", descripcion: "Catálogo de servicios de limpieza", roles: gestion },
  { to: "/usuarios", titulo: "Usuarios", descripcion: "Cuentas y permisos de acceso", roles: ["Administrador"] },
  { to: "/mi-cuenta", titulo: "Mi cuenta", descripcion: "Contraseña y seguridad del acceso" },
];

export function DashboardPage() {
  const session =
    useRouteLoaderData("app") as Session;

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
        {areas
          .filter((area) => !area.roles || area.roles.includes(session.role))
          .map((area) => (
            <Link
              key={area.to}
              to={area.to}
              className="work-row"
            >
              <span>
                <strong>
                  {area.titulo}
                </strong>

                <small>
                  {area.descripcion}
                </small>
              </span>

              <span aria-hidden="true">
                →
              </span>
            </Link>
          ))}
      </div>
    </div>
  );
}
