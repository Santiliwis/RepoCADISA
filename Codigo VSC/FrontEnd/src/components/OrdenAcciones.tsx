import { useState } from "react";
import { Link } from "react-router-dom";
import { descargarPdfOrden } from "../api/ordenesApi";
import BotonFactura from "./BotonFactura";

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
    <div className="orden-acciones no-print" style={{ display: "flex", alignItems: "center" }}>
      <button type="button" onClick={exportar} disabled={exportando}>
        {exportando ? "Generando PDF…" : "Exportar PDF"}
      </button>

      <Link
        to={`/ordenes/${ordenId}/imprimir`}
        target="_blank"
        rel="noreferrer"
        style={{ marginLeft: "10px", marginRight: "15px" }} // 👈 Un poco de espacio entre PDF e Imprimir
      >
        <button type="button">Imprimir</button>
      </Link>

      {/* 👇 Separador visual (una línea vertical gris) 👇 */}
      <span
        style={{
          borderLeft: "2px solid #dcdcdc",
          height: "24px",
          marginRight: "15px"
        }}
      />

      {/* 👇 Botón de factura con su propio espacio 👇 */}
      <BotonFactura ordenId={ordenId} />

      {error && <p role="alert" className="error" style={{ marginLeft: "15px" }}>{error}</p>}
    </div>
  );
}
