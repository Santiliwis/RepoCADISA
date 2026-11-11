import { useEffect, useState, type FormEvent } from "react";
import {
  generarFactura,
  MEDIOS_PAGO,
  obtenerEstadoCuenta,
  obtenerFactura,
  obtenerFacturas,
  obtenerOrdenesPorFacturar,
  registrarPago,
  type EstadoCuenta,
  type EstadoFactura,
  type FacturaDetalle,
  type FacturaResumen,
  type MedioPago,
  type OrdenPorFacturar,
} from "../api/facturacionApi";
import { claseEstado } from "../utils/estadosOrden";
import { diaCostaRica, dineroLegible, fechaInstanteLegible, fechaLegible, formatearColones } from "../utils/formato";
import { BarraFiltros, CampoFiltro } from "./BarraFiltros";
import { PageHeading } from "./PageHeading";
import { VolverAlListado } from "./VolverAlListado";

type Modo = "listado" | "porFacturar" | "estadoCuenta";

// Hoy en Costa Rica (AAAA-MM-DD), igual que la validación de la API.
function hoyLocal(): string {
  return diaCostaRica(new Date().toISOString());
}

// El pago no puede ser anterior al día de emisión en Costa Rica.
function emisionLocal(factura: FacturaResumen): string {
  return diaCostaRica(factura.fechaEmision);
}

function mensajeDeError(error: unknown, porDefecto: string): string {
  return error instanceof Error ? error.message : porDefecto;
}

export default function FacturacionPanel() {
  const [modo, setModo] = useState<Modo>("listado");
  const [mensaje, setMensaje] = useState("");

  // Listado de facturas (RM-08-02, escenario 1)
  const [facturas, setFacturas] = useState<FacturaResumen[]>([]);
  const [estadoFiltro, setEstadoFiltro] = useState<EstadoFactura | "">("");
  const [versionFacturas, setVersionFacturas] = useState(0);
  const [cargandoFacturas, setCargandoFacturas] = useState(true);
  const [errorFacturas, setErrorFacturas] = useState("");

  // Órdenes por facturar (RM-07-01)
  const [ordenes, setOrdenes] = useState<OrdenPorFacturar[]>([]);
  const [cargandoOrdenes, setCargandoOrdenes] = useState(false);
  const [errorOrdenes, setErrorOrdenes] = useState("");
  const [generandoId, setGenerandoId] = useState<number | null>(null);

  // Estado de cuenta (RM-08-02, escenario 2)
  const [clienteSeleccionado, setClienteSeleccionado] = useState("");
  const [estadoCuenta, setEstadoCuenta] = useState<EstadoCuenta | null>(null);
  const [errorEstadoCuenta, setErrorEstadoCuenta] = useState("");

  // Detalle de una factura
  const [facturaAbierta, setFacturaAbierta] = useState<FacturaDetalle | null>(null);
  const [errorFactura, setErrorFactura] = useState("");

  // Abono (RM-08-01)
  const [facturaParaAbono, setFacturaParaAbono] = useState<FacturaResumen | null>(null);
  const [montoAbono, setMontoAbono] = useState("");
  const [medioPago, setMedioPago] = useState<MedioPago>("Efectivo");
  const [referenciaAbono, setReferenciaAbono] = useState("");
  const [fechaAbono, setFechaAbono] = useState(hoyLocal);
  const [guardandoAbono, setGuardandoAbono] = useState(false);
  const [errorAbono, setErrorAbono] = useState("");

  useEffect(() => {
    let activo = true;
    setCargandoFacturas(true);
    obtenerFacturas(estadoFiltro)
      .then((datos) => {
        if (!activo) return;
        setFacturas(datos);
        setErrorFacturas("");
      })
      .catch((error: unknown) => {
        if (activo) setErrorFacturas(mensajeDeError(error, "No se pudieron cargar las facturas."));
      })
      .finally(() => {
        if (activo) setCargandoFacturas(false);
      });
    return () => {
      activo = false;
    };
  }, [estadoFiltro, versionFacturas]);

  useEffect(() => {
    if (modo !== "porFacturar") return;
    let activo = true;
    setCargandoOrdenes(true);
    obtenerOrdenesPorFacturar()
      .then((datos) => {
        if (!activo) return;
        setOrdenes(datos);
        setErrorOrdenes("");
      })
      .catch((error: unknown) => {
        if (activo) setErrorOrdenes(mensajeDeError(error, "No se pudieron cargar las órdenes por facturar."));
      })
      .finally(() => {
        if (activo) setCargandoOrdenes(false);
      });
    return () => {
      activo = false;
    };
  }, [modo, versionFacturas]);

  const irA = (destino: Modo) => {
    setModo(destino);
    setMensaje("");
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  const verEstadoCuenta = async (clienteId: number, clienteNombre: string) => {
    setErrorEstadoCuenta("");
    setEstadoCuenta(null);
    setClienteSeleccionado(clienteNombre);
    irA("estadoCuenta");

    try {
      setEstadoCuenta(await obtenerEstadoCuenta(clienteId));
    } catch (error) {
      setErrorEstadoCuenta(mensajeDeError(error, "Error de conexión al buscar el estado de cuenta."));
    }
  };

  const abrirFactura = async (facturaId: number) => {
    setErrorFactura("");
    try {
      setFacturaAbierta(await obtenerFactura(facturaId));
    } catch (error) {
      setErrorFactura(mensajeDeError(error, "No se pudo cargar la factura."));
    }
  };

  const facturarOrden = async (orden: OrdenPorFacturar) => {
    if (generandoId !== null) return;
    setGenerandoId(orden.ordenCompletaID);
    setErrorOrdenes("");
    setMensaje("");

    try {
      const resultado = await generarFactura(orden.ordenCompletaID);
      setMensaje(
        resultado.yaExistia
          ? `${resultado.mensaje} Se abrió la factura existente.`
          : `Factura ${resultado.numeroFactura} generada para la orden ${orden.numeroOrden}.`,
      );
      setVersionFacturas((actual) => actual + 1);
      await abrirFactura(resultado.facturaId);
    } catch (error) {
      setErrorOrdenes(mensajeDeError(error, "No se pudo generar la factura."));
    } finally {
      setGenerandoId(null);
    }
  };

  const abrirAbono = (factura: FacturaResumen) => {
    if (factura.saldoPendiente <= 0 || factura.estado === "Pagada") return;
    setFacturaParaAbono(factura);
    setMontoAbono("");
    setMedioPago("Efectivo");
    setReferenciaAbono("");
    setFechaAbono(hoyLocal());
    setErrorAbono("");
    setMensaje("");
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
    if (!/^\d+(\.\d{1,2})?$/.test(montoAbono.trim()) || !Number.isFinite(monto) || monto <= 0) {
      setErrorAbono("Ingrese un monto válido, mayor a cero y con máximo dos decimales.");
      return;
    }

    if (monto > facturaParaAbono.saldoPendiente) {
      setErrorAbono("El abono no puede superar el saldo pendiente.");
      return;
    }

    if (!referenciaAbono.trim()) {
      setErrorAbono("Ingrese una referencia o comprobante del abono.");
      return;
    }

    if (!fechaAbono || fechaAbono > hoyLocal()) {
      setErrorAbono("Indique la fecha del pago; no puede ser posterior a hoy.");
      return;
    }

    if (fechaAbono < emisionLocal(facturaParaAbono)) {
      setErrorAbono("La fecha del pago no puede ser anterior a la emisión de la factura.");
      return;
    }

    setErrorAbono("");
    setGuardandoAbono(true);
    try {
      const resultado = await registrarPago(facturaParaAbono.facturaID, {
        monto,
        medioPago,
        referencia: referenciaAbono.trim(),
        fecha: fechaAbono,
      });

      setMensaje(
        `Abono de ${formatearColones(monto)} registrado en ${facturaParaAbono.numeroFactura}. ` +
        `Saldo restante: ${formatearColones(resultado.saldoRestante)} (${resultado.estadoFactura}).`,
      );
      setFacturaParaAbono(null);
      setVersionFacturas((actual) => actual + 1);
    } catch (error) {
      // Sin respuesta del servidor el formulario se conserva para reintentar.
      setErrorAbono(mensajeDeError(error, "Error de conexión al registrar el abono."));
    } finally {
      setGuardandoAbono(false);
    }
  };

  const avisos = (
    <>
      {mensaje && <div className="inline-success separado" role="status">{mensaje}</div>}
      {errorFactura && <div className="inline-error separado" role="alert">{errorFactura}</div>}
    </>
  );

  const listadoFacturas = (
    <section className="data-list" aria-label="Listado de facturas">
      <BarraFiltros
        etiqueta="Filtrar facturas"
        onLimpiar={() => setEstadoFiltro("")}
        puedeLimpiar={estadoFiltro !== ""}
      >
        <CampoFiltro id="filtroEstadoFactura" etiqueta="Estado de la factura" ancho="corto">
          <select
            id="filtroEstadoFactura"
            value={estadoFiltro}
            onChange={(e) => setEstadoFiltro(e.target.value as EstadoFactura | "")}
          >
            <option value="">Todas</option>
            <option value="Pendiente">Pendiente</option>
            <option value="Abonada">Abonada</option>
            <option value="Pagada">Pagada</option>
          </select>
        </CampoFiltro>
      </BarraFiltros>

      {avisos}

      {errorFacturas && <div className="inline-error separado" role="alert">{errorFacturas}</div>}

      {cargandoFacturas ? (
        <p className="data-loading" role="status">Cargando facturas...</p>
      ) : (
        <p className="list-summary" role="status">
          {facturas.length} {facturas.length === 1 ? "factura" : "facturas"}
          {estadoFiltro ? " (filtradas)" : ""}
        </p>
      )}

      {!cargandoFacturas && facturas.length === 0 && !errorFacturas ? (
        <div className="list-empty-state">
          <h3>No se encontraron facturas</h3>
          <p>
            {estadoFiltro
              ? "Ninguna factura tiene ese estado."
              : "Genere la primera desde «Órdenes por facturar»."}
          </p>
        </div>
      ) : facturas.length > 0 && (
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
                  <td data-label="Emisión">{fechaInstanteLegible(f.fechaEmision)}</td>
                  <td data-label="Vencimiento">{fechaInstanteLegible(f.fechaVencimiento)}</td>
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
                      onClick={() => void abrirFactura(f.facturaID)}
                      aria-label={`Ver factura ${f.numeroFactura}`}
                    >
                      Ver factura
                    </button>
                    <button
                      type="button"
                      className="secondary-button"
                      onClick={() => abrirAbono(f)}
                      disabled={f.saldoPendiente <= 0 || f.estado === "Pagada"}
                      aria-label={`Registrar abono a ${f.numeroFactura}`}
                      title={f.saldoPendiente <= 0 ? "Factura totalmente pagada" : "Registrar abono"}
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

  const ordenesPorFacturar = (
    <section className="data-list" aria-label="Órdenes por facturar">
      {avisos}

      {errorOrdenes && <div className="inline-error separado" role="alert">{errorOrdenes}</div>}

      {cargandoOrdenes ? (
        <p className="data-loading" role="status">Cargando órdenes...</p>
      ) : (
        <p className="list-summary" role="status">
          {ordenes.length} {ordenes.length === 1 ? "orden finalizada sin factura" : "órdenes finalizadas sin factura"}
        </p>
      )}

      {!cargandoOrdenes && ordenes.length === 0 && !errorOrdenes ? (
        <div className="list-empty-state">
          <h3>No hay órdenes por facturar</h3>
          <p>Las órdenes aparecen aquí cuando quedan Finalizadas y todavía no tienen factura.</p>
        </div>
      ) : ordenes.length > 0 && (
        <div className="data-list-scroll">
          <table className="data-list-table">
            <thead>
              <tr>
                <th>Orden</th>
                <th>Cliente</th>
                <th>Fecha del servicio</th>
                <th>Monto estimado</th>
                <th>Estado</th>
                <th>Acciones</th>
              </tr>
            </thead>
            <tbody>
              {ordenes.map((o) => (
                <tr key={o.ordenCompletaID}>
                  <td className="celda-principal"><strong>{o.numeroOrden}</strong></td>
                  <td className="celda-titulo" data-label="Cliente">{o.clienteNombre}</td>
                  <td data-label="Fecha">{fechaLegible(o.fechaServicio)}</td>
                  <td data-label="Monto">{dineroLegible(o.montoEstimado)}</td>
                  <td className="celda-estado">
                    <span className={claseEstado(o.estado)}>{o.estado}</span>
                  </td>
                  <td className="data-list-actions">
                    <button
                      type="button"
                      className="primary-button"
                      onClick={() => void facturarOrden(o)}
                      disabled={generandoId !== null}
                      aria-label={`Generar factura de ${o.numeroOrden}`}
                    >
                      {generandoId === o.ordenCompletaID ? "Generando..." : "Generar factura"}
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
      {errorEstadoCuenta && (
        <div className="inline-error separado" role="alert">
          {errorEstadoCuenta}
        </div>
      )}

      {!estadoCuenta && !errorEstadoCuenta && (
        <p className="data-loading" role="status">Cargando estado de cuenta...</p>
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
                {estadoCuenta.movimientos.map((m, i) => (
                  <tr key={`${m.documento}-${i}`}>
                    <td className="celda-principal"><strong>{m.documento}</strong></td>
                    <td data-label="Fecha">{fechaInstanteLegible(m.fecha)}</td>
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
        etiqueta="FACTURACIÓN"
        titulo="Facturación"
        descripcion="Genere facturas de órdenes finalizadas, registre abonos y consulte el estado de cuenta de cada cliente."
        acciones={
          modo === "listado" ? (
            <button type="button" className="primary-button" onClick={() => irA("porFacturar")}>
              Órdenes por facturar
            </button>
          ) : undefined
        }
      />

      {modo === "listado" && listadoFacturas}

      {modo === "porFacturar" && (
        <>
          <VolverAlListado titulo="Órdenes por facturar" onVolver={() => irA("listado")} />
          {ordenesPorFacturar}
        </>
      )}

      {modo === "estadoCuenta" && (
        <>
          <VolverAlListado
            titulo={`Estado de cuenta · ${clienteSeleccionado}`}
            onVolver={() => irA("listado")}
          />
          {estadoDeCuenta}
        </>
      )}

      {facturaAbierta && (
        <div className="modal-backdrop" onClick={() => setFacturaAbierta(null)}>
          <div
            className="modal-panel modal-panel-ancho"
            role="dialog"
            aria-modal="true"
            aria-labelledby="titulo-factura"
            onClick={(evento) => evento.stopPropagation()}
            onKeyDown={(evento) => {
              if (evento.key === "Escape") setFacturaAbierta(null);
            }}
          >
            <h3 id="titulo-factura">Factura {facturaAbierta.numeroFactura}</h3>
            <p className="modal-subtitulo">
              {facturaAbierta.clienteNombre} ·{" "}
              <span className={claseEstado(facturaAbierta.estado)}>{facturaAbierta.estado}</span>
            </p>

            <div className="order-detail-facts estado-cuenta-resumen">
              <div>
                <span>Emisión</span>
                <strong>{fechaInstanteLegible(facturaAbierta.fechaEmision)}</strong>
              </div>
              <div>
                <span>Vencimiento</span>
                <strong>{fechaInstanteLegible(facturaAbierta.fechaVencimiento)}</strong>
              </div>
            </div>

            <div className="data-list-scroll">
              <table className="data-list-table">
                <thead>
                  <tr>
                    <th>Descripción</th>
                    <th>Cantidad</th>
                    <th>Precio</th>
                    <th>Subtotal</th>
                  </tr>
                </thead>
                <tbody>
                  {facturaAbierta.detalles.map((d, i) => (
                    <tr key={`${d.descripcion}-${i}`}>
                      <td className="celda-principal">{d.descripcion}</td>
                      <td data-label="Cantidad">{d.cantidad}</td>
                      <td data-label="Precio">{formatearColones(d.precioUnitario)}</td>
                      <td data-label="Subtotal">{formatearColones(d.subtotalLinea)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <dl className="factura-totales">
              <div><dt>Subtotal</dt><dd>{formatearColones(facturaAbierta.subtotal)}</dd></div>
              <div><dt>Impuestos</dt><dd>{formatearColones(facturaAbierta.impuestos)}</dd></div>
              <div><dt>Total</dt><dd><strong>{formatearColones(facturaAbierta.total)}</strong></dd></div>
              <div><dt>Saldo pendiente</dt><dd><strong>{formatearColones(facturaAbierta.saldoPendiente)}</strong></dd></div>
            </dl>

            <div className="modal-acciones">
              <button type="button" className="secondary-button" onClick={() => setFacturaAbierta(null)} autoFocus>
                Cerrar
              </button>
            </div>
          </div>
        </div>
      )}

      {facturaParaAbono && (
        <div className="modal-backdrop" onClick={cerrarAbono}>
          <div
            className="modal-panel"
            role="dialog"
            aria-modal="true"
            aria-labelledby="titulo-abono-factura"
            onClick={(evento) => evento.stopPropagation()}
            onKeyDown={(evento) => {
              if (evento.key === "Escape") cerrarAbono();
            }}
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
                <label htmlFor="fecha-abono">Fecha del pago *</label>
                <input
                  id="fecha-abono"
                  type="date"
                  min={emisionLocal(facturaParaAbono)}
                  max={hoyLocal()}
                  value={fechaAbono}
                  onChange={(evento) => setFechaAbono(evento.target.value)}
                  disabled={guardandoAbono}
                  required
                />
              </div>

              <div className="form-field modal-campo">
                <label htmlFor="medio-pago-abono">Medio de pago *</label>
                <select
                  id="medio-pago-abono"
                  value={medioPago}
                  onChange={(evento) => setMedioPago(evento.target.value as MedioPago)}
                  disabled={guardandoAbono}
                  required
                >
                  {MEDIOS_PAGO.map((medio) => (
                    <option key={medio} value={medio}>{medio}</option>
                  ))}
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
