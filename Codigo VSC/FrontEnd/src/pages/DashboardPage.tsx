
import {
  Link,
  useRouteLoaderData,
} from "react-router-dom";

import type {
  Session,
} from "../api/authApi";

import { Icon, type IconName } from "../components/Icon";
import { saludoSegunHora } from "../utils/saludo";
import { ROLES_FACTURACION } from "../utils/roles";

type AreaDeTrabajo = {
  to: string;
  titulo: string;
  descripcion: string;
  icono: IconName;
  roles?: string[];
};

const gestion = ["Administrador", "Operaciones"];

// Mismos roles que la navegación lateral (AppLayout) y que la API.
const areas: AreaDeTrabajo[] = [
  {
    to: "/ordenes",
    titulo: "Órdenes",
    descripcion: "Seguimiento, impresión y asignación de trabajos",
    icono: "orders",
    roles: [...gestion, "Técnico"],
  },
  {
    to: "/agenda",
    titulo: "Agenda",
    descripcion: "Disponibilidad y especialidades de técnicos",
    icono: "calendar",
    roles: gestion,
  },
  {
    to: "/mi-agenda",
    titulo: "Mi agenda",
    descripcion: "Mis órdenes asignadas y datos del trabajo",
    icono: "calendar",
    roles: ["Técnico"],
  },
  {
    to: "/clientes",
    titulo: "Clientes",
    descripcion: "Expedientes y datos de contacto",
    icono: "clients",
    roles: gestion,
  },
  {
    to: "/servicios",
    titulo: "Servicios",
    descripcion: "Catálogo de servicios de limpieza",
    icono: "services",
    roles: gestion,
  },
  {
    to: "/facturacion",
    titulo: "Facturación",
    descripcion: "Facturas, abonos y estados de cuenta",
    icono: "orders",
    roles: ROLES_FACTURACION,
  },
  {
    to: "/usuarios",
    titulo: "Usuarios",
    descripcion: "Cuentas y permisos de acceso",
    icono: "users",
    roles: ["Administrador"],
  },
  {
    to: "/mi-cuenta",
    titulo: "Mi cuenta",
    descripcion: "Contraseña y seguridad del acceso",
    icono: "account",
  },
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
          {saludoSegunHora(new Date().getHours())},{" "}
          {session.name.split(" ")[0]}
        </h1>

        <p>
          Seleccione el área en la que
          va a trabajar.
        </p>
      </div>

      <div className="area-grid">
        {areas
          .filter(
            (area) =>
              !area.roles ||
              area.roles.includes(session.role)
          )
          .map((area) => (
            <Link
              key={area.to}
              to={area.to}
              className="area-card"
            >
              <span className="area-card-icon">
                <Icon
                  name={area.icono}
                  size={24}
                />
              </span>

              <strong>
                {area.titulo}
              </strong>

              <small>
                {area.descripcion}
              </small>

              <span
                className="area-card-arrow"
                aria-hidden="true"
              >
                →
              </span>
            </Link>
          ))}
      </div>
    </div>
  );
}
