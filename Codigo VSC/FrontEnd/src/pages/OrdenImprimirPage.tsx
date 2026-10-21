import { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { obtenerOrden, type OrdenResumen } from "../api/ordenesApi";
import "../orden-impresion.css";

const money = new Intl.NumberFormat("es-CR", {
  style: "currency",
  currency: "CRC",
});

// La API envía la hora local del servicio con desfase cero; formatear en UTC
// evita que el navegador la corra seis horas (mismo criterio que el listado).
const fechaServicio = new Intl.DateTimeFormat("es-CR", {
  dateStyle: "medium",
  timeStyle: "short",
  timeZone: "UTC",
});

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
      <header className="doc-header">
        <div>
          <h1>SGO-CADISA</h1>
          <h2>Orden de servicio</h2>
        </div>
        <div className="doc-meta">
          <p><strong>N.º:</strong> {orden.numero}</p>
          <p>
            <strong>Fecha del servicio:</strong>{" "}
            {fechaServicio.format(new Date(orden.fechaCreacion))}
          </p>
          <p><strong>Estado:</strong> {orden.estado}</p>
        </div>
      </header>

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
                <td className="num">{money.format(s.precioUnitario)}</td>
                <td className="num">{s.impuesto} %</td>
                <td className="num">{money.format(s.total)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>

      {orden.observaciones && (
        <section>
          <h3>Observaciones</h3>
          <p className="pre-wrap">{orden.observaciones}</p>
        </section>
      )}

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
