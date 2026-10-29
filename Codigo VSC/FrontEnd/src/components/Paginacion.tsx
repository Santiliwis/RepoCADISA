type Props = {
  etiqueta: string;
  pagina: number;
  totalPaginas: number;
  onCambiar: (pagina: number) => void;
  deshabilitado?: boolean;
};

// Paginación común de los listados: Anterior · Página x de y · Siguiente.
export function Paginacion({ etiqueta, pagina, totalPaginas, onCambiar, deshabilitado = false }: Props) {
  const total = Math.max(totalPaginas, 1);
  return (
    <nav className="data-pagination" aria-label={etiqueta}>
      <button
        type="button"
        className="secondary-button"
        onClick={() => onCambiar(pagina - 1)}
        disabled={deshabilitado || pagina <= 1}
      >
        Anterior
      </button>
      <span>Página {pagina} de {total}</span>
      <button
        type="button"
        className="secondary-button"
        onClick={() => onCambiar(pagina + 1)}
        disabled={deshabilitado || pagina >= total}
      >
        Siguiente
      </button>
    </nav>
  );
}
