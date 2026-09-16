import { NavLink, Outlet } from "react-router-dom";
import { modules } from "../modules";

export function AppLayout() {
  return (
    <div className="app-shell">
      <aside className="sidebar">
        <NavLink className="brand" to="/" aria-label="Ir al inicio">
          <span className="brand-mark" aria-hidden="true">C</span>
          <span>
            <strong>SGO-CADISA</strong>
            <small>Gestión operativa</small>
          </span>
        </NavLink>

        <nav className="navigation" aria-label="Módulos del sistema">
          <NavLink className={({ isActive }) => `nav-item${isActive ? " active" : ""}`} to="/" end>
            <span className="nav-code" aria-hidden="true">IN</span>
            Inicio
          </NavLink>
          {modules.map((module) => (
            <NavLink
              className={({ isActive }) => `nav-item${isActive ? " active" : ""}`}
              key={module.path}
              to={module.path}
            >
              <span className="nav-code" aria-hidden="true">{module.shortLabel}</span>
              {module.title}
            </NavLink>
          ))}
        </nav>

        <p className="sidebar-note">Base técnica del primer incremento</p>
      </aside>

      <main className="workspace">
        <header className="topbar">
          <div>
            <strong>Grupo Empresarial CADISA</strong>
            <span>Ambiente local de desarrollo</span>
          </div>
        </header>
        <Outlet />
      </main>
    </div>
  );
}
