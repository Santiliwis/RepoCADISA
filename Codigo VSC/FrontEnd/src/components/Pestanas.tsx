import { useRef, type KeyboardEvent, type ReactNode } from "react";

export type Pestana = {
  id: string;
  titulo: string;
  contenido: ReactNode;
};

type Props = {
  etiqueta: string;
  pestanas: Pestana[];
  activa: string;
  onCambiar: (id: string) => void;
};

// Pestañas accesibles (tablist/tab/tabpanel). Los paneles inactivos se ocultan
// pero no se desmontan, así no se pierde lo escrito en un formulario al cambiar.
export function Pestanas({ etiqueta, pestanas, activa, onCambiar }: Props) {
  const botones = useRef<(HTMLButtonElement | null)[]>([]);

  function moverConTeclado(event: KeyboardEvent<HTMLButtonElement>, indice: number) {
    const destino =
      event.key === "ArrowRight" ? (indice + 1) % pestanas.length
        : event.key === "ArrowLeft" ? (indice - 1 + pestanas.length) % pestanas.length
          : event.key === "Home" ? 0
            : event.key === "End" ? pestanas.length - 1
              : null;

    if (destino === null) return;
    event.preventDefault();
    onCambiar(pestanas[destino].id);
    botones.current[destino]?.focus();
  }

  return (
    <>
      <div className="tabs" role="tablist" aria-label={etiqueta}>
        {pestanas.map((pestana, indice) => (
          <button
            key={pestana.id}
            ref={(boton) => { botones.current[indice] = boton; }}
            type="button"
            role="tab"
            id={`pestana-${pestana.id}`}
            aria-selected={pestana.id === activa}
            aria-controls={`panel-${pestana.id}`}
            tabIndex={pestana.id === activa ? 0 : -1}
            className={pestana.id === activa ? "tab active" : "tab"}
            onClick={() => onCambiar(pestana.id)}
            onKeyDown={(event) => moverConTeclado(event, indice)}
          >
            {pestana.titulo}
          </button>
        ))}
      </div>

      {pestanas.map((pestana) => (
        <div
          key={pestana.id}
          role="tabpanel"
          id={`panel-${pestana.id}`}
          aria-labelledby={`pestana-${pestana.id}`}
          hidden={pestana.id !== activa}
        >
          {pestana.contenido}
        </div>
      ))}
    </>
  );
}
