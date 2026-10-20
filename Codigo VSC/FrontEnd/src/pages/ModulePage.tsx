import type { ModuleDefinition } from "../modules";

export function ModulePage({ module }: { module: ModuleDefinition }) {
  return (
    <div className="page">
      <div className="page-heading">
        <p className="overline">SGO-CADISA</p>
        <h1>{module.title}</h1>
        <p>{module.description}</p>
      </div>
      <div className="empty-state">
        <h2>Esta sección estará disponible próximamente</h2>
        <p>El equipo está preparando esta función para su uso en CADISA.</p>
      </div>
    </div>
  );
}
