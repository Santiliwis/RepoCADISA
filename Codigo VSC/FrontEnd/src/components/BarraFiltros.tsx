import type { FormEvent, ReactNode } from "react";

type Props = {
  etiqueta: string;
  children: ReactNode;
  // Sin onBuscar los campos filtran al cambiar y no se muestra el botón Buscar.
  onBuscar?: () => void;
  onLimpiar?: () => void;
  puedeLimpiar?: boolean;
};

// Barra de filtros compacta y común a todos los listados (órdenes, servicios,
// facturación): mismos campos, mismo orden de botones y Enter para buscar.
export function BarraFiltros({ etiqueta, children, onBuscar, onLimpiar, puedeLimpiar = true }: Props) {
  function enviar(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    onBuscar?.();
  }

  return (
    <form className="filter-bar" role="search" aria-label={etiqueta} onSubmit={enviar} noValidate>
      <div className="filter-bar-fields">{children}</div>
      {(onBuscar || onLimpiar) && (
        <div className="filter-bar-actions">
          {onLimpiar && (
            <button type="button" className="secondary-button" onClick={onLimpiar} disabled={!puedeLimpiar}>
              Limpiar
            </button>
          )}
          {onBuscar && (
            <button type="submit" className="primary-button">
              Buscar
            </button>
          )}
        </div>
      )}
    </form>
  );
}

type CampoProps = {
  id: string;
  etiqueta: string;
  ancho?: "corto" | "largo";
  children: ReactNode;
};

export function CampoFiltro({ id, etiqueta, ancho, children }: CampoProps) {
  return (
    <div className={ancho ? `filter-bar-field ${ancho}` : "filter-bar-field"}>
      <label htmlFor={id}>{etiqueta}</label>
      {children}
    </div>
  );
}
