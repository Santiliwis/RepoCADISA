import { useEffect, useId, useRef, useState } from "react";

export type AccionMenu = {
  etiqueta: string;
  onClick: () => void;
  primaria?: boolean;
  deshabilitada?: boolean;
  titulo?: string;
  ariaLabel?: string;
};

type Props = {
  acciones: AccionMenu[];
  etiquetaMenu: string;
  umbral?: number;
};

// Agrupa acciones secundarias en un menú de tres puntos (⋮) cuando se supera el umbral.
export function MenuAcciones({ acciones, etiquetaMenu, umbral = 3 }: Props) {
  const [abierto, setAbierto] = useState(false);
  const contenedorRef = useRef<HTMLDivElement>(null);
  const menuId = useId();

  useEffect(() => {
    if (!abierto) return;

    function alHacerClicFuera(evento: MouseEvent) {
      if (!contenedorRef.current?.contains(evento.target as Node)) {
        setAbierto(false);
      }
    }

    function alPresionarTecla(evento: KeyboardEvent) {
      if (evento.key === "Escape") {
        setAbierto(false);
      }
    }

    document.addEventListener("mousedown", alHacerClicFuera);
    document.addEventListener("keydown", alPresionarTecla);
    return () => {
      document.removeEventListener("mousedown", alHacerClicFuera);
      document.removeEventListener("keydown", alPresionarTecla);
    };
  }, [abierto]);

  if (acciones.length === 0) {
    return <span className="data-list-sin-acciones">—</span>;
  }

  if (acciones.length <= umbral) {
    return (
      <>
        {acciones.map((accion) => (
          <button
            key={accion.etiqueta}
            type="button"
            className={accion.primaria ? "primary-button" : "secondary-button"}
            onClick={accion.onClick}
            disabled={accion.deshabilitada}
            title={accion.titulo}
            aria-label={accion.ariaLabel}
          >
            {accion.etiqueta}
          </button>
        ))}
      </>
    );
  }

  const visibles = acciones.slice(0, umbral);
  const enMenu = acciones.slice(umbral);

  return (
    <>
      {visibles.map((accion) => (
        <button
          key={accion.etiqueta}
          type="button"
          className={accion.primaria ? "primary-button" : "secondary-button"}
          onClick={accion.onClick}
          disabled={accion.deshabilitada}
          title={accion.titulo}
          aria-label={accion.ariaLabel}
        >
          {accion.etiqueta}
        </button>
      ))}

      <div className="menu-acciones" ref={contenedorRef}>
        <button
          type="button"
          className="secondary-button menu-acciones-boton"
          aria-haspopup="menu"
          aria-expanded={abierto}
          aria-controls={menuId}
          aria-label={etiquetaMenu}
          title={etiquetaMenu}
          onClick={() => setAbierto((actual) => !actual)}
        >
          ⋮
        </button>

        {abierto && (
          <div id={menuId} className="menu-acciones-lista" role="menu" aria-label={etiquetaMenu}>
            {enMenu.map((accion) => (
              <button
                key={accion.etiqueta}
                type="button"
                role="menuitem"
                className="menu-acciones-item"
                disabled={accion.deshabilitada}
                title={accion.titulo}
                onClick={() => {
                  setAbierto(false);
                  accion.onClick();
                }}
              >
                {accion.etiqueta}
              </button>
            ))}
          </div>
        )}
      </div>
    </>
  );
}
