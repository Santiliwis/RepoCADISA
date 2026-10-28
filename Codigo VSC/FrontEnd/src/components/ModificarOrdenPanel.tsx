import { useEffect, useState, type FormEvent } from "react";
import Swal from "sweetalert2";

import {
  actualizarOrdenServicio,
  buscarOrdenServicio,
  OrdenValidationError,
  type OrdenServicioDetalle,
} from "../api/ordenesApi";
import {
  obtenerServiciosActivos,
  type ServicioActivo,
} from "../api/serviciosApi";
import { calcularHoraFinEstimada } from "../utils/duracionOrden";
import { MOSTRAR_HORA_FIN_ESTIMADA } from "../utils/funcionalidades";

type FormularioEdicion = {
  direccionID: string;
  fechaServicio: string;
  horaInicio: string;
  observaciones: string;
  motivoReprogramacion: string;
  estado: string; // 👈 Agregamos el estado al formulario
};

type DetalleEdicion = {
  servicioID: string;
  cantidad: string;
};

type Props = {
  numeroOrdenInicial?: string;
  onVolver?: () => void;
};

const estadosEditables = ["pendiente", "asignada", "reprogramada"];
const ESTADOS_DISPONIBLES = ["Pendiente", "Asignada", "En Proceso", "Reprogramada", "Terminada", "Cancelada", "Finalizada"]; // 👈 Opciones para el menú

function esEditable(estado: string): boolean {
  return estadosEditables.includes(estado.trim().toLocaleLowerCase("es"));
}

function obtenerFechaInput(fecha: string | null): string {
  return fecha?.slice(0, 10) ?? "";
}

function obtenerHoraInput(hora: string | null): string {
  return hora?.slice(0, 5) ?? "";
}

function fechaActual(): string {
  const hoy = new Date();
  const anio = hoy.getFullYear();
  const mes = String(hoy.getMonth() + 1).padStart(2, "0");
  const dia = String(hoy.getDate()).padStart(2, "0");

  return `${anio}-${mes}-${dia}`;
}

export function ModificarOrdenPanel({ numeroOrdenInicial = "", onVolver }: Props) {
  const [terminoOrden, setTerminoOrden] = useState("");
  const [orden, setOrden] = useState<OrdenServicioDetalle | null>(null);
  const [formulario, setFormulario] = useState<FormularioEdicion | null>(null);
  const [detalles, setDetalles] = useState<DetalleEdicion[]>([]);
  const [servicios, setServicios] = useState<ServicioActivo[]>([]);
  const [errores, setErrores] = useState<Record<string, string>>({});
  const [mensajeError, setMensajeError] = useState("");
  const [mensajeExito, setMensajeExito] = useState("");
  const [cambiosRegistrados, setCambiosRegistrados] = useState<string[]>([]);
  const [cargandoOrden, setCargandoOrden] = useState(false);
  const [cargandoServicios, setCargandoServicios] = useState(true);
  const [guardando, setGuardando] = useState(false);

  useEffect(() => {
    async function cargarServicios() {
      try {
        setCargandoServicios(true);
        setServicios(await obtenerServiciosActivos());
      } catch (error) {
        setMensajeError(
          error instanceof Error
            ? error.message
            : "No fue posible cargar los servicios activos."
        );
      } finally {
        setCargandoServicios(false);
      }
    }

    cargarServicios();
  }, []);

  useEffect(() => {
    if (!numeroOrdenInicial) return;

    setTerminoOrden(numeroOrdenInicial);
    void cargarOrden(numeroOrdenInicial);
  }, [numeroOrdenInicial]);

  const fechaFueModificada =
    orden !== null &&
    formulario !== null &&
    formulario.fechaServicio !== obtenerFechaInput(orden.fechaServicio);
  const puedeEditar = orden !== null && esEditable(orden.estado);
  const horaFinEstimada = calcularHoraFinEstimada(
    formulario?.horaInicio,
    detalles.map((detalle) => {
      const id = Number(detalle.servicioID);
      return {
        tiempoEstimado:
          servicios.find((item) => item.servicioId === id)?.tiempoEstimado
          ?? orden?.servicios.find((item) => item.servicioID === id)?.tiempoEstimado,
        cantidad: Number(detalle.cantidad),
      };
    })
  );

  function cambiarCampo(
    campo: keyof FormularioEdicion,
    valor: string
  ) {
    setFormulario((actual) => actual ? { ...actual, [campo]: valor } : actual);
    setErrores((actuales) => {
      const copia = { ...actuales };
      delete copia[campo];
      return copia;
    });
    setMensajeError("");
    setMensajeExito("");
    setCambiosRegistrados([]);
  }

  async function cargarOrden(numeroOrden: string) {
    setMensajeError("");
    setMensajeExito("");
    setCambiosRegistrados([]);
    setErrores({});

    try {
      setCargandoOrden(true);
      const resultado = await buscarOrdenServicio(numeroOrden);
      setOrden(resultado);
      setFormulario({
        direccionID: String(resultado.direccionID),
        fechaServicio: obtenerFechaInput(resultado.fechaServicio),
        horaInicio: obtenerHoraInput(resultado.horaInicio),
        observaciones: resultado.observaciones ?? "",
        motivoReprogramacion: "",
        estado: resultado.estado, // 👈 Cargamos el estado actual de la orden
      });
      setDetalles(resultado.servicios.map((detalle) => ({
        servicioID: String(detalle.servicioID),
        cantidad: String(detalle.cantidad),
      })));
    } catch (error) {
      setOrden(null);
      setFormulario(null);
      setDetalles([]);
      setMensajeError(
        error instanceof Error
          ? error.message
          : "No fue posible buscar la orden de servicio."
      );
    } finally {
      setCargandoOrden(false);
    }
  }

  async function manejarBusqueda(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const numeroOrden = terminoOrden.trim();
    if (!numeroOrden) {
      setMensajeError("Ingrese el número de la orden que desea modificar.");
      return;
    }

    await cargarOrden(numeroOrden);
  }

  function actualizarDetalle(
    indice: number,
    campo: keyof DetalleEdicion,
    valor: string
  ) {
    setDetalles((actuales) => actuales.map((detalle, posicion) =>
      posicion === indice ? { ...detalle, [campo]: valor } : detalle
    ));
    setErrores((actuales) => {
      const copia = { ...actuales };
      delete copia[`servicios[${indice}].servicioID`];
      delete copia[`servicios[${indice}].cantidad`];
      delete copia.servicios;
      return copia;
    });
    setMensajeError("");
    setMensajeExito("");
    setCambiosRegistrados([]);
  }

  function validar(): Record<string, string> {
    const nuevosErrores: Record<string, string> = {};

    if (!formulario?.direccionID) {
      nuevosErrores.direccionID = "Seleccione una dirección.";
    }
    if (!formulario?.fechaServicio) {
      nuevosErrores.fechaServicio = "Indique la nueva fecha del servicio.";
    } else if (
      fechaFueModificada &&
      formulario.fechaServicio < fechaActual()
    ) {
      nuevosErrores.fechaServicio = "La nueva fecha no puede ser anterior a hoy.";
    }
    if (!formulario?.horaInicio) {
      nuevosErrores.horaInicio = "Indique la hora de inicio.";
    }
    if (!formulario?.observaciones.trim()) {
      nuevosErrores.observaciones = "Las notas de trabajo son obligatorias.";
    }
    if (fechaFueModificada && !formulario?.motivoReprogramacion.trim()) {
      nuevosErrores.motivoReprogramacion =
        "Indique el motivo de la reprogramación.";
    }
    if (detalles.length === 0) {
      nuevosErrores.servicios = "Agregue al menos un servicio.";
    }

    detalles.forEach((detalle, indice) => {
      if (!detalle.servicioID) {
        nuevosErrores[`servicios[${indice}].servicioID`] =
          "Seleccione un servicio.";
      }
      const cantidad = Number(detalle.cantidad);
      if (!detalle.cantidad || !Number.isFinite(cantidad) || cantidad <= 0) {
        nuevosErrores[`servicios[${indice}].cantidad`] =
          "La cantidad debe ser mayor que cero.";
      }
    });

    return nuevosErrores;
  }

  async function manejarEnvio(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
   // Validar fecha y hora únicamente si cambia la programación
if (formulario && orden) {
  const fechaOriginal = orden.fechaServicio?.slice(0, 10) ?? "";
  const horaOriginal = orden.horaInicio?.slice(0, 5) ?? "";

  const cambioProgramacion =
    formulario.fechaServicio !== fechaOriginal ||
    formulario.horaInicio !== horaOriginal;

  if (cambioProgramacion) {
    const fechaHoraServicio = new Date(
      `${formulario.fechaServicio}T${formulario.horaInicio}:00`
    );

    if (
      Number.isNaN(fechaHoraServicio.getTime()) ||
      fechaHoraServicio <= new Date()
    ) {
      setErrores((actuales) => ({
        ...actuales,
        horaInicio:
          "No puede reprogramar una orden para una fecha u hora que ya pasó.",
      }));

      return;
    }
  }
}
    setMensajeError("");
    setMensajeExito("");
    setCambiosRegistrados([]);

    if (!orden || !formulario || !puedeEditar) return;

    const erroresLocales = validar();
    if (Object.keys(erroresLocales).length > 0) {
      setErrores(erroresLocales);
      setMensajeError("Revise los datos indicados antes de guardar.");
      return;
    }

    try {
      setGuardando(true);
      setErrores({});
      const respuesta = await actualizarOrdenServicio(
        orden.ordenCompletaID,
        {
          direccionID: Number(formulario.direccionID),
          fechaServicio: `${formulario.fechaServicio}T00:00:00`,
          horaInicio: `${formulario.horaInicio}:00`,
          observaciones: formulario.observaciones.trim(),
          estado: formulario.estado, // 👈 ENVIAMOS EL NUEVO ESTADO AL BACKEND
          ...(fechaFueModificada
            ? { motivoReprogramacion: formulario.motivoReprogramacion.trim() }
            : {}),
          servicios: detalles.map((detalle) => ({
            servicioID: Number(detalle.servicioID),
            cantidad: Number(detalle.cantidad),
          })),
        }
      );

      setOrden((actual) => actual ? {
        ...actual,
        direccionID: Number(formulario.direccionID),
        fechaServicio: `${formulario.fechaServicio}T00:00:00`,
        horaInicio: `${formulario.horaInicio}:00`,
        observaciones: formulario.observaciones.trim(),
        estado: respuesta.estado,
        servicios: detalles.map((detalle) => {
          const servicio = servicios.find(
            (item) => item.servicioId === Number(detalle.servicioID)
          );
          const anterior = actual.servicios.find(
            (item) => item.servicioID === Number(detalle.servicioID)
          );
          return {
            servicioID: Number(detalle.servicioID),
            nombreServicio: servicio?.nombre ?? anterior?.nombreServicio ?? "",
            codigoServicio: servicio?.codigo ?? anterior?.codigoServicio ?? "",
            cantidad: Number(detalle.cantidad),
          };
        }),
      } : actual);
      setFormulario((actual) => actual
        ? { ...actual, motivoReprogramacion: "" }
        : actual);
      setMensajeExito(respuesta.mensaje);
      setCambiosRegistrados(respuesta.cambios.map((cambio) =>
        `${cambio.campo}: ${cambio.valorAnterior} → ${cambio.valorNuevo}`
      ));
      await Swal.fire({
        icon: "success",
        title: "Guardado correctamente",
        confirmButtonText: "Aceptar",
      });
      onVolver?.();
    } catch (error) {
      void Swal.fire({
        icon: "error",
        title: "No se pudo cambiar",
        text: error instanceof Error
          ? error.message
          : "No fue posible actualizar la orden de servicio.",
        confirmButtonText: "Aceptar",
      });
      if (error instanceof OrdenValidationError) {
        const erroresBackend: Record<string, string> = {};
        Object.entries(error.errores).forEach(([campo, mensajes]) => {
          erroresBackend[campo] = mensajes[0] ?? "Valor inválido.";
        });
        setErrores(erroresBackend);
        setMensajeError(error.message);
      } else {
        setMensajeError(
          error instanceof Error
            ? error.message
            : "No fue posible actualizar la orden de servicio."
        );
      }
    } finally {
      setGuardando(false);
    }
  }

  function CampoError({ campo }: { campo: string }) {
    if (!errores[campo]) return null;
    return <span className="field-error" role="alert">{errores[campo]}</span>;
  }

  return (
    <section className="client-panel order-edit-panel">
      <div className="client-panel-heading">
        <span className="eyebrow">RM-04-02 · MODIFICAR ORDEN</span>
        <h2>Modificar orden de servicio</h2>
        <p>
          Busque una orden para corregir sus datos o reprogramar el trabajo.
          La disponibilidad se confirma al guardar.
        </p>
      </div>

      {mensajeError && <div className="inline-error" role="alert">{mensajeError}</div>}
      {mensajeExito && <div className="inline-success" role="status">{mensajeExito}</div>}
      {cambiosRegistrados.length > 0 && (
        <div className="order-change-summary" aria-label="Cambios registrados">
          <strong>Cambios guardados</strong>
          <ul>{cambiosRegistrados.map((cambio, indice) => <li key={`${indice}-${cambio}`}>{cambio}</li>)}</ul>
        </div>
      )}

      <form className="client-search-form order-search-form" onSubmit={manejarBusqueda}>
        <div className="form-field search-field">
          <label htmlFor="numeroOrdenBusqueda">Número de orden</label>
          <input
            id="numeroOrdenBusqueda"
            value={terminoOrden}
            onChange={(event) => setTerminoOrden(event.target.value)}
            placeholder="Ejemplo: ORD-000123"
            autoComplete="off"
          />
        </div>
        <div className="search-actions">
          <button type="submit" className="primary-button" disabled={cargandoOrden}>
            {cargandoOrden ? "Buscando..." : "Buscar orden"}
          </button>
        </div>
      </form>

      {!orden && !cargandoOrden && !mensajeError && (
        <div className="client-empty-state order-empty-state">
          <h3>Busque una orden para comenzar</h3>
          <p>Solo se pueden editar órdenes pendientes, asignadas o reprogramadas.</p>
        </div>
      )}

      {orden && formulario && (
        <>
          <div className="client-file order-file">
            <div className="client-file-heading">
              <div>
                <span className="eyebrow">ORDEN {orden.numeroOrden}</span>
                <h3>{orden.clienteNombre}</h3>
                <p>Estado actual: <strong>{orden.estado}</strong></p>
              </div>
              <span className={`order-status ${puedeEditar ? "is-editable" : "is-locked"}`}>
                {puedeEditar ? "Edición permitida" : "Edición bloqueada"}
              </span>
            </div>

            {!puedeEditar && (
              <div className="order-lock-notice" role="status">
                Esta orden no admite cambios operativos en su estado actual.
                Para órdenes finalizadas o facturadas, siga el procedimiento autorizado de ajuste o anulación.
              </div>
            )}

            {puedeEditar && (
              <>
                <div className="order-edit-hint">
                  <strong>Nota:</strong> al cambiar la fecha, indique el motivo.
                  La orden quedará Reprogramada y el API debe liberar cualquier asignación incompatible.
                </div>

                <form className="client-form client-edit-form" onSubmit={manejarEnvio} noValidate>
                  <div className="form-section-title"><h3>Programación y dirección</h3></div>

                  {/* 👇 NUEVO CAMPO PARA CAMBIAR EL ESTADO 👇 */}
                  <div className="form-field">
                    <label htmlFor="estadoOrdenEditada">Estado de la orden</label>
                    <select
                      id="estadoOrdenEditada"
                      value={formulario.estado}
                      onChange={(event) => cambiarCampo("estado", event.target.value)}
                    >
                      {ESTADOS_DISPONIBLES.map((estado) => (
                        <option key={estado} value={estado}>
                          {estado}
                        </option>
                      ))}
                    </select>
                  </div>

                  <div className="form-field">
                    <label htmlFor="fechaOrdenEditada">Fecha del servicio</label>
                    <input
                      id="fechaOrdenEditada"
                      type="date"
                      min={fechaFueModificada ? fechaActual() : undefined}
                      value={formulario.fechaServicio}
                      onChange={(event) => cambiarCampo("fechaServicio", event.target.value)}
                      aria-invalid={!!errores.fechaServicio}
                    />
                    <CampoError campo="fechaServicio" />
                  </div>

                  <div className="form-field">
                    <label htmlFor="horaOrdenEditada">Hora de inicio</label>
                    <input
                      id="horaOrdenEditada"
                      type="time"
                      value={formulario.horaInicio}
                      onChange={(event) => cambiarCampo("horaInicio", event.target.value)}
                      aria-invalid={!!errores.horaInicio}
                    />
                    <CampoError campo="horaInicio" />
                  </div>

                  {MOSTRAR_HORA_FIN_ESTIMADA && (
                  <div className="form-field">
                    <label htmlFor="horaFinOrdenEditada">Hora estimada de finalización</label>
                    <input
                      id="horaFinOrdenEditada"
                      type="time"
                      value={horaFinEstimada ?? ""}
                      readOnly
                      aria-describedby="horaFinAyuda"
                    />
                    <small id="horaFinAyuda">
                      {horaFinEstimada
                        ? "Se calcula automáticamente: tiempo de cada servicio más 15 min entre servicios."
                        : "No disponible: algún servicio no tiene tiempo estimado."}
                    </small>
                  </div>
                  )}

                  <div className="form-field form-field-full">
                    <label htmlFor="direccionOrdenEditada">Dirección del servicio</label>
                    <select
                      id="direccionOrdenEditada"
                      value={formulario.direccionID}
                      onChange={(event) => cambiarCampo("direccionID", event.target.value)}
                      aria-invalid={!!errores.direccionID}
                    >
                      <option value="">Seleccione una dirección</option>
                      {orden.direcciones.map((direccion) => (
                        <option key={direccion.direccionID} value={direccion.direccionID}>
                          {direccion.descripcion}
                        </option>
                      ))}
                    </select>
                    <CampoError campo="direccionID" />
                  </div>

                  {fechaFueModificada && (
                    <div className="form-field form-field-full">
                      <label htmlFor="motivoReprogramacion">Motivo de reprogramación</label>
                      <textarea
                        id="motivoReprogramacion"
                        rows={3}
                        maxLength={250}
                        value={formulario.motivoReprogramacion}
                        onChange={(event) => cambiarCampo("motivoReprogramacion", event.target.value)}
                        placeholder="Indique por qué se cambia la fecha (por ejemplo, solicitud del cliente)."
                        aria-invalid={!!errores.motivoReprogramacion}
                      />
                      <CampoError campo="motivoReprogramacion" />
                    </div>
                  )}

                  <div className="form-section-title"><h3>Servicios y cantidades</h3></div>
                  <div className="form-field form-field-full">
                    {cargandoServicios ? (
                      <p>Cargando servicios disponibles...</p>
                    ) : (
                      <div className="table-scroll">
                        <table>
                          <thead>
                            <tr><th>Servicio</th><th>Cantidad</th><th>Acción</th></tr>
                          </thead>
                          <tbody>
                            {detalles.map((detalle, indice) => {
                              const existente = orden.servicios.find(
                                (item) => item.servicioID === Number(detalle.servicioID)
                              );
                              const opciones = servicios.some(
                                (item) => item.servicioId === Number(detalle.servicioID)
                              ) || !existente
                                ? servicios
                                : [
                                  ...servicios,
                                  {
                                    servicioId: existente.servicioID,
                                    codigo: existente.codigoServicio,
                                    nombre: existente.nombreServicio,
                                    unidadCobro: "",
                                    precioBase: 0,
                                    impuesto: 0,
                                  },
                                ];

                              return (
                                <tr key={indice}>
                                  <td>
                                    <select
                                      value={detalle.servicioID}
                                      onChange={(event) => actualizarDetalle(indice, "servicioID", event.target.value)}
                                      aria-label={`Servicio ${indice + 1}`}
                                      aria-invalid={!!errores[`servicios[${indice}].servicioID`]}
                                    >
                                      <option value="">Seleccione un servicio</option>
                                      {opciones.map((servicio) => (
                                        <option key={servicio.servicioId} value={servicio.servicioId}>
                                          {servicio.codigo} - {servicio.nombre}
                                        </option>
                                      ))}
                                    </select>
                                    <CampoError campo={`servicios[${indice}].servicioID`} />
                                  </td>
                                  <td>
                                    <input
                                      type="number"
                                      min="0.01"
                                      step="0.01"
                                      value={detalle.cantidad}
                                      onChange={(event) => actualizarDetalle(indice, "cantidad", event.target.value)}
                                      aria-label={`Cantidad del servicio ${indice + 1}`}
                                      aria-invalid={!!errores[`servicios[${indice}].cantidad`]}
                                    />
                                    <CampoError campo={`servicios[${indice}].cantidad`} />
                                  </td>
                                  <td>
                                    <button
                                      type="button"
                                      className="secondary-button"
                                      onClick={() => setDetalles((actuales) =>
                                        actuales.length === 1
                                          ? [{ servicioID: "", cantidad: "1" }]
                                          : actuales.filter((_, posicion) => posicion !== indice)
                                      )}
                                    >
                                      Quitar
                                    </button>
                                  </td>
                                </tr>
                              );
                            })}
                          </tbody>
                        </table>
                      </div>
                    )}
                    <CampoError campo="servicios" />
                  </div>

                  <div className="form-actions">
                    <button
                      type="button"
                      className="secondary-button"
                      onClick={() => setDetalles((actuales) => [...actuales, { servicioID: "", cantidad: "1" }])}
                      disabled={cargandoServicios}
                    >
                      Agregar servicio
                    </button>
                  </div>

                  <div className="form-field form-field-full">
                    <label htmlFor="observacionesOrdenEditada">Notas del trabajo</label>
                    <textarea
                      id="observacionesOrdenEditada"
                      rows={4}
                      maxLength={250}
                      value={formulario.observaciones}
                      onChange={(event) => cambiarCampo("observaciones", event.target.value)}
                      aria-invalid={!!errores.observaciones}
                    />
                    <CampoError campo="observaciones" />
                  </div>

                  <div className="form-actions">
                    <button
                      type="submit"
                      className="primary-button"
                      disabled={guardando || cargandoServicios}
                    >
                      {guardando ? "Guardando cambios..." : "Guardar cambios"}
                    </button>
                  </div>
                </form>
              </>
            )}
          </div>
        </>
      )}
    </section>
  );
}
