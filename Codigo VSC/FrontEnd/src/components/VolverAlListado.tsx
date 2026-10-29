type Props = {
  titulo: string;
  onVolver: () => void;
};

// Barra de las vistas de formulario (crear, registrar, editar): vuelve al listado
// de la sección y dice dónde está el usuario. Igual en todas las secciones.
export function VolverAlListado({ titulo, onVolver }: Props) {
  return (
    <div className="mode-bar" role="group" aria-label="Ubicación en la sección">
      <button type="button" className="secondary-button" onClick={onVolver}>
        ‹ Volver al listado
      </button>
      <span aria-current="page">{titulo}</span>
    </div>
  );
}
