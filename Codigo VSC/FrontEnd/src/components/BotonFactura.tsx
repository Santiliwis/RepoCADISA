/* eslint-disable @typescript-eslint/no-explicit-any */
import { useState } from "react";

export default function BotonFactura({ ordenId }: { ordenId: number }) {
  const [cargando, setCargando] = useState(false);
  const [facturaData, setFacturaData] = useState<any>(null);

  // Estados para el formulario de pago
  const [mostrarFormulario, setMostrarFormulario] = useState(false);
  const [monto, setMonto] = useState("");
  const [medio, setMedio] = useState("Efectivo");
  const [referencia, setReferencia] = useState("");
  const [errorPago, setErrorPago] = useState("");

  const handleGenerar = async () => {
    setCargando(true);
    try {
      const csrfRes = await fetch('/api/auth/csrf', { credentials: 'include' });
      const csrfData = await csrfRes.json();

      const res = await fetch(`/api/ordenes/${ordenId}/generar-factura`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': csrfData.token },
        credentials: 'include'
      });

      const data = await res.json();

      if (res.status === 201) {
        alert(`✅ ¡FACTURA CREADA! Número: ${data.numeroFactura}`);
        cargarFactura(data.facturaId);
      } else if (res.status === 409) {
        cargarFactura(data.facturaId);
      } else {
        alert(`❌ ERROR: ${data.mensaje}`);
      }
    } catch {
      alert("Error de conexión con el servidor al generar.");
    } finally {
      setCargando(false);
    }
  };

  const cargarFactura = async (id: number) => {
    try {
      const res = await fetch(`/api/ordenes/facturas/${id}`, { credentials: 'include' });
      if (res.ok) {
        const data = await res.json();
        setFacturaData(data);
      } else {
        alert("No se pudo cargar el detalle de la factura.");
      }
    } catch {
      alert("Error de red al intentar cargar la factura.");
    }
  };

  const registrarPago = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorPago("");

    try {
      const csrfRes = await fetch('/api/auth/csrf', { credentials: 'include' });
      const csrfData = await csrfRes.json();

      const res = await fetch(`/api/ordenes/facturas/${facturaData.facturaId}/pagos`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': csrfData.token },
        credentials: 'include',
        body: JSON.stringify({ monto: Number(monto), medioPago: medio, referencia })
      });

      const data = await res.json();

      if (res.ok) {
        alert(`✅ Pago registrado. Saldo restante: ₡${data.saldoRestante}`);
        setMostrarFormulario(false);
        setMonto("");
        setReferencia("");
        cargarFactura(facturaData.facturaId); // Recargar para actualizar el saldo
      } else {
        setErrorPago(data.mensaje); // Muestra "monto excedente" o "inválido"
      }
    } catch {
      setErrorPago("Error de conexión.");
    }
  };

  return (
    <>
      <button
        type="button"
        className="secondary-button"
        onClick={handleGenerar}
        disabled={cargando}
      >
        {cargando ? 'Generando...' : 'Generar Factura'}
      </button>

      {/* VENTANA FLOTANTE CON LA FACTURA */}
      {facturaData && (
        <div style={{ position: "fixed", inset: 0, background: "rgba(0,0,0,0.6)", display: "flex", justifyContent: "center", alignItems: "center", zIndex: 9999 }}>
          <div style={{ background: "white", padding: 20, borderRadius: 8, width: 500, maxHeight: "90vh", overflowY: "auto", color: "black" }}>
            <h2>Factura {facturaData.numeroFactura}</h2>
            <p><strong>Estado:</strong> {facturaData.estado}</p>

            {/* Seguro por si el saldo viene vacío */}
            <p><strong>Saldo Pendiente:</strong> ₡{facturaData.saldoPendiente ?? facturaData.total}</p>

            <table style={{ width: "100%", textAlign: "left", marginTop: 10, borderCollapse: "collapse" }}>
              <thead>
                <tr style={{ borderBottom: "1px solid #ccc" }}>
                  <th>Descripción</th><th>Cant.</th><th>Precio</th><th>Subtotal</th>
                </tr>
              </thead>
              <tbody>
                {facturaData.detalles?.map((d: any, i: number) => (
                  <tr key={i} style={{ borderBottom: "1px solid #eee" }}>
                    <td>{d.descripcion}</td>
                    <td>{d.cantidad}</td>
                    <td>₡{d.precioUnitario}</td>
                    <td>₡{d.subtotalLinea}</td>
                  </tr>
                ))}
              </tbody>
            </table>

            <hr style={{ margin: "15px 0" }} />
            <h3><strong>Total Original:</strong> ₡{facturaData.total}</h3>

            {/* FORMULARIO DE PAGO */}
            {mostrarFormulario ? (
              <form onSubmit={registrarPago} style={{ marginTop: 15, padding: 15, border: "1px solid #ddd", borderRadius: 8, background: "#f9f9f9" }}>
                <h4 style={{ marginTop: 0 }}>Registrar Pago / Abono</h4>
                {errorPago && <p style={{ color: "red", fontSize: 14 }}>❌ {errorPago}</p>}

                <div style={{ display: "flex", flexDirection: "column", gap: 10, marginTop: 10 }}>
                  <input type="number" step="0.01" placeholder="Monto a pagar" value={monto} onChange={(e) => setMonto(e.target.value)} required style={{ padding: 8 }} />

                  <select value={medio} onChange={(e) => setMedio(e.target.value)} style={{ padding: 8 }}>
                    <option value="Efectivo">Efectivo</option>
                    <option value="Transferencia">Transferencia</option>
                    <option value="Tarjeta">Tarjeta</option>
                  </select>

                  <input type="text" placeholder="Referencia (ej. Nro comprobante)" value={referencia} onChange={(e) => setReferencia(e.target.value)} required style={{ padding: 8 }} />

                  <div style={{ display: "flex", gap: 10 }}>
                    <button type="submit" style={{ padding: "8px 16px", background: "#28a745", color: "white", border: "none", borderRadius: 4, cursor: "pointer" }}>Guardar Pago</button>
                    <button type="button" onClick={() => setMostrarFormulario(false)} style={{ padding: "8px 16px", background: "#ccc", border: "none", borderRadius: 4, cursor: "pointer" }}>Cancelar</button>
                  </div>
                </div>
              </form>
            ) : (
              <button
                onClick={() => setMostrarFormulario(true)}
                disabled={facturaData.estado === "Pagada"}
                style={{ marginTop: 15, padding: "8px 16px", cursor: facturaData.estado === "Pagada" ? "not-allowed" : "pointer", background: "#007bff", color: "#fff", border: "none", borderRadius: "4px", fontWeight: "bold" }}
              >
                {facturaData.estado === "Pagada" ? "Factura Pagada" : "Registrar Abono / Pago"}
              </button>
            )}

            <button onClick={() => setFacturaData(null)} style={{ marginTop: 15, marginLeft: 10, padding: "8px 16px", cursor: "pointer", background: "#333", color: "#fff", border: "none", borderRadius: "4px" }}>Cerrar</button>
          </div>
        </div>
      )}
    </>
  );
}
