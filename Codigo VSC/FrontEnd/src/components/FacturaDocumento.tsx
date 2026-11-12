import { useState } from "react";
import { descargarPdfFactura, type FacturaDetalle } from "../api/facturacionApi";
import { claseEstado } from "../utils/estadosOrden";
import { fechaInstanteLegible, formatearColones } from "../utils/formato";

type Props = {
  factura: FacturaDetalle;
  onCerrar: () => void;
};

// Vista de la factura interna con el mismo diseño que su PDF (RM-07-01).
export function FacturaDocumento({ factura, onCerrar }: Props) {
  const [descargando, setDescargando] = useState(false);
  const [error, setError] = useState("");

  const descargar = async () => {
    setDescargando(true);
    setError("");
    try {
      await descargarPdfFactura(factura.facturaID, factura.numeroFactura);
    } catch (e) {
      setError(e instanceof Error ? e.message : "No se pudo generar el PDF de la factura.");
    } finally {
      setDescargando(false);
    }
  };

  return (
    <div className="modal-backdrop" onClick={onCerrar}>
      <div
        className="modal-panel factura-doc"
        role="dialog"
        aria-modal="true"
        aria-labelledby="titulo-factura"
        onClick={(evento) => evento.stopPropagation()}
        onKeyDown={(evento) => {
          if (evento.key === "Escape") onCerrar();
        }}
      >
        <header className="factura-doc-encabezado">
          <img src="/cadisa-logo.png" alt="CADISA, Calidad y Distinción" />
          <div className="factura-doc-numero">
            <span>Factura interna</span>
            <h3 id="titulo-factura">{factura.numeroFactura}</h3>
            <span className={claseEstado(factura.estado)}>{factura.estado}</span>
          </div>
        </header>

        <div className="factura-doc-franja" aria-hidden="true"><span /><span /><span /></div>

        <section className="factura-doc-tarjetas">
          <div>
            <h4>Cliente</h4>
            <strong>{factura.clienteNombre}</strong>
            {factura.clienteIdentificacion && <p>Identificación: {factura.clienteIdentificacion}</p>}
          </div>
          <div>
            <h4>Documento</h4>
            <dl>
              <div><dt>Orden</dt><dd>{factura.numeroOrden || "—"}</dd></div>
              <div><dt>Emisión</dt><dd>{fechaInstanteLegible(factura.fechaEmision)}</dd></div>
              <div><dt>Vencimiento</dt><dd>{fechaInstanteLegible(factura.fechaVencimiento)}</dd></div>
            </dl>
          </div>
        </section>

        <table className="factura-doc-tabla">
          <thead>
            <tr>
              <th>Descripción</th>
              <th className="num">Cant.</th>
              <th className="num">Precio unitario</th>
              <th className="num">Subtotal</th>
            </tr>
          </thead>
          <tbody>
            {factura.detalles.map((linea, i) => (
              <tr key={`${linea.descripcion}-${i}`}>
                <td>{linea.descripcion}</td>
                <td className="num">{linea.cantidad}</td>
                <td className="num">{formatearColones(linea.precioUnitario)}</td>
                <td className="num">{formatearColones(linea.subtotalLinea)}</td>
              </tr>
            ))}
          </tbody>
        </table>

        <dl className="factura-doc-totales">
          <div><dt>Subtotal</dt><dd>{formatearColones(factura.subtotal)}</dd></div>
          <div><dt>Impuestos</dt><dd>{formatearColones(factura.impuestos)}</dd></div>
          <div className="factura-doc-total"><dt>Total</dt><dd>{formatearColones(factura.total)}</dd></div>
          <div><dt>Abonado</dt><dd>{formatearColones(factura.abonado)}</dd></div>
          <div className="factura-doc-saldo"><dt>Saldo pendiente</dt><dd>{formatearColones(factura.saldoPendiente)}</dd></div>
        </dl>

        <section className="factura-doc-pagos" aria-label="Pagos y abonos">
          <h4>Pagos y abonos</h4>
          {factura.pagos.length === 0 ? (
            <p>Todavía no hay pagos registrados.</p>
          ) : (
            <ul>
              {factura.pagos.map((pago, i) => (
                <li key={`${pago.referencia}-${i}`}>
                  <span>{fechaInstanteLegible(pago.fecha)} · {pago.medioPago} · {pago.referencia}</span>
                  <strong>{formatearColones(pago.monto)}</strong>
                </li>
              ))}
            </ul>
          )}
        </section>

        {error && <div className="inline-error separado" role="alert">{error}</div>}

        <div className="modal-acciones">
          <button type="button" className="secondary-button" onClick={onCerrar}>
            Cerrar
          </button>
          <button type="button" className="primary-button" onClick={() => void descargar()} disabled={descargando} autoFocus>
            {descargando ? "Generando PDF…" : "Descargar PDF"}
          </button>
        </div>
      </div>
    </div>
  );
}
