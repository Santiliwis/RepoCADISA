import type { Availability, SystemStatusResult } from "../types/systemStatus";

const availabilityLabel: Record<Availability, string> = {
  available: "Disponible",
  unavailable: "No disponible",
};

interface SystemStatusPanelProps {
  status: SystemStatusResult;
  isChecking: boolean;
  onRecheck: () => void;
}

export function SystemStatusPanel({ status, isChecking, onRecheck }: SystemStatusPanelProps) {
  return (
    <section className="status-section" aria-labelledby="system-status-title">
      <div className="section-heading">
        <div>
          <span className="eyebrow">ESTADO REAL</span>
          <h2 id="system-status-title">Disponibilidad del ambiente</h2>
        </div>
        <button
          className="secondary-button"
          type="button"
          onClick={onRecheck}
          disabled={isChecking}
        >
          {isChecking ? "Comprobando…" : "Volver a comprobar"}
        </button>
      </div>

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
