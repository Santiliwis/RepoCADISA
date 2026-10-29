import { useEffect, useId, useRef, useState, type FormEvent, type ReactNode } from "react";

type Props = {
  etiqueta: string;
  // Campo principal, siempre visible (normalmente la búsqueda por texto).
  children: ReactNode;
  // Filtros secundarios: quedan dentro del menú «Filtros» para no ocupar espacio.
  masFiltros?: ReactNode;
  // Cuántos filtros secundarios tienen valor; se muestra en el botón.
  filtrosActivos?: number;
  // Sin onBuscar los campos filtran al cambiar y no se muestra el botón Buscar.
  onBuscar?: () => void;
  onLimpiar?: () => void;
  puedeLimpiar?: boolean;
};

// Barra de filtros compacta y común a todos los listados: mismos campos, mismo
// orden de botones, Enter para buscar y los filtros secundarios en un menú.
export function BarraFiltros({
  etiqueta,
  children,
  masFiltros,
  filtrosActivos = 0,
  onBuscar,
  onLimpiar,
  puedeLimpiar = true,
}: Props) {
  const [abierto, setAbierto] = useState(false);
  const contenedor = useRef<HTMLFormElement>(null);
  const idPanel = useId();

  useEffect(() => {
    if (!abierto) return;
    const cerrarFuera = (event: MouseEvent) => {
      if (!contenedor.current?.contains(event.target as Node)) setAbierto(false);
    };
    const cerrarConEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") setAbierto(false);
    };
    document.addEventListener("mousedown", cerrarFuera);
    document.addEventListener("keydown", cerrarConEscape);
    return () => {
      document.removeEventListener("mousedown", cerrarFuera);
      document.removeEventListener("keydown", cerrarConEscape);
    };
  }, [abierto]);

  function enviar(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setAbierto(false);
    onBuscar?.();
  }

  return (
    <form ref={contenedor} className="filter-bar" role="search" aria-label={etiqueta} onSubmit={enviar} noValidate>
      <div className="filter-bar-fields">{children}</div>
      <div className="filter-bar-actions">
        {masFiltros && (
          <button
            type="button"
            className={filtrosActivos > 0 ? "secondary-button filter-bar-toggle activo" : "secondary-button filter-bar-toggle"}
            aria-expanded={abierto}
            aria-controls={idPanel}
            onClick={() => setAbierto((valor) => !valor)}
          >
            Filtros
            {filtrosActivos > 0 && (
              <span className="filter-bar-count" aria-label={`${filtrosActivos} activos`}>{filtrosActivos}</span>
            )}
          </button>
        )}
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
      {masFiltros && (
        <div id={idPanel} className="filter-bar-more" hidden={!abierto}>
          {masFiltros}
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
