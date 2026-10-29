import { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { obtenerOrden, type OrdenResumen } from "../api/ordenesApi";
import { fechaHoraServicio, formatearColones } from "../utils/formato";
import "../styles/orden-impresion.css";

export default function OrdenImprimirPage() {
  const { id } = useParams<{ id: string }>();
  const [orden, setOrden] = useState<OrdenResumen | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!id) return;
    obtenerOrden(id)
      .then(setOrden)
      .catch((e) => setError(e instanceof Error ? e.message : "Error."));
  }, [id]);

  if (error) return <p role="alert" className="doc-error">{error}</p>;
  if (!orden) return <p className="doc-cargando">Cargando…</p>;

  return (
    <article className="documento-orden">
      {/* Mismo diseño que el PDF exportado (QuestPdfOrdenGenerator en el backend). */}
      <header className="doc-header">
        <img className="doc-logo" src="/cadisa-logo.png" alt="CADISA, Calidad y Distinción" />
        <div className="doc-meta">
          <p className="doc-etiqueta">Orden de servicio</p>
          <h1>{orden.numero}</h1>
          <span className="doc-estado">{orden.estado}</span>
        </div>
      </header>
      <div className="doc-franja" aria-hidden="true"><span /><span /><span /></div>

      <section>
        <h3>Servicio</h3>
        <p>
          <strong>Fecha programada:</strong>{" "}
          {fechaHoraServicio(orden.fechaCreacion)}
        </p>
      </section>

      <section>
        <h3>Cliente</h3>
        <p>
          {orden.clienteNombre} — {orden.clienteIdentificacion}
        </p>
        <p><strong>Dirección:</strong> {orden.direccion}</p>
      </section>

      <section>
        <h3>Técnico asignado</h3>
        <p>{orden.tecnico}</p>
      </section>

      <section>
        <h3>Servicios</h3>
        <table className="doc-tabla">
          <thead>
            <tr>
              <th>Código</th>
              <th>Servicio</th>
              <th className="num">Cant.</th>
              <th className="num">Precio</th>
              <th className="num">Impuesto</th>
              <th className="num">Total</th>
            </tr>
          </thead>
          <tbody>
            {orden.servicios.map((s, i) => (
              <tr key={`${s.codigo}-${i}`}>
                <td>{s.codigo}</td>
                <td>{s.nombre}</td>
                <td className="num">{s.cantidad}</td>
                <td className="num">{formatearColones(s.precioUnitario)}</td>
                <td className="num">{s.impuesto} %</td>
                <td className="num">{formatearColones(s.total)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>

      <p className="doc-total">
        <span>Total estimado</span>
        <strong>{formatearColones(orden.servicios.reduce((suma, s) => suma + s.total, 0))}</strong>
      </p>

      {orden.observaciones && (
        <section>
          <h3>Observaciones</h3>
          <p className="pre-wrap">{orden.observaciones}</p>
        </section>
      )}

      <p className="doc-pie">
        <strong>Grupo Empresarial CADISA</strong> · Calidad y Distinción
      </p>

      <footer className="doc-footer no-print">
        <button type="button" onClick={() => window.print()}>
          Imprimir
        </button>
        <button
          type="button"
          onClick={() => window.close()}
          className="secundario"
        >
          Cerrar
        </button>
      </footer>
    </article>
  );
}
