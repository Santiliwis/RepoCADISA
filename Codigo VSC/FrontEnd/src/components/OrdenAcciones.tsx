import { useState } from "react";
import { Link } from "react-router-dom";
import { descargarPdfOrden } from "../api/ordenesApi";

interface Props {
  ordenId: number;
}

export function OrdenAcciones({ ordenId }: Props) {
  const [exportando, setExportando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const exportar = async () => {
    setExportando(true);
    setError(null);
    try {
      await descargarPdfOrden(ordenId);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Error inesperado.");
    } finally {
      setExportando(false);
    }
  };

  return (
    <div className="orden-acciones no-print">
      <button type="button" onClick={exportar} disabled={exportando}>
        {exportando ? "Generando PDF…" : "Exportar PDF"}
      </button>
      <Link
        to={`/ordenes/${ordenId}/imprimir`}
        target="_blank"
        rel="noreferrer"
      >
        <button type="button">Imprimir</button>
      </Link>
      {error && <p role="alert" className="error">{error}</p>}
    </div>
  );
}
