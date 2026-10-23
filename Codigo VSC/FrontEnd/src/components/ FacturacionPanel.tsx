/* eslint-disable @typescript-eslint/no-explicit-any */
import { useEffect, useState } from "react";

export default function FacturacionPanel() {
  const [facturas, setFacturas] = useState<any[]>([]);
  const [estadoFiltro, setEstadoFiltro] = useState("");

  const [clienteId, setClienteId] = useState("");
  const [estadoCuenta, setEstadoCuenta] = useState<any>(null);

  useEffect(() => {
    cargarFacturas();
  }, [estadoFiltro]);

  const cargarFacturas = async () => {
    const query = estadoFiltro ? `?estado=${estadoFiltro}` : "";
    const res = await fetch(`/api/facturacion/facturas${query}`, { credentials: "include" });
    if (res.ok) setFacturas(await res.json());
  };

  const cargarEstadoCuenta = async () => {
    if (!clienteId) return;
    const res = await fetch(`/api/facturacion/estado-cuenta/${clienteId}`, { credentials: "include" });
    if (res.ok) {
      setEstadoCuenta(await res.json());
    } else {
      alert("No se encontró el estado de cuenta.");
    }
  };

  return (
    <div style={{ padding: 20 }}>
      <h2>Consultar Facturas y Saldos</h2>

      {/* CRITERIO 1: FILTRO POR ESTADO */}
      <div style={{ marginBottom: 20, display: "flex", gap: 10, alignItems: "center" }}>
        <label>Filtrar por Estado:</label>
        <select value={estadoFiltro} onChange={(e) => setEstadoFiltro(e.target.value)} style={{ padding: 5 }}>
          <option value="">Todas</option>
          <option value="Pendiente">Pendiente</option>
          <option value="Abonada">Abonada</option>
          <option value="Pagada">Pagada</option>
        </select>
      </div>

      <table style={{ width: "100%", textAlign: "left", borderCollapse: "collapse", marginBottom: 30 }}>
        <thead>
          <tr style={{ borderBottom: "2px solid #ccc" }}>
            <th>Cliente</th><th>Número</th><th>Emisión</th><th>Vencimiento</th><th>Total</th><th>Abonado</th><th>Saldo</th><th>Estado</th>
          </tr>
        </thead>
        <tbody>
          {facturas.map((f) => (
            <tr key={f.facturaID} style={{ borderBottom: "1px solid #eee" }}>
              <td>{f.clienteNombre}</td>
              <td>{f.numeroFactura}</td>
              <td>{new Date(f.fechaEmision).toLocaleDateString()}</td>
              <td>{f.fechaVencimiento ? new Date(f.fechaVencimiento).toLocaleDateString() : "-"}</td>
              <td>₡{f.total}</td>
              <td>₡{f.abonado}</td>
              <td><strong>₡{f.saldoPendiente}</strong></td>
              <td>{f.estado}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <hr />

      {/* CRITERIO 2: ESTADO DE CUENTA */}
      <h3>Estado de Cuenta por Cliente</h3>
      <div style={{ display: "flex", gap: 10, marginBottom: 15 }}>
        <input
          type="number"
          placeholder="ID del Cliente (ej. 1)"
          value={clienteId}
          onChange={(e) => setClienteId(e.target.value)}
          style={{ padding: 5 }}
        />
        <button onClick={cargarEstadoCuenta} style={{ padding: "5px 15px", cursor: "pointer" }}>Consultar</button>
      </div>

      {estadoCuenta && (
        <div>
          <h4>Cliente: {estadoCuenta.clienteNombre}</h4>
          <p><strong>Saldo Total Actual: ₡{estadoCuenta.saldoTotal}</strong></p>
          <table style={{ width: "100%", textAlign: "left", borderCollapse: "collapse" }}>
            <thead>
              <tr style={{ borderBottom: "2px solid #ccc", background: "#f9f9f9" }}>
                <th>Fecha</th><th>Documento</th><th>Tipo</th><th>Cargo</th><th>Abono</th><th>Saldo Acumulado</th>
              </tr>
            </thead>
            <tbody>
              {estadoCuenta.movimientos.map((m: any, i: number) => (
                <tr key={i} style={{ borderBottom: "1px solid #eee" }}>
                  <td>{new Date(m.fecha).toLocaleDateString()}</td>
                  <td>{m.documento}</td>
                  <td>{m.tipo}</td>
                  <td>{m.cargo > 0 ? `₡${m.cargo}` : "-"}</td>
                  <td>{m.abono > 0 ? `₡${m.abono}` : "-"}</td>
                  <td><strong>₡{m.saldoAcumulado}</strong></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
