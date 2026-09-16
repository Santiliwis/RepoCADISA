import type { ModuleDefinition } from "../modules";

export function ModulePage({ module }: { module: ModuleDefinition }) {
  return (
    <div className="content">
      <section className="module-intro">
        <span className="module-number">{module.shortLabel}</span>
        <div>
          <span className="eyebrow">MÓDULO PLANIFICADO</span>
          <h1>{module.title}</h1>
          <p>{module.description}</p>
        </div>
      </section>
      <section className="empty-panel">
        <h2>Funcionalidad pendiente del sprint correspondiente</h2>
        <p>
          La ruta y la navegación ya forman parte de la base principal. Los casos de uso,
          permisos y operaciones se implementarán cuando esta historia sea priorizada.
        </p>
      </section>
    </div>
  );
}
