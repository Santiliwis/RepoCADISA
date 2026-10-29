/* eslint-disable @typescript-eslint/no-explicit-any */
import { useEffect, useState } from "react";
import { claseEstado } from "../utils/estadosOrden";
import { fechaLegible, formatearColones } from "../utils/formato";
import { BarraFiltros, CampoFiltro } from "./BarraFiltros";
import { PageHeading } from "./PageHeading";
import { VolverAlListado } from "./VolverAlListado";

export default function FacturacionPanel() {
  const [facturas, setFacturas] = useState<any[]>([]);
  const [estadoFiltro, setEstadoFiltro] = useState("");

  const [modo, setModo] = useState<"listado" | "estadoCuenta">("listado");
  const [clienteSeleccionado, setClienteSeleccionado] = useState("");
  const [estadoCuenta, setEstadoCuenta] = useState<any>(null);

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

  // Se abre desde la fila de una factura, igual que «Ver detalle» en órdenes.
  const verEstadoCuenta = async (clienteId: number, clienteNombre: string) => {
    setErrorEstadoCuenta("");
    setEstadoCuenta(null);
    setClienteSeleccionado(clienteNombre);
    setModo("estadoCuenta");
    window.scrollTo({ top: 0, behavior: "smooth" });

    try {
      const res = await fetch(`/api/facturacion/estado-cuenta/${clienteId}`, { credentials: "include" });

      if (res.ok) {
        setEstadoCuenta(await res.json());
      } else {
        setErrorEstadoCuenta("No se encontró el estado de cuenta de este cliente.");
      }
    } catch {
      setErrorEstadoCuenta("Error de conexión al buscar el estado de cuenta.");
    }
  };

  const listadoFacturas = (
    <section className="data-list" aria-label="Listado de facturas">
      {/* FILTRO POR ESTADO (Criterio 1): filtra al cambiar, sin botón Buscar */}
      <BarraFiltros
        etiqueta="Filtrar facturas"
        onLimpiar={() => setEstadoFiltro("")}
        puedeLimpiar={estadoFiltro !== ""}
      >
        <CampoFiltro id="filtroEstadoFactura" etiqueta="Estado de la factura" ancho="corto">
          <select
            id="filtroEstadoFactura"
            value={estadoFiltro}
            onChange={(e) => setEstadoFiltro(e.target.value)}
          >
            <option value="">Todas</option>
            <option value="Pendiente">Pendiente</option>
            <option value="Abonada">Abonada</option>
            <option value="Pagada">Pagada</option>
          </select>
        </CampoFiltro>
      </BarraFiltros>

      <p className="list-summary" role="status">
        {facturas.length} {facturas.length === 1 ? "factura" : "facturas"}
        {estadoFiltro ? " (filtradas)" : ""}
      </p>

      {facturas.length === 0 ? (
        <div className="list-empty-state">
          <h3>No se encontraron facturas</h3>
          <p>
            {estadoFiltro
              ? "Ninguna factura tiene ese estado."
              : "Cuando se generen facturas desde las órdenes, aparecerán aquí."}
          </p>
        </div>
      ) : (
        <div className="data-list-scroll">
          <table className="data-list-table">
            <thead>
              <tr>
                <th>Número</th>
                <th>Cliente</th>
                <th>Emisión</th>
                <th>Vencimiento</th>
                <th>Total</th>
                <th>Abonado</th>
                <th>Saldo</th>
                <th>Estado</th>
                <th>Acciones</th>
              </tr>
            </thead>
            <tbody>
              {facturas.map((f) => (
                <tr key={f.facturaID}>
                  {/* data-label: en celular cada fila se muestra como tarjeta, igual que en órdenes */}
                  <td className="celda-principal"><strong>{f.numeroFactura}</strong></td>
                  <td className="celda-titulo" data-label="Cliente">{f.clienteNombre}</td>
                  <td data-label="Emisión">{fechaLegible(f.fechaEmision)}</td>
                  <td data-label="Vencimiento">{f.fechaVencimiento ? fechaLegible(f.fechaVencimiento) : "—"}</td>
                  <td data-label="Total">{formatearColones(f.total)}</td>
                  <td data-label="Abonado">{formatearColones(f.abonado)}</td>
                  <td data-label="Saldo"><strong>{formatearColones(f.saldoPendiente)}</strong></td>
                  <td className="celda-estado">
                    <span className={claseEstado(f.estado)}>{f.estado}</span>
                  </td>
                  <td className="data-list-actions">
                    <button
                      type="button"
                      className="secondary-button"
                      onClick={() => void verEstadoCuenta(f.clienteID, f.clienteNombre)}
                      aria-label={`Estado de cuenta de ${f.clienteNombre}`}
                    >
                      Estado de cuenta
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );

  const estadoDeCuenta = (
    <section className="data-list" aria-label="Estado de cuenta">
      {/* ESTADO DE CUENTA (Criterio 2) */}

      {errorEstadoCuenta && (
        <div className="inline-error separado" role="alert">
          {errorEstadoCuenta}
        </div>
      )}

      {estadoCuenta && (
        <>
          <div className="order-detail-facts estado-cuenta-resumen">
            <div>
              <span>Cliente</span>
              <strong>{estadoCuenta.clienteNombre}</strong>
            </div>
            <div>
              <span>Saldo total actual</span>
              <strong className={estadoCuenta.saldoTotal > 0 ? "saldo-pendiente" : "saldo-al-dia"}>
                {formatearColones(estadoCuenta.saldoTotal)}
              </strong>
            </div>
          </div>

          <div className="data-list-scroll">
            <table className="data-list-table">
              <thead>
                <tr>
                  <th>Documento</th>
                  <th>Fecha</th>
                  <th>Cargo</th>
                  <th>Abono</th>
                  <th>Saldo acumulado</th>
                  <th>Tipo</th>
                </tr>
              </thead>
              <tbody>
                {estadoCuenta.movimientos.map((m: any, i: number) => (
                  <tr key={i}>
                    <td className="celda-principal"><strong>{m.documento}</strong></td>
                    <td data-label="Fecha">{fechaLegible(m.fecha)}</td>
                    <td data-label="Cargo">{m.cargo > 0 ? formatearColones(m.cargo) : "—"}</td>
                    <td data-label="Abono">{m.abono > 0 ? formatearColones(m.abono) : "—"}</td>
                    <td data-label="Saldo"><strong>{formatearColones(m.saldoAcumulado)}</strong></td>
                    <td className="celda-estado">
                      <span className={m.tipo === "Factura" ? "status-pill estado-pendiente" : "status-pill estado-finalizada"}>
                        {m.tipo}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </>
      )}
    </section>
  );

  return (
    <div className="content">
      <PageHeading
        etiqueta="ADMINISTRACIÓN"
        titulo="Facturación"
        descripcion="Consulte las facturas emitidas y el estado de cuenta de cada cliente."
      />

      {modo === "estadoCuenta" ? (
        <>
          <VolverAlListado
            titulo={`Estado de cuenta · ${clienteSeleccionado}`}
            onVolver={() => setModo("listado")}
          />
          {!estadoCuenta && !errorEstadoCuenta && (
            <p className="data-loading" role="status">Cargando estado de cuenta...</p>
          )}
          {estadoDeCuenta}
        </>
      ) : listadoFacturas}
    </div>
  );
}
