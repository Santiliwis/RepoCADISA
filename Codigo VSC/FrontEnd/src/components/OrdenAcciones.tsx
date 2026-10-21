import { useState } from "react";
import { Link } from "react-router-dom";
import { descargarPdfOrden } from "../api/ordenesApi";

interface Props {
  ordenId: number;
  numeroOrden: string;
}

export function OrdenAcciones({ ordenId, numeroOrden }: Props) {
  const [exportando, setExportando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const exportar = async () => {
    setExportando(true);
    setError(null);
    try {
      await descargarPdfOrden(ordenId, numeroOrden);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Error inesperado.");
    } finally {
      setExportando(false);
    }
  };

  return (
    <div className="orden-acciones no-print">
      <button
        type="button"
        className="secondary-button"
        onClick={() => void exportar()}
        disabled={exportando}
      >
        {exportando ? "Generando PDF…" : "Exportar PDF"}
      </button>
      <Link
        className="secondary-button"
        to={`/ordenes/${ordenId}/imprimir`}
        target="_blank"
        rel="noreferrer"
      >
        Imprimir
      </Link>
      {error && <p role="alert" className="field-error">{error}</p>}
    </div>
  );
}
