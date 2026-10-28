/* eslint-disable @typescript-eslint/no-explicit-any */
import { useEffect, useState } from "react";

export default function FacturacionPanel() {
  const [facturas, setFacturas] = useState<any[]>([]);
  const [estadoFiltro, setEstadoFiltro] = useState("");

  const [clienteId, setClienteId] = useState("");
  const [estadoCuenta, setEstadoCuenta] = useState<any>(null);

  // 👇 NUEVO ESTADO PARA EL MENSAJE DE ERROR 👇
  const [errorEstadoCuenta, setErrorEstadoCuenta] = useState("");

  useEffect(() => {
    let activo = true;
    const query = estadoFiltro ? `?estado=${encodeURIComponent(estadoFiltro)}` : "";
    void fetch(`/api/facturacion/facturas${query}`, { credentials: "include" })
      .then(async (res) => {
        if (activo && res.ok) setFacturas(await res.json());
      })
      .catch(() => undefined);
    return () => {
      activo = false;
    };
  }, [estadoFiltro]);

  const cargarEstadoCuenta = async () => {
    setErrorEstadoCuenta(""); // Limpiamos errores anteriores
    setEstadoCuenta(null);    // Limpiamos la tabla anterior

    if (!clienteId) {
      setErrorEstadoCuenta("Por favor, ingrese un ID de cliente.");
      return;
    }

    try {
      const res = await fetch(`/api/facturacion/estado-cuenta/${clienteId}`, { credentials: "include" });

      if (res.ok) {
        setEstadoCuenta(await res.json());
      } else {
        // 👇 EN VEZ DE ALERT, MOSTRAMOS EL ERROR EN PANTALLA 👇
        setErrorEstadoCuenta("No se encontró el estado de cuenta para este cliente. Verifique el ID.");
      }
    } catch {
      setErrorEstadoCuenta("Error de conexión al buscar el estado de cuenta.");
    }
  };

  return (
    <section className="client-panel">
      <div className="client-panel-heading">
        <span className="eyebrow">ADMINISTRACIÓN</span>
        <h2>Facturación y Saldos</h2>
        <p>Consulte el historial de facturas y el estado de cuenta de los clientes.</p>
      </div>

      {/* FILTRO POR ESTADO (Criterio 1) */}
      <div className="order-filters-card">
        <div className="order-filters-header">
          <h3>Filtros de búsqueda</h3>
          <p>Filtre las facturas por su estado actual</p>
        </div>

        <div className="order-filters-grid">
          <div className="order-filter-field">
            <label htmlFor="filtroEstado">Estado de la Factura</label>
            <select
              id="filtroEstado"
              value={estadoFiltro}
              onChange={(e) => setEstadoFiltro(e.target.value)}
            >
              <option value="">Todas</option>
              <option value="Pendiente">Pendiente</option>
              <option value="Abonada">Abonada</option>
              <option value="Pagada">Pagada</option>
            </select>
          </div>
        </div>
      </div>

      <div className="order-list-toolbar">
        <span>{facturas.length} {facturas.length === 1 ? "factura" : "facturas"}</span>
      </div>

      {/* TABLA DE FACTURAS */}
      <div className="table-scroll" style={{ marginBottom: "3rem" }}>
        <table className="order-list-table">
          <thead>
            <tr>
              <th>Cliente</th>
              <th>Número</th>
              <th>Emisión</th>
              <th>Vencimiento</th>
              <th>Total</th>
              <th>Abonado</th>
              <th>Saldo</th>
              <th>Estado</th>
            </tr>
          </thead>
          <tbody>
            {facturas.map((f) => (
              <tr key={f.facturaID}>
                <td>{f.clienteNombre}</td>
                <td><strong>{f.numeroFactura}</strong></td>
                <td>{new Date(f.fechaEmision).toLocaleDateString()}</td>
                <td>{f.fechaVencimiento ? new Date(f.fechaVencimiento).toLocaleDateString() : "-"}</td>
                <td>₡{f.total}</td>
                <td>₡{f.abonado}</td>
                <td><strong>₡{f.saldoPendiente}</strong></td>
                <td>
                  <span className="order-state-pill">{f.estado}</span>
                </td>
              </tr>
            ))}
            {facturas.length === 0 && (
              <tr>
                <td colSpan={8} style={{ textAlign: "center", padding: "2rem" }}>
                  No hay facturas que coincidan con el filtro.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>

      {/* ESTADO DE CUENTA (Criterio 2) */}
      <div className="form-section-title">
        <h3>Estado de Cuenta por Cliente</h3>
      </div>

      <div className="client-search-form order-search-form" style={{ marginBottom: "1rem" }}>
        <div className="form-field search-field">
          <label htmlFor="clienteIdInput">ID del Cliente</label>
          <input
            id="clienteIdInput"
            type="number"
            placeholder="Ej: 1"
            value={clienteId}
            onChange={(e) => setClienteId(e.target.value)}
          />
        </div>
        <div className="search-actions">
          <button className="primary-button" onClick={cargarEstadoCuenta}>
            Consultar
          </button>
        </div>
      </div>

      {/* 👇 AQUÍ SE MUESTRA EL ERROR ESTILIZADO 👇 */}
      {errorEstadoCuenta && (
        <div className="inline-error" role="alert" style={{ marginBottom: "1.5rem" }}>
          {errorEstadoCuenta}
        </div>
      )}

      {estadoCuenta && (
        <div className="order-detail-content" style={{ marginTop: "1rem" }}>
          <div className="order-detail-facts" style={{ marginBottom: "1.5rem" }}>
            <div>
              <span>Cliente</span>
              <strong>{estadoCuenta.clienteNombre}</strong>
            </div>
            <div>
              <span>Saldo Total Actual</span>
              <strong style={{ color: estadoCuenta.saldoTotal > 0 ? "var(--cadisa-danger, #d32f2f)" : "var(--cadisa-success, #388e3c)" }}>
                ₡{estadoCuenta.saldoTotal}
              </strong>
            </div>
          </div>

          <div className="table-scroll">
            <table className="order-list-table">
              <thead>
                <tr>
                  <th>Fecha</th>
                  <th>Documento</th>
                  <th>Tipo</th>
                  <th>Cargo</th>
                  <th>Abono</th>
                  <th>Saldo Acumulado</th>
                </tr>
              </thead>
              <tbody>
                {estadoCuenta.movimientos.map((m: any, i: number) => (
                  <tr key={i}>
                    <td>{new Date(m.fecha).toLocaleDateString()}</td>
                    <td>{m.documento}</td>
                    <td>
                      <span className={`order-state-pill ${m.tipo === 'Factura' ? 'is-warning' : 'is-success'}`}>
                        {m.tipo}
                      </span>
                    </td>
                    <td>{m.cargo > 0 ? `₡${m.cargo}` : "-"}</td>
                    <td>{m.abono > 0 ? `₡${m.abono}` : "-"}</td>
                    <td><strong>₡{m.saldoAcumulado}</strong></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </section>
  );
}
