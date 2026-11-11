import { useState } from "react";
import { Link } from "react-router-dom";
import { generarFactura } from "../api/facturacionApi";

type Resultado = { tipo: "exito" | "error"; texto: string };

// RM-07-01 desde el detalle de una orden. El detalle, los abonos y el estado de
// cuenta se atienden en la sección Facturación.
export default function BotonFactura({ ordenId }: { ordenId: number }) {
  const [generando, setGenerando] = useState(false);
  const [resultado, setResultado] = useState<Resultado | null>(null);

  const generar = async () => {
    setGenerando(true);
    setResultado(null);
    try {
      const factura = await generarFactura(ordenId);
      setResultado({
        tipo: "exito",
        texto: factura.yaExistia
          ? factura.mensaje
          : `Factura ${factura.numeroFactura} generada.`,
      });
    } catch (error) {
      setResultado({
        tipo: "error",
        texto: error instanceof Error ? error.message : "No se pudo generar la factura.",
      });
    } finally {
      setGenerando(false);
    }
  };

  return (
    <>
      <button
        type="button"
        className="secondary-button"
        onClick={() => void generar()}
        disabled={generando}
      >
        {generando ? "Generando..." : "Generar factura"}
      </button>

      {resultado && (
        <p
          className={resultado.tipo === "exito" ? "orden-acciones-aviso" : "orden-acciones-aviso error"}
          role={resultado.tipo === "exito" ? "status" : "alert"}
        >
          {resultado.texto}{" "}
          {resultado.tipo === "exito" && <Link to="/facturacion">Ver en Facturación</Link>}
        </p>
      )}
    </>
  );
}
