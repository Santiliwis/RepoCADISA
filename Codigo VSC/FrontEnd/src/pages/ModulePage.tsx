import { PageHeading } from "../components/PageHeading";
import type { ModuleDefinition } from "../modules";

export function ModulePage({ module }: { module: ModuleDefinition }) {
  return (
    <div className="content">
      <PageHeading etiqueta="SGO-CADISA" titulo={module.title} descripcion={module.description} />
      <div className="empty-state">
        <h2>Esta sección estará disponible próximamente</h2>
        <p>El equipo está preparando esta función para su uso en CADISA.</p>
      </div>
    </div>
  );
}
