import { useState } from "react";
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

export function AppLayout() {
  const session = useLoaderData() as Session;
  const navigate = useNavigate();
  const location = useLocation();

  const [logoutError, setLogoutError] =
    useState("");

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

  return (
    <div className="app-shell">
      <aside className="sidebar">
        <NavLink
          className="brand"
          to="/"
          aria-label="CADISA, ir al inicio"
        >
          <img
            src="/cadisa-logo.png"
            alt="CADISA, Calidad y Distinción"
          />
        </NavLink>

        <nav
          className="navigation"
          aria-label="Navegación principal"
        >
          <NavLink to="/" end>
            Inicio
          </NavLink>

          {session.role === "Administrador" && (
            <NavLink to="/usuarios" end>
              Usuarios
            </NavLink>
          )}

          {[
            "Administrador",
            "Operaciones",
          ].includes(session.role) && (
            <NavLink to="/clientes">
              Clientes
            </NavLink>
          )}

          {[
            "Administrador",
            "Operaciones",
          ].includes(session.role) && (
            <NavLink to="/servicios">
              Servicios
            </NavLink>
          )}

          <NavLink
            to="/mi-cuenta"
            className={({ isActive }) =>
              isActive ||
              location.pathname.startsWith(
                "/usuarios/cambiar-contraseña"
              )
                ? "active"
                : ""
            }
          >
            Mi cuenta
          </NavLink>
        </nav>

        <div className="sidebar-bottom">
          {session.role === "Administrador" && (
            <NavLink to="/estado">
              Estado del sistema
            </NavLink>
          )}

          <span>SGO-CADISA</span>
        </div>
      </aside>

      <div className="workspace">
        <header className="topbar">
          <div className="mobile-brand">
            CADISA
          </div>

          <div className="account-menu">
            <span>{session.name}</span>
            <small>{session.role}</small>

            <button
              type="button"
              onClick={handleLogout}
            >
              Salir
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
          <Outlet />
        </main>
      </div>
    </div>
  );
}
