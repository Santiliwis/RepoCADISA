import { useEffect, useState, useSyncExternalStore } from "react";
import {
  NavLink,
  Outlet,
  useLoaderData,
  useLocation,
  useNavigate,
} from "react-router-dom";

import {
  logout,
  type Session,
} from "../api/authApi";
import { Icon, type IconName } from "./Icon";

interface NavItem {
  to: string;
  label: string;
  icon: IconName;
  end?: boolean;
  roles?: string[];
  alsoActiveOn?: string;
}

const gestion = ["Administrador", "Operaciones"];

const navItems: NavItem[] = [
  { to: "/", label: "Inicio", icon: "home", end: true },
  { to: "/usuarios", label: "Usuarios", icon: "users", end: true, roles: ["Administrador"] },
  { to: "/clientes", label: "Clientes", icon: "clients", roles: gestion },
  { to: "/servicios", label: "Servicios", icon: "services", roles: gestion },
  { to: "/ordenes", label: "Órdenes", icon: "orders", roles: gestion },
  // 👇 MOVIDO AQUÍ ABAJO 👇
  { to: "/facturacion", label: "Facturación", icon: "orders", roles: ["Administrador"] },
  { to: "/mi-cuenta", label: "Mi cuenta", icon: "account", alsoActiveOn: "/usuarios/cambiar-contraseña" },
];

const extraTitles: Record<string, string> = {
  "/estado": "Estado del sistema",
  "/usuarios/cambiar-contraseña": "Cambiar contraseña",
  "/facturacion": "Facturación",
};

const compactQuery = "(max-width: 900px)";
const collapsedKey = "cadisa.sidebar.collapsed";

function subscribeCompact(onChange: () => void) {
  const query = window.matchMedia?.(compactQuery);
  query?.addEventListener("change", onChange);
  return () => query?.removeEventListener("change", onChange);
}

function useCompactLayout() {
  return useSyncExternalStore(
    subscribeCompact,
    () => window.matchMedia?.(compactQuery).matches ?? false,
    () => false,
  );
}

function readCollapsed() {
  try {
    return localStorage.getItem(collapsedKey) === "1";
  } catch {
    return false;
  }
}

function pageTitle(pathname: string) {
  const path = decodeURIComponent(pathname);

  if (extraTitles[path]) {
    return extraTitles[path];
  }

  const item = navItems
    .filter((nav) => nav.to !== "/" && path.startsWith(nav.to))
    .sort((a, b) => b.to.length - a.to.length)[0];

  return item?.label ?? "Inicio";
}

function initials(name: string) {
  return name
    .split(" ")
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0].toUpperCase())
    .join("");
}

export function AppLayout() {
  const session = useLoaderData() as Session;
  const navigate = useNavigate();
  const location = useLocation();
  const compact = useCompactLayout();

  const [collapsed, setCollapsed] = useState(readCollapsed);
  const [menuOpen, setMenuOpen] = useState(false);
  const [logoutError, setLogoutError] = useState("");

  const drawerOpen = compact && menuOpen;
  const railCollapsed = !compact && collapsed;
  const currentPath = decodeURIComponent(location.pathname);

  useEffect(() => {
    if (!drawerOpen) {
      return;
    }

    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        setMenuOpen(false);
      }
    };

    window.addEventListener("keydown", closeOnEscape);

    return () =>
      window.removeEventListener("keydown", closeOnEscape);
  }, [drawerOpen]);

  function toggleNavigation() {
    if (compact) {
      setMenuOpen((open) => !open);
      return;
    }

    setCollapsed((actual) => {
      try {
        localStorage.setItem(
          collapsedKey,
          actual ? "0" : "1"
        );
      } catch {
        // La preferencia es opcional.
      }

      return !actual;
    });
  }

  async function handleLogout() {
    try {
      await logout();

      navigate(
        "/iniciar-sesion",
        { replace: true }
      );
    } catch {
      setLogoutError(
        "No se pudo cerrar la sesión. Intente de nuevo."
      );
    }
  }

  function linkClass(item: NavItem) {
    return (
      { isActive }: { isActive: boolean }
    ) =>
      isActive ||
        (
          item.alsoActiveOn &&
          currentPath.startsWith(
            item.alsoActiveOn
          )
        )
        ? "nav-link active"
        : "nav-link";
  }

  const visibleItems =
    navItems.filter(
      (item) =>
        !item.roles ||
        item.roles.includes(session.role)
    );

  return (
    <div
      className={
        railCollapsed
          ? "app-shell collapsed"
          : "app-shell"
      }
    >
      <aside
        id="barra-lateral"
        className={
          drawerOpen
            ? "sidebar open"
            : "sidebar"
        }
        inert={compact && !menuOpen}
      >
        <NavLink
          className="brand"
          to="/"
          aria-label="CADISA, ir al inicio"
          onClick={() =>
            setMenuOpen(false)
          }
        >
          <img
            className="brand-logo"
            src="/cadisa-logo.png"
            alt="CADISA, Calidad y Distinción"
          />

          <img
            className="brand-mark"
            src="/cadisa-mark.png"
            alt=""
          />
        </NavLink>

        <button
          type="button"
          className="icon-button sidebar-close"
          onClick={() =>
            setMenuOpen(false)
          }
          aria-label="Cerrar menú"
        >
          <Icon name="close" />
        </button>

        <nav
          className="navigation"
          aria-label="Navegación principal"
        >
          {visibleItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              className={linkClass(item)}
              title={
                railCollapsed
                  ? item.label
                  : undefined
              }
              onClick={() =>
                setMenuOpen(false)
              }
            >
              <Icon name={item.icon} />

              <span className="nav-label">
                {item.label}
              </span>
            </NavLink>
          ))}
        </nav>

        <div className="sidebar-bottom">
          {session.role === "Administrador" && (
            <NavLink
              to="/estado"
              className={linkClass({
                to: "/estado",
                label: "Estado del sistema",
                icon: "status",
              })}
              title={
                railCollapsed
                  ? "Estado del sistema"
                  : undefined
              }
              onClick={() =>
                setMenuOpen(false)
              }
            >
              <Icon name="status" />

              <span className="nav-label">
                Estado del sistema
              </span>
            </NavLink>
          )}

          <span className="sidebar-version">
            SGO-CADISA
          </span>
        </div>
      </aside>

      {drawerOpen && (
        <button
          type="button"
          className="sidebar-backdrop"
          onClick={() =>
            setMenuOpen(false)
          }
          aria-label="Cerrar menú"
          tabIndex={-1}
        />
      )}

      <div className="workspace">
        <header className="topbar">
          <button
            type="button"
            className="icon-button"
            onClick={toggleNavigation}
            aria-controls="barra-lateral"
            aria-expanded={
              compact
                ? menuOpen
                : !collapsed
            }
            aria-label={
              compact
                ? "Abrir menú"
                : collapsed
                  ? "Expandir barra lateral"
                  : "Contraer barra lateral"
            }
          >
            <Icon
              name={
                compact
                  ? "menu"
                  : "sidebar"
              }
            />
          </button>

          <img
            className="topbar-mark"
            src="/cadisa-mark.png"
            alt=""
          />

          <div className="topbar-title">
            <span>SGO-CADISA</span>

            <strong>
              {pageTitle(
                location.pathname
              )}
            </strong>
          </div>

          <div className="account-menu">
            <span
              className="avatar"
              aria-hidden="true"
            >
              {initials(session.name)}
            </span>

            <span className="account-text">
              <strong>
                {session.name}
              </strong>

              <small>
                {session.role}
              </small>
            </span>

            <button
              type="button"
              className="logout-button"
              onClick={handleLogout}
            >
              <Icon
                name="logout"
                size={18}
              />

              <span className="logout-label">
                Salir
              </span>
            </button>
          </div>
        </header>

        {logoutError && (
          <p
            className="inline-error"
            role="alert"
          >
            {logoutError}
          </p>
        )}

        <main className="content">
          <div
            className="page-transition"
            key={location.pathname}
          >
            <Outlet />
          </div>
        </main>
      </div>
    </div>
  );
}
