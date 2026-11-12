import { useEffect, useMemo, useState, type FormEvent } from "react";

import {
  buscarClientes,
  type ClienteBusquedaResultado,
} from "../api/clientesApi";

import {
  obtenerServiciosActivos,
  type ServicioActivo,
} from "../api/serviciosApi";

import { crearOrdenServicio, OrdenValidationError } from "../api/ordenesApi";
import { ModificarOrdenPanel } from "../components/ModificarOrdenPanel";
import { ListadoOrdenesPanel } from "../components/ListadoOrdenesPanel";
import { useRouteLoaderData } from "react-router-dom";
import type { Session } from "../api/authApi";

import { OrdenAcciones } from "../components/OrdenAcciones";
import { PageHeading } from "../components/PageHeading";
import { RegistroRapidoServicio } from "../components/RegistroRapidoServicio";
import { VolverAlListado } from "../components/VolverAlListado";
import { formatearColones } from "../utils/formato";
import { normalizarRol } from "../utils/roles";

type DetalleOrden = {
  servicioID: string;
  cantidad: string;
};

type FormularioOrden = {
  clienteID: string;
  direccionID: string;
  fechaServicio: string;
  horaInicio: string;
  prioridad: string;
  observaciones: string;
};

const formularioInicial: FormularioOrden = {
  clienteID: "",
  direccionID: "",
  fechaServicio: "",
  horaInicio: "",
  prioridad: "Normal",
  observaciones: "",
};

const detalleInicial: DetalleOrden = {
  servicioID: "",
  cantidad: "1",
};

function fechaActual(): string {
  const hoy = new Date();
  const anio = hoy.getFullYear();
  const mes = String(hoy.getMonth() + 1).padStart(2, "0");
  const dia = String(hoy.getDate()).padStart(2, "0");

  return `${anio}-${mes}-${dia}`;
}

export function OrdenesPage() {
  const session = useRouteLoaderData("app") as Session;
  const rolNormalizado = normalizarRol(session.role);
  const esTecnico = rolNormalizado === "tecnico";
  const puedeGestionar = ["administrador", "operaciones"].includes(
    rolNormalizado,
  );
  // La API solo permite exportar e imprimir al Administrador.
  const puedeExportar = rolNormalizado === "administrador";
  const [modo, setModo] = useState<"listado" | "crear" | "modificar">(
    "listado",
  );
  const [numeroOrdenEditar, setNumeroOrdenEditar] = useState("");

  const [formulario, setFormulario] =
    useState<FormularioOrden>(formularioInicial);

  const [detalles, setDetalles] = useState<DetalleOrden[]>([
    { ...detalleInicial },
  ]);

  const [servicios, setServicios] = useState<ServicioActivo[]>([]);

  // Registro rápido de un servicio que no existe todavía.
  const [registroRapidoAbierto, setRegistroRapidoAbierto] = useState(false);

  const [cargandoServicios, setCargandoServicios] = useState(true);

  // =========================================================
  // BÚSQUEDA DE CLIENTES
  // =========================================================

  const [terminoCliente, setTerminoCliente] = useState("");

  const [clientesEncontrados, setClientesEncontrados] = useState<
    ClienteBusquedaResultado[]
  >([]);

  const [clienteSeleccionado, setClienteSeleccionado] =
    useState<ClienteBusquedaResultado | null>(null);

  const [buscandoCliente, setBuscandoCliente] = useState(false);

  // =========================================================
  // MENSAJES
  // =========================================================

  const [guardando, setGuardando] = useState(false);

  const [errores, setErrores] = useState<Record<string, string>>({});

  const [mensajeGeneral, setMensajeGeneral] = useState("");
  const [mensajeExito, setMensajeExito] = useState("");

  // =========================================================
  // ORDEN RECIÉN CREADA (para mostrar botones PDF/Imprimir)
  // =========================================================

  const [ordenCreadaId, setOrdenCreadaId] = useState<number | null>(null);

  const [ordenCreadaNumero, setOrdenCreadaNumero] = useState<string>("");

  // =========================================================
  // CARGAR SERVICIOS ACTIVOS
  // =========================================================

  useEffect(() => {
    if (modo !== "crear") return;

    async function cargarServicios() {
      try {
        setCargandoServicios(true);

        const resultado = await obtenerServiciosActivos();

        setServicios(resultado);
      } catch (error) {
        setMensajeGeneral(
          error instanceof Error
            ? error.message
            : "No fue posible cargar los servicios activos.",
        );
      } finally {
        setCargandoServicios(false);
      }
    }

    cargarServicios();
  }, [modo]);

  // =========================================================
  // ACTUALIZAR CAMPOS
  // =========================================================

  function actualizarCampo(campo: keyof FormularioOrden, valor: string) {
    setFormulario((actual) => ({
      ...actual,
      [campo]: valor,
    }));

    setErrores((actuales) => {
      if (!actuales[campo]) {
        return actuales;
      }

      const copia = { ...actuales };
      delete copia[campo];

      return copia;
    });

    setMensajeGeneral("");
    setMensajeExito("");
    setOrdenCreadaId(null);
  }

  // =========================================================
  // BUSCAR CLIENTES
  // =========================================================

  async function manejarBusquedaCliente(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    setMensajeGeneral("");
    setMensajeExito("");
    setOrdenCreadaId(null);

    if (!terminoCliente.trim()) {
      setMensajeGeneral(
        "Ingrese un nombre, identificación, teléfono o correo para buscar al cliente.",
      );
      return;
    }

    try {
      setBuscandoCliente(true);

      const resultado = await buscarClientes(terminoCliente.trim(), 1, 10);

      setClientesEncontrados(resultado.clientes);

      if (resultado.clientes.length === 0) {
        setMensajeGeneral("No se encontraron clientes con ese criterio.");
      }
    } catch (error) {
      setClientesEncontrados([]);

      setMensajeGeneral(
        error instanceof Error
          ? error.message
          : "No fue posible buscar clientes.",
      );
    } finally {
      setBuscandoCliente(false);
    }
  }

  function seleccionarCliente(cliente: ClienteBusquedaResultado) {
    setClienteSeleccionado(cliente);

    setFormulario((actual) => ({
      ...actual,
      clienteID: String(cliente.clienteID),
      direccionID:
        cliente.direcciones.length === 1
          ? String(cliente.direcciones[0].direccionID)
          : "",
    }));

    setClientesEncontrados([]);

    setErrores((actuales) => {
      const copia = { ...actuales };

      delete copia.clienteID;
      delete copia.direccionID;

      return copia;
    });

    setMensajeGeneral("");
    setMensajeExito("");
    setOrdenCreadaId(null);
  }

  function cambiarCliente() {
    setClienteSeleccionado(null);

    setFormulario((actual) => ({
      ...actual,
      clienteID: "",
      direccionID: "",
    }));

    setTerminoCliente("");
    setClientesEncontrados([]);
  }

  // =========================================================
  // SERVICIOS DE LA ORDEN
  // =========================================================

  function actualizarDetalle(
    indice: number,
    campo: keyof DetalleOrden,
    valor: string,
  ) {
    setDetalles((actuales) =>
      actuales.map((detalle, posicion) =>
        posicion === indice ? { ...detalle, [campo]: valor } : detalle,
      ),
    );

    setErrores((actuales) => {
      const copia = { ...actuales };

      delete copia[`servicios[${indice}].servicioID`];
      delete copia[`servicios[${indice}].cantidad`];
      delete copia.servicios;

      return copia;
    });

    setMensajeGeneral("");
    setMensajeExito("");
    setOrdenCreadaId(null);
  }

  function agregarServicio() {
    setDetalles((actuales) => [...actuales, { ...detalleInicial }]);
  }

  // El servicio recién registrado ocupa la primera fila vacía o una fila nueva.
  async function servicioRegistrado(servicioId: number, mensaje: string) {
    setRegistroRapidoAbierto(false);
    try {
      setServicios(await obtenerServiciosActivos());
    } catch {
      setMensajeGeneral("El servicio se registró, pero no se pudo recargar el listado de servicios.");
      return;
    }

    setDetalles((actuales) => {
      const vacia = actuales.findIndex((detalle) => !detalle.servicioID);
      const nuevo = { ...detalleInicial, servicioID: String(servicioId) };
      return vacia >= 0
        ? actuales.map((detalle, posicion) => (posicion === vacia ? nuevo : detalle))
        : [...actuales, nuevo];
    });
    setErrores((actuales) => {
      const copia = { ...actuales };
      delete copia.servicios;
      return copia;
    });
    setMensajeExito(mensaje);
  }

  function eliminarServicio(indice: number) {
    if (detalles.length === 1) {
      setDetalles([{ ...detalleInicial }]);
      return;
    }

    setDetalles((actuales) =>
      actuales.filter((_, posicion) => posicion !== indice),
    );
  }

  // =========================================================
  // MONTO ESTIMADO
  // =========================================================

  const montoEstimado = useMemo(
    () =>
      detalles.reduce((total, detalle) => {
        const servicio = servicios.find(
          (item) => item.servicioId === Number(detalle.servicioID),
        );

        if (!servicio) {
          return total;
        }

        const cantidad = Number(detalle.cantidad);

        if (Number.isNaN(cantidad) || cantidad <= 0) {
          return total;
        }

        const subtotal = servicio.precioBase * cantidad;
        const impuesto = subtotal * (servicio.impuesto / 100);

        return total + subtotal + impuesto;
      }, 0),
    [detalles, servicios],
  );

  // =========================================================
  // VALIDACIÓN LOCAL
  // =========================================================

  function validarLocalmente(): Record<string, string> {
    const nuevosErrores: Record<string, string> = {};

    if (!formulario.clienteID) {
      nuevosErrores.clienteID = "Debe seleccionar un cliente.";
    }

    if (!formulario.direccionID) {
      nuevosErrores.direccionID = "Debe seleccionar una dirección.";
    }

    if (!formulario.fechaServicio) {
      nuevosErrores.fechaServicio = "Debe indicar la fecha del servicio.";
    } else if (formulario.fechaServicio < fechaActual()) {
      nuevosErrores.fechaServicio =
        "La fecha del servicio no puede ser anterior a la fecha actual.";
    }

    if (!formulario.horaInicio) {
      nuevosErrores.horaInicio = "Debe indicar la hora del servicio.";
    }

    if (!formulario.prioridad) {
      nuevosErrores.prioridad = "Debe seleccionar la prioridad.";
    }

    if (!formulario.observaciones.trim()) {
      nuevosErrores.observaciones =
        "Debe indicar las observaciones del trabajo.";
    }

    if (detalles.length === 0) {
      nuevosErrores.servicios = "Debe seleccionar al menos un servicio.";
    }

    detalles.forEach((detalle, indice) => {
      if (!detalle.servicioID) {
        nuevosErrores[`servicios[${indice}].servicioID`] =
          "Seleccione un servicio.";
      }

      if (!detalle.cantidad) {
        nuevosErrores[`servicios[${indice}].cantidad`] =
          "La cantidad es obligatoria.";
      } else {
        const cantidad = Number(detalle.cantidad);

        if (Number.isNaN(cantidad) || cantidad <= 0) {
          nuevosErrores[`servicios[${indice}].cantidad`] =
            "La cantidad debe ser mayor que cero.";
        }
      }
    });

    return nuevosErrores;
  }

  // =========================================================
  // CREAR ORDEN
  // =========================================================

  // Al guardar, el resultado (éxito o error) aparece arriba del formulario: se sube
  // hasta él para que no quede fuera de la vista después de un formulario largo.
  function subirAlInicio() {
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  async function manejarEnvio(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    setMensajeGeneral("");
    setMensajeExito("");
    setOrdenCreadaId(null);

    const erroresLocales = validarLocalmente();
    // Validar que la fecha y hora del servicio no hayan pasado
    const ahora = new Date();

    const fechaHoraServicio = new Date(
      `${formulario.fechaServicio}T${formulario.horaInicio}:00`,
    );

    if (
      formulario.fechaServicio &&
      formulario.horaInicio &&
      !Number.isNaN(fechaHoraServicio.getTime()) &&
      fechaHoraServicio <= ahora
    ) {
      erroresLocales.horaInicio =
        "No se puede programar una orden para una fecha u hora que ya pasó.";
    }

    if (Object.keys(erroresLocales).length > 0) {
      setErrores(erroresLocales);

      setMensajeGeneral("Revise los datos indicados antes de guardar.");
      subirAlInicio();

      return;
    }

    try {
      setGuardando(true);
      setErrores({});

      const respuesta = await crearOrdenServicio({
        clienteID: Number(formulario.clienteID),
        direccionID: Number(formulario.direccionID),
        fechaServicio: `${formulario.fechaServicio}T00:00:00`,
        horaInicio: `${formulario.horaInicio}:00`,
        prioridad: formulario.prioridad,
        observaciones: formulario.observaciones.trim(),

        servicios: detalles.map((detalle) => ({
          servicioID: Number(detalle.servicioID),
          cantidad: Number(detalle.cantidad),
        })),
      });

      setMensajeExito(
        `${respuesta.mensaje} Número: ${respuesta.numeroOrden}. Monto estimado: ${formatearColones(respuesta.montoEstimado)}.`,
      );

      setOrdenCreadaId(respuesta.ordenCompletaID);
      setOrdenCreadaNumero(respuesta.numeroOrden);

      setFormulario(formularioInicial);
      setDetalles([{ ...detalleInicial }]);
      setClienteSeleccionado(null);
      setTerminoCliente("");
      setClientesEncontrados([]);
      subirAlInicio();
    } catch (error) {
      if (error instanceof OrdenValidationError) {
        const erroresBackend: Record<string, string> = {};

        Object.entries(error.errores).forEach(([campo, mensajes]) => {
          erroresBackend[campo] = mensajes[0] ?? "Valor inválido.";
        });

        setErrores(erroresBackend);
        setMensajeGeneral(error.message);
      } else {
        setMensajeGeneral(
          error instanceof Error
            ? error.message
            : "No fue posible crear la orden de servicio.",
        );
      }
      subirAlInicio();
    } finally {
      setGuardando(false);
    }
  }

  function CampoError({ campo }: { campo: string }) {
    if (!errores[campo]) {
      return null;
    }

    return (
      <span className="field-error" role="alert">
        {errores[campo]}
      </span>
    );
  }

  return (
    <div className="content">
      <PageHeading
        etiqueta="OPERACIONES · SEGUIMIENTO"
        titulo="Órdenes de servicio"
        descripcion="Consulte el avance de los trabajos, revise su detalle y dé seguimiento a cada orden."
        acciones={
          modo === "listado" && puedeGestionar ? (
            <button
              type="button"
              className="primary-button"
              onClick={() => setModo("crear")}
            >
              Crear orden
            </button>
          ) : undefined
        }
      />

      {modo !== "listado" && (
        <VolverAlListado
          titulo={modo === "crear" ? "Crear orden" : `Modificar ${numeroOrdenEditar}`}
          onVolver={() => setModo("listado")}
        />
      )}

      {modo === "listado" ? (
        <ListadoOrdenesPanel
          key={modo}
          puedeGestionar={puedeGestionar}
          puedeExportar={puedeExportar}
          esTecnico={esTecnico}
          onModificar={(numeroOrden) => {
            setNumeroOrdenEditar(numeroOrden);
            setModo("modificar");
          }}
        />
      ) : modo === "modificar" ? (
        <ModificarOrdenPanel
          key={numeroOrdenEditar}
          numeroOrdenInicial={numeroOrdenEditar}
          onVolver={() => setModo("listado")}
        />
      ) : (
        <section className="client-panel">
          {mensajeGeneral && (
            <div className="inline-error" role="alert">
              {mensajeGeneral}
            </div>
          )}

          {mensajeExito && (
            <div className="inline-success" role="status">
              <p className="sin-margen">{mensajeExito}</p>

              {puedeExportar && ordenCreadaId !== null && (
                <div className="orden-creada-acciones">
                  <p>
                    Descargue o imprima el respaldo de{" "}
                    <strong>{ordenCreadaNumero}</strong>:
                  </p>

                  <OrdenAcciones
                    ordenId={ordenCreadaId}
                    numeroOrden={ordenCreadaNumero}
                  />
                </div>
              )}
            </div>
          )}

          {/* CLIENTE */}

          <div className="form-section-title">
            <h3>Cliente y dirección</h3>
          </div>

          {!clienteSeleccionado ? (
            <>
              <form
                className="client-search-form"
                onSubmit={manejarBusquedaCliente}
                noValidate
              >
                <div className="form-field search-field">
                  <label htmlFor="buscarCliente">Buscar cliente</label>

                  <input
                    id="buscarCliente"
                    type="text"
                    value={terminoCliente}
                    onChange={(e) => setTerminoCliente(e.target.value)}
                    placeholder="Nombre, identificación, teléfono o correo"
                  />

                  <CampoError campo="clienteID" />
                </div>

                <div className="search-actions">
                  <button
                    type="submit"
                    className="primary-button"
                    disabled={buscandoCliente}
                  >
                    {buscandoCliente ? "Buscando..." : "Buscar cliente"}
                  </button>
                </div>
              </form>

              {clientesEncontrados.length > 0 && (
                <div className="client-results-wrapper">
                  <table className="client-results-table">
                    <thead>
                      <tr>
                        <th>Identificación</th>
                        <th>Cliente</th>
                        <th>Teléfono</th>
                        <th>Correo</th>
                        <th>Acción</th>
                      </tr>
                    </thead>

                    <tbody>
                      {clientesEncontrados.map((cliente) => (
                        <tr key={cliente.clienteID}>
                          <td>{cliente.identificacion}</td>
                          <td>{cliente.nombre}</td>
                          <td>{cliente.telefono}</td>
                          <td>{cliente.correo}</td>

                          <td>
                            <button
                              type="button"
                              className="secondary-button"
                              onClick={() => seleccionarCliente(cliente)}
                            >
                              Seleccionar
                            </button>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </>
          ) : (
            <div className="client-file-grid">
              <div>
                <span>Identificación</span>
                <strong>{clienteSeleccionado.identificacion}</strong>
              </div>

              <div>
                <span>Cliente</span>
                <strong>{clienteSeleccionado.nombre}</strong>
              </div>

              <div>
                <span>Teléfono</span>
                <strong>{clienteSeleccionado.telefono}</strong>
              </div>

              <div>
                <span>Correo</span>
                <strong>{clienteSeleccionado.correo}</strong>
              </div>

              <div className="form-field form-field-full">
                <label htmlFor="direccionID">Dirección del servicio</label>

                <select
                  id="direccionID"
                  value={formulario.direccionID}
                  onChange={(e) =>
                    actualizarCampo("direccionID", e.target.value)
                  }
                  aria-invalid={!!errores.direccionID}
                >
                  <option value="">Seleccione una dirección</option>

                  {clienteSeleccionado.direcciones.map((direccion) => (
                    <option
                      key={direccion.direccionID}
                      value={direccion.direccionID}
                    >
                      {direccion.provincia}
                      {" - "}
                      {direccion.canton}
                      {" - "}
                      {direccion.distrito}
                      {" - "}
                      {direccion.direccionExacta}
                    </option>
                  ))}
                </select>

                <CampoError campo="direccionID" />
              </div>

              <div className="form-actions">
                <button
                  type="button"
                  className="secondary-button"
                  onClick={cambiarCliente}
                >
                  Cambiar cliente
                </button>
              </div>
            </div>
          )}

          {/* FORMULARIO */}

          <form className="client-form" onSubmit={manejarEnvio} noValidate>
            <div className="form-section-title">
              <h3>Programación</h3>
            </div>

            <div className="form-field">
              <label htmlFor="fechaServicio">Fecha del servicio</label>

              <input
                id="fechaServicio"
                type="date"
                min={fechaActual()}
                value={formulario.fechaServicio}
                onChange={(e) =>
                  actualizarCampo("fechaServicio", e.target.value)
                }
                aria-invalid={!!errores.fechaServicio}
              />

              <CampoError campo="fechaServicio" />
            </div>

            <div className="form-field">
              <label htmlFor="horaInicio">Hora de inicio</label>

              <input
                id="horaInicio"
                type="time"
                value={formulario.horaInicio}
                onChange={(e) => actualizarCampo("horaInicio", e.target.value)}
                aria-invalid={!!errores.horaInicio}
              />

              <CampoError campo="horaInicio" />
            </div>

            <div className="form-field">
              <label htmlFor="prioridad">Prioridad</label>

              <select
                id="prioridad"
                value={formulario.prioridad}
                onChange={(e) => actualizarCampo("prioridad", e.target.value)}
                aria-invalid={!!errores.prioridad}
              >
                <option value="Baja">Baja</option>
                <option value="Normal">Normal</option>
                <option value="Alta">Alta</option>
                <option value="Urgente">Urgente</option>
              </select>

              <CampoError campo="prioridad" />
            </div>

            <div className="form-field form-field-full">
              <label htmlFor="observaciones">Observaciones</label>

              <textarea
                id="observaciones"
                rows={4}
                maxLength={500}
                value={formulario.observaciones}
                onChange={(e) =>
                  actualizarCampo("observaciones", e.target.value)
                }
                placeholder="Detalle del trabajo solicitado por el cliente."
                aria-invalid={!!errores.observaciones}
              />

              <CampoError campo="observaciones" />
            </div>

            {/* SERVICIOS */}

            <div className="form-section-title">
              <h3>Servicios solicitados</h3>
            </div>

            <div className="form-field form-field-full">
              {cargandoServicios ? (
                <p>Cargando servicios...</p>
              ) : (
                <div className="table-scroll">
                  <table>
                    <thead>
                      <tr>
                        <th>Servicio</th>
                        <th>Precio</th>
                        <th>Cantidad</th>
                        <th>Acción</th>
                      </tr>
                    </thead>

                    <tbody>
                      {detalles.map((detalle, indice) => {
                        const servicio = servicios.find(
                          (item) =>
                            item.servicioId === Number(detalle.servicioID),
                        );

                        return (
                          <tr key={indice}>
                            <td>
                              <select
                                value={detalle.servicioID}
                                onChange={(e) =>
                                  actualizarDetalle(
                                    indice,
                                    "servicioID",
                                    e.target.value,
                                  )
                                }
                                aria-invalid={
                                  !!errores[`servicios[${indice}].servicioID`]
                                }
                              >
                                <option value="">Seleccione</option>

                                {servicios.map((servicioDisponible) => (
                                  <option
                                    key={servicioDisponible.servicioId}
                                    value={servicioDisponible.servicioId}
                                  >
                                    {servicioDisponible.codigo}
                                    {" - "}
                                    {servicioDisponible.nombre}
                                  </option>
                                ))}
                              </select>

                              <CampoError
                                campo={`servicios[${indice}].servicioID`}
                              />
                            </td>

                            <td>
                              {servicio
                                ? formatearColones(servicio.precioBase)
                                : "—"}
                            </td>

                            <td>
                              <input
                                type="number"
                                min="0.01"
                                step="0.01"
                                value={detalle.cantidad}
                                onChange={(e) =>
                                  actualizarDetalle(
                                    indice,
                                    "cantidad",
                                    e.target.value,
                                  )
                                }
                                aria-invalid={
                                  !!errores[`servicios[${indice}].cantidad`]
                                }
                              />

                              <CampoError
                                campo={`servicios[${indice}].cantidad`}
                              />
                            </td>

                            <td>
                              <button
                                type="button"
                                className="secondary-button"
                                onClick={() => eliminarServicio(indice)}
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
                onClick={agregarServicio}
              >
                Agregar servicio
              </button>

              <button
                type="button"
                className="secondary-button"
                onClick={() => setRegistroRapidoAbierto(true)}
              >
                ¿No existe? Registrar servicio nuevo
              </button>
            </div>

            {registroRapidoAbierto && (
              <RegistroRapidoServicio
                onRegistrado={(id, texto) => void servicioRegistrado(id, texto)}
                onCerrar={() => setRegistroRapidoAbierto(false)}
              />
            )}

            <div className="form-section-title">
              <h3>Resumen</h3>
            </div>

            <div className="form-field">
              <label htmlFor="estadoInicialOrden">Estado inicial</label>

              <input id="estadoInicialOrden" type="text" value="Pendiente" disabled />
            </div>

            <div className="form-field">
              <label htmlFor="montoEstimadoOrden">Monto estimado</label>

              <input
                id="montoEstimadoOrden"
                type="text"
                value={formatearColones(montoEstimado)}
                disabled
              />

              <small>
                Se calcula automáticamente según los servicios, cantidades e
                impuestos.
              </small>
            </div>

            <div className="form-actions">
              <button
                type="submit"
                className="primary-button"
                disabled={guardando || cargandoServicios}
              >
                {guardando ? "Creando orden..." : "Crear orden de servicio"}
              </button>
            </div>
          </form>
        </section>
      )}
    </div>
  );
}
