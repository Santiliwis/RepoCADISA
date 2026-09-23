import { useEffect, useState } from "react";
import { getSystemStatus } from "../api/systemApi";
import { modules } from "../modules";
import { Link } from "react-router-dom";
import type { Availability, SystemStatusState } from "../types/systemStatus";

const availabilityLabel: Record<Availability, string> = {
  available: "Disponible",
  unavailable: "No disponible",
};

export function DashboardPage() {
  const [status, setStatus] = useState<SystemStatusState>({ state: "loading" });

  useEffect(() => {
    const controller = new AbortController();

    getSystemStatus(controller.signal)
      .then((value) => setStatus({ state: "loaded", value }))
      .catch((error: unknown) => {
        if (error instanceof DOMException && error.name === "AbortError") return;
        setStatus({ state: "error" });
      });

    return () => controller.abort();
  }, []);

  return (
    <div className="content">
      <section className="hero">
        <div>
          <span className="eyebrow">BASE DEL SISTEMA</span>
          <h1>Gestión operativa preparada para crecer por incrementos</h1>
          <p>
            Esta versión valida la comunicación entre interfaz, API y base de datos.
            Los procesos funcionales se incorporarán según el orden del sprint.
          </p>
        </div>
      </section>

      <section className="status-section" aria-labelledby="system-status-title">
        <div className="section-heading">
          <div>
            <span className="eyebrow">ESTADO REAL</span>
            <h2 id="system-status-title">Disponibilidad del ambiente</h2>
          </div>
          <button className="secondary-button" type="button" onClick={() => window.location.reload()}>
            Volver a comprobar
          </button>
        </div>

        {status.state === "loading" && <p className="status-message">Comprobando servicios…</p>}
        {status.state === "error" && (
          <div className="notice error" role="alert">
            No fue posible comunicarse con la API. Confirme que el backend esté ejecutándose.
          </div>
        )}
        {status.state === "loaded" && (
          <div className="status-grid">
            <StatusCard label="API" availability={status.value.api} />
            <StatusCard label="Base de datos" availability={status.value.database} />
            <article className="status-card neutral">
              <span>Última comprobación</span>
              <strong>{new Date(status.value.checkedAtUtc).toLocaleString("es-CR")}</strong>
              <small>Hora reportada por el servidor</small>
            </article>
          </div>
        )}
      </section>

      <section className="modules-section" aria-labelledby="modules-title">
        <div className="section-heading">
          <div>
            <span className="eyebrow">ARQUITECTURA FUNCIONAL</span>
            <h2 id="modules-title">Módulos planificados</h2>
          </div>
        </div>
        <div className="module-grid">
          {modules.map((module, index) => (
            <article className="module-card" key={module.path}>
              <span>{String(index + 1).padStart(2, "0")}</span>
              <h3>{module.title}</h3>
              <p>{module.description}</p>
            </article>
          ))}
        </div>
      </section>
    </div>
  );
}

function StatusCard({ label, availability }: { label: string; availability: Availability }) {
  return (
    <article className={`status-card ${availability}`}>
      <span>{label}</span>
      <strong>{availabilityLabel[availability]}</strong>
      <small>{availability === "available" ? "Comprobación correcta" : "Requiere revisión local"}</small>
    </article>
  );
}
