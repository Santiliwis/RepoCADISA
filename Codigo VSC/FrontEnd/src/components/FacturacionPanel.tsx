/* eslint-disable @typescript-eslint/no-explicit-any */
import { useEffect, useState, type FormEvent } from "react";
import { claseEstado } from "../utils/estadosOrden";
import { fechaLegible, formatearColones } from "../utils/formato";
import { BarraFiltros, CampoFiltro } from "./BarraFiltros";
import { PageHeading } from "./PageHeading";
import { VolverAlListado } from "./VolverAlListado";

export default function FacturacionPanel() {
  const [facturas, setFacturas] = useState<any[]>([]);
  const [estadoFiltro, setEstadoFiltro] = useState("");
  const [versionFacturas, setVersionFacturas] = useState(0);
  const [facturaParaAbono, setFacturaParaAbono] = useState<any>(null);
  const [montoAbono, setMontoAbono] = useState("");
  const [medioPago, setMedioPago] = useState("Efectivo");
  const [referenciaAbono, setReferenciaAbono] = useState("");
  const [guardandoAbono, setGuardandoAbono] = useState(false);
  const [errorAbono, setErrorAbono] = useState("");
  const [mensajeAbono, setMensajeAbono] = useState("");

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
  }, [estadoFiltro, versionFacturas]);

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

  // Reutilizamos la API de pagos ya existente en el módulo de órdenes.
  const abrirAbono = (factura: any) => {
    if (Number(factura.saldoPendiente) <= 0 || factura.estado === "Pagada") return;
    setFacturaParaAbono(factura);
    setMontoAbono("");
    setMedioPago("Efectivo");
    setReferenciaAbono("");
    setErrorAbono("");
    setMensajeAbono("");
  };

  const cerrarAbono = () => {
    if (!guardandoAbono) {
      setFacturaParaAbono(null);
      setErrorAbono("");
    }
  };

  const registrarAbono = async (evento: FormEvent<HTMLFormElement>) => {
    evento.preventDefault();
    if (!facturaParaAbono || guardandoAbono) return;

    const monto = Number(montoAbono);
    if (!/^\d+(\.\d{1,2})?$/.test(montoAbono.trim()) ||
        !Number.isFinite(monto) || monto <= 0) {
      setErrorAbono("Ingrese un monto válido, mayor a cero y con máximo dos decimales.");
      return;
    }

    if (monto > Number(facturaParaAbono.saldoPendiente)) {
      setErrorAbono("El abono no puede superar el saldo pendiente.");
      return;
    }

    if (!referenciaAbono.trim()) {
      setErrorAbono("Ingrese una referencia o comprobante del abono.");
      return;
    }

    setErrorAbono("");
    setGuardandoAbono(true);
    try {
      const csrfRes = await fetch("/api/auth/csrf", { credentials: "include" });
      if (!csrfRes.ok) throw new Error("No se pudo obtener el token de seguridad.");
      const csrf = await csrfRes.json();
      if (!csrf.token) throw new Error("No se recibió el token de seguridad.");

      const res = await fetch(`/api/ordenes/facturas/${facturaParaAbono.facturaID}/pagos`, {
        method: "POST",
        credentials: "include",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-TOKEN": csrf.token,
        },
        body: JSON.stringify({
          monto,
          medioPago,
          referencia: referenciaAbono.trim(),
        }),
      });

      const resultado = await res.json().catch(() => null);
      if (!res.ok || !resultado?.exitoso) {
        throw new Error(resultado?.mensaje || "No se pudo registrar el abono.");
      }

      setMensajeAbono(
        `Abono de ${formatearColones(monto)} registrado en ${facturaParaAbono.numeroFactura}. ` +
        `Saldo restante: ${formatearColones(resultado.saldoRestante)}.`,
      );
      setFacturaParaAbono(null);
      setVersionFacturas((actual) => actual + 1);
    } catch (error) {
      setErrorAbono(error instanceof Error ? error.message : "Error de conexión al registrar el abono.");
    } finally {
      setGuardandoAbono(false);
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

      {mensajeAbono && (
        <div className="inline-success separado" role="status">{mensajeAbono}</div>
      )}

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
                      onClick={() => abrirAbono(f)}
                      disabled={Number(f.saldoPendiente) <= 0 || f.estado === "Pagada"}
                      aria-label={`Registrar abono a ${f.numeroFactura}`}
                      title={Number(f.saldoPendiente) <= 0 ? "Factura totalmente pagada" : "Registrar abono"}
                    >
                      Registrar abono
                    </button>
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

      {facturaParaAbono && (
        <div className="modal-backdrop" onClick={cerrarAbono}>
          <div
            className="modal-panel"
            role="dialog"
            aria-modal="true"
            aria-labelledby="titulo-abono-factura"
            onClick={(evento) => evento.stopPropagation()}
          >
            <h3 id="titulo-abono-factura">Registrar abono</h3>
            <p className="modal-subtitulo">
              Factura <strong>{facturaParaAbono.numeroFactura}</strong> · {facturaParaAbono.clienteNombre}
            </p>

            <div className="order-detail-facts estado-cuenta-resumen">
              <div>
                <span>Saldo pendiente</span>
                <strong>{formatearColones(facturaParaAbono.saldoPendiente)}</strong>
              </div>
            </div>

            {errorAbono && (
              <div className="inline-error separado" role="alert">{errorAbono}</div>
            )}

            <form onSubmit={(evento) => void registrarAbono(evento)}>
              <div className="form-field modal-campo">
                <label htmlFor="monto-abono">Monto del abono (₡) *</label>
                <input
                  id="monto-abono"
                  type="number"
                  min="0.01"
                  max={facturaParaAbono.saldoPendiente}
                  step="0.01"
                  value={montoAbono}
                  onChange={(evento) => setMontoAbono(evento.target.value)}
                  disabled={guardandoAbono}
                  required
                  autoFocus
                />
              </div>

              <div className="form-field modal-campo">
                <label htmlFor="medio-pago-abono">Medio de pago *</label>
                <select
                  id="medio-pago-abono"
                  value={medioPago}
                  onChange={(evento) => setMedioPago(evento.target.value)}
                  disabled={guardandoAbono}
                  required
                >
                  <option value="Efectivo">Efectivo</option>
                  <option value="Transferencia">Transferencia</option>
                  <option value="Tarjeta">Tarjeta</option>
                </select>
              </div>

              <div className="form-field modal-campo">
                <label htmlFor="referencia-abono">Referencia o comprobante *</label>
                <input
                  id="referencia-abono"
                  type="text"
                  value={referenciaAbono}
                  onChange={(evento) => setReferenciaAbono(evento.target.value)}
                  placeholder="Ej.: recibo, comprobante o detalle del pago"
                  maxLength={100}
                  disabled={guardandoAbono}
                  required
                />
              </div>

              <div className="modal-acciones">
                <button
                  type="button"
                  className="secondary-button"
                  onClick={cerrarAbono}
                  disabled={guardandoAbono}
                >
                  Cancelar
                </button>
                <button type="submit" className="primary-button" disabled={guardandoAbono}>
                  {guardandoAbono ? "Guardando..." : "Guardar abono"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
