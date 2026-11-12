import { useEffect, useState, type FormEvent } from "react";
import {
    actualizarCliente,
    buscarClientes,
    ClienteValidationError,
    obtenerCantones,
    obtenerCliente,
    obtenerDistritos,
    obtenerProvincias,
    obtenerTiposPago,
    type ActualizarClienteRequest,
    type Canton,
    type ClienteBusquedaResultado,
    type Distrito,
    type Provincia,
    type ResultadoBusquedaClientes,
    type TipoPago,
    } from "../api/clientesApi";
import { claseEstado } from "../utils/estadosOrden";
import { BarraFiltros, CampoFiltro } from "./BarraFiltros";
import { CambiarEstadoRegistro } from "./CambiarEstadoRegistro";
import { Paginacion } from "./Paginacion";

    export function BusquedaClientesPanel({
      canRegister,
    }: {
      canRegister: boolean;
    }) {
    const [termino, setTermino] = useState("");
    const [tipo, setTipo] = useState("");
    const [estado, setEstado] = useState("");
    const [resultado, setResultado] =
        useState<ResultadoBusquedaClientes | null>(null);
    const [buscando, setBuscando] = useState(false);
    const [error, setError] = useState("");
    // RM-10-02: cliente al que el administrador le cambia el estado.
    const [cambioEstado, setCambioEstado] = useState<ClienteBusquedaResultado | null>(null);
    const [avisoEstado, setAvisoEstado] = useState("");

    //RM-02-02 - EXPEDIENTE Y EDICIÓN
    const [expediente, setExpediente] =
        useState<ClienteBusquedaResultado | null>(null);
    const [cargandoExpediente, setCargandoExpediente] = useState(false);
    const [editando, setEditando] = useState(false);
    const [guardando, setGuardando] = useState(false);
    const [mensajeEdicion, setMensajeEdicion] = useState("");
    const [erroresEdicion, setErroresEdicion] =
        useState<Record<string, string>>({});

    const [provincias, setProvincias] =
        useState<Provincia[]>([]);
    const [cantones, setCantones] =
        useState<Canton[]>([]);
    const [distritos, setDistritos] =
        useState<Distrito[]>([]);
    const [tiposPago, setTiposPago] =
        useState<TipoPago[]>([]);

    const [provinciaSeleccionada, setProvinciaSeleccionada] =
        useState("");
    const [cantonSeleccionado, setCantonSeleccionado] =
        useState("");

    const [formularioEdicion, setFormularioEdicion] =
        useState<ActualizarClienteRequest>({
            identificacion: "",
            telefono: "",
            correo: "",
            distritoID: 0,
            direccionExacta: "",
            tipoPagoID: 0,
        });

    // Listado: al abrir la sección se muestran todos los clientes; el término y los
    // filtros lo acotan. La búsqueda y la paginación las hace la API.
    async function ejecutarBusqueda(
        pagina = 1,
        terminoBusqueda = termino,
        filtros = { tipo, estado }
    ) {
        const valor = terminoBusqueda.trim();

        try {
        setBuscando(true);
        setError("");
        setExpediente(null);
        setEditando(false);

        const datos = await buscarClientes(
            valor,
            pagina,
            10,
            filtros
        );

        setResultado(datos);
        } catch (excepcion) {
        setResultado(null);

        setError(
            excepcion instanceof Error
            ? excepcion.message
            : "No fue posible buscar los clientes."
        );
        } finally {
        setBuscando(false);
        }
    }

    function limpiarBusqueda() {
        setTermino("");
        setTipo("");
        setEstado("");
        setError("");
        setExpediente(null);
        setEditando(false);
        setMensajeEdicion("");
        setErroresEdicion({});
        void ejecutarBusqueda(1, "", { tipo: "", estado: "" });
    }

    function cambiarFiltro(campo: "tipo" | "estado", valor: string) {
        const filtros = { tipo, estado, [campo]: valor };
        if (campo === "tipo") setTipo(valor); else setEstado(valor);
        void ejecutarBusqueda(1, termino, filtros);
    }

    useEffect(() => {
        void ejecutarBusqueda(1, "", { tipo: "", estado: "" });
        // Solo al abrir la sección.
        // eslint-disable-next-line react-hooks/exhaustive-deps
    }, []);

    //RM-02-02 - ABRIR EXPEDIENTE
    async function abrirExpediente(
        clienteId: number
    ) {
        try {
        setCargandoExpediente(true);
        setError("");
        setMensajeEdicion("");
        setErroresEdicion({});

        const cliente =
            await obtenerCliente(clienteId);

        setExpediente(cliente);
        setEditando(false);
        } catch (excepcion) {
        setError(
            excepcion instanceof Error
            ? excepcion.message
            : "No fue posible cargar el expediente del cliente."
        );
        } finally {
        setCargandoExpediente(false);
        }
    }

    //RM-02-02 - PREPARAR EDICIÓN
    async function iniciarEdicion() {
        if (!expediente || !canRegister)
        return;

        const direccion =
        expediente.direcciones[0];

        try {
        setError("");
        setMensajeEdicion("");
        setErroresEdicion({});

        const [
            datosProvincias,
            datosTiposPago,
        ] = await Promise.all([
            obtenerProvincias(),
            obtenerTiposPago(),
        ]);

        setProvincias(datosProvincias);
        setTiposPago(datosTiposPago);

        if (direccion) {
            const datosCantones =
            await obtenerCantones(
                direccion.provinciaID
            );

            const datosDistritos =
            await obtenerDistritos(
                direccion.cantonID
            );

            setCantones(datosCantones);
            setDistritos(datosDistritos);

            setProvinciaSeleccionada(
            direccion.provinciaID.toString()
            );

            setCantonSeleccionado(
            direccion.cantonID.toString()
            );
        } else {
            setCantones([]);
            setDistritos([]);
            setProvinciaSeleccionada("");
            setCantonSeleccionado("");
        }

        setFormularioEdicion({
            identificacion:
            expediente.identificacion,
            telefono:
            expediente.telefono,
            correo:
            expediente.correo,
            distritoID:
            direccion?.distritoID ?? 0,
            direccionExacta:
            direccion?.direccionExacta ?? "",
            tipoPagoID:
            expediente.tipoPagoID ?? 0,
        });

        setEditando(true);
        } catch (excepcion) {
        setError(
            excepcion instanceof Error
            ? excepcion.message
            : "No fue posible preparar la edición del cliente."
        );
        }
    }

    async function cambiarProvincia(
        valor: string
    ) {
        setProvinciaSeleccionada(valor);
        setCantonSeleccionado("");
        setCantones([]);
        setDistritos([]);

        setFormularioEdicion(
        (actual) => ({
            ...actual,
            distritoID: 0,
        })
        );

        if (!valor)
        return;

        const datos =
        await obtenerCantones(
            Number(valor)
        );

        setCantones(datos);
    }

    async function cambiarCanton(
        valor: string
    ) {
        setCantonSeleccionado(valor);
        setDistritos([]);

        setFormularioEdicion(
        (actual) => ({
            ...actual,
            distritoID: 0,
        })
        );

        if (!valor)
        return;

        const datos =
        await obtenerDistritos(
            Number(valor)
        );

        setDistritos(datos);
    }

    //RM-02-02 - GUARDAR CAMBIOS
    async function guardarEdicion(
        event: FormEvent<HTMLFormElement>
    ) {
        event.preventDefault();

        if (!expediente)
        return;

        try {
        setGuardando(true);
        setMensajeEdicion("");
        setErroresEdicion({});

        const respuesta =
            await actualizarCliente(
            expediente.clienteID,
            formularioEdicion
            );

        const clienteActualizado =
            await obtenerCliente(
            expediente.clienteID
            );

        await ejecutarBusqueda(
            resultado?.pagina ?? 1,
            termino
        );

        setExpediente(
            clienteActualizado
        );

        setEditando(false);

        setMensajeEdicion(
            respuesta.mensaje
        );
        } catch (excepcion) {
        if (
            excepcion instanceof
            ClienteValidationError
        ) {
            setMensajeEdicion(
            excepcion.message
            );

            setErroresEdicion(
            excepcion.errores
            );
        } else {
            setMensajeEdicion(
            excepcion instanceof Error
                ? excepcion.message
                : "No fue posible actualizar el cliente."
            );
        }
        } finally {
        setGuardando(false);
        }
    }

    return (
        <section className="search-panel">
        <BarraFiltros
            etiqueta="Buscar clientes"
            onBuscar={() => void ejecutarBusqueda(1)}
            onLimpiar={limpiarBusqueda}
            puedeLimpiar={Boolean(termino || tipo || estado)}
            filtrosActivos={[tipo, estado].filter(Boolean).length}
            masFiltros={
                <>
                    <CampoFiltro id="filtroClienteTipo" etiqueta="Tipo de cliente">
                        <select id="filtroClienteTipo" value={tipo} onChange={(e) => cambiarFiltro("tipo", e.target.value)}>
                            <option value="">Todos</option>
                            <option value="1">Persona física</option>
                            <option value="2">Persona jurídica</option>
                        </select>
                    </CampoFiltro>
                    <CampoFiltro id="filtroClienteEstado" etiqueta="Estado">
                        <select id="filtroClienteEstado" value={estado} onChange={(e) => cambiarFiltro("estado", e.target.value)}>
                            <option value="">Todos</option>
                            <option value="Activo">Activo</option>
                            <option value="Pendiente">Pendiente</option>
                            <option value="Inactivo">Inactivo</option>
                        </select>
                    </CampoFiltro>
                </>
            }
        >
            <CampoFiltro id="buscarCliente" etiqueta="Datos del cliente" ancho="largo">
                <input
                    id="buscarCliente"
                    type="search"
                    value={termino}
                    placeholder="Identificación, teléfono, correo o nombre"
                    onChange={(event) => setTermino(event.target.value)}
                />
            </CampoFiltro>
        </BarraFiltros>

        {buscando && <p className="data-loading" role="status">Buscando clientes...</p>}

        {avisoEstado && (
            <div className="inline-success separado" role="status">
                {avisoEstado}
            </div>
        )}

        {error && (
            <div className="inline-error separado" role="alert">
                {error}
            </div>
        )}

        {resultado && resultado.totalRegistros === 0 && (
            <div className="list-empty-state">
                <h3>No se encontraron clientes</h3>
                <p>
                    {termino || tipo || estado
                        ? "Ningún cliente coincide con la búsqueda o los filtros."
                        : "Cuando registre clientes, aparecerán aquí."}
                </p>
                <div className="search-actions">
                    <button type="button" className="secondary-button" onClick={limpiarBusqueda}>
                        Limpiar
                    </button>
                </div>
            </div>
        )}

        {resultado && resultado.totalRegistros > 0 && (
            <div className="data-list">
                <p className="list-summary" role="status">
                    {resultado.totalRegistros}{" "}
                    {resultado.totalRegistros === 1 ? "cliente" : "clientes"}
                    {termino || tipo || estado ? " (filtrados)" : ""}
                    {resultado.coincidenciaExacta && (
                        <span className="exact-match">Coincidencia exacta</span>
                    )}
                </p>

                <div className="data-list-scroll">
                    <table className="data-list-table">
                        <thead>
                            <tr>
                                <th>Identificación</th>
                                <th>Cliente</th>
                                <th>Teléfono</th>
                                <th>Correo</th>
                                <th>Dirección</th>
                                <th>Estado</th>
                                <th>Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                            {resultado.clientes.map((cliente) => {
                                const direccion = cliente.direcciones[0];
                                return (
                                    <tr key={cliente.clienteID}>
                                        {/* data-label: en celular cada fila se muestra como tarjeta, igual que en órdenes */}
                                        <td className="celda-principal"><strong>{cliente.identificacion}</strong></td>
                                        <td className="celda-titulo" data-label="Cliente">
                                            <span>
                                                {cliente.nombre}
                                                <span className="client-type">{cliente.tipoCliente}</span>
                                            </span>
                                        </td>
                                        <td data-label="Teléfono">{cliente.telefono || "—"}</td>
                                        <td data-label="Correo">{cliente.correo || "—"}</td>
                                        <td data-label="Dirección">
                                            {direccion
                                                ? `${direccion.distrito}, ${direccion.canton}, ${direccion.provincia}`
                                                : "Sin dirección"}
                                        </td>
                                        <td className="celda-estado">
                                            <span className={claseEstado(cliente.estado)}>{cliente.estado}</span>
                                        </td>
                                        <td className="data-list-actions">
                                            <button
                                                type="button"
                                                className="secondary-button"
                                                disabled={cargandoExpediente}
                                                onClick={() => abrirExpediente(cliente.clienteID)}
                                                aria-label={`Ver expediente de ${cliente.nombre}`}
                                            >
                                                Ver expediente
                                            </button>
                                            {canRegister && (cliente.estado === "Activo" || cliente.estado === "Inactivo") && (
                                                <button
                                                    type="button"
                                                    className="secondary-button"
                                                    onClick={() => setCambioEstado(cliente)}
                                                    aria-label={`${cliente.estado === "Activo" ? "Desactivar" : "Reactivar"} a ${cliente.nombre}`}
                                                >
                                                    {cliente.estado === "Activo" ? "Desactivar" : "Reactivar"}
                                                </button>
                                            )}
                                        </td>
                                    </tr>
                                );
                            })}
                        </tbody>
                    </table>
                </div>

                {resultado.totalPaginas > 1 && (
                    <Paginacion
                        etiqueta="Paginación de clientes"
                        pagina={resultado.pagina}
                        totalPaginas={resultado.totalPaginas}
                        onCambiar={(pagina) => void ejecutarBusqueda(pagina)}
                        deshabilitado={buscando}
                    />
                )}
            </div>
        )}

        {expediente && (
            <div
            id="expediente-cliente"
            className="client-file"
            >
            <div className="client-file-heading">
                <div>
                <span className="eyebrow">
                    EXPEDIENTE
                </span>

                <h3>
                    {expediente.nombre}
                </h3>

                <p>
                    {expediente.tipoCliente}
                    {" · "}
                    {expediente.estado}
                </p>
                </div>

                <div className="search-actions">
                {canRegister &&
                    !editando && (
                    <button
                        type="button"
                        className="primary-button"
                        onClick={iniciarEdicion}
                    >
                        Editar cliente
                    </button>
                    )}

                <button
                    type="button"
                    className="secondary-button"
                    onClick={() => {
                    setExpediente(null);
                    setEditando(false);
                    }}
                >
                    Cerrar
                </button>
                </div>
            </div>

            {!editando ? (
                <div className="client-file-grid">
                <div>
                    <span>
                    Identificación
                    </span>

                    <strong>
                    {
                        expediente.identificacion
                    }
                    </strong>
                </div>

                <div>
                    <span>Teléfono</span>
                    <strong>
                    {expediente.telefono}
                    </strong>
                </div>

                <div>
                    <span>Correo</span>
                    <strong>
                    {expediente.correo}
                    </strong>
                </div>

                <div>
                    <span>
                    Condición de pago
                    </span>

                    <strong>
                    {expediente.tipoPago}
                    </strong>
                </div>

                <div className="client-file-full">
                    <span>Dirección</span>

                    <strong>
                    {expediente.direcciones[0]
                        ? `${expediente.direcciones[0].direccionExacta}, ${expediente.direcciones[0].distrito}, ${expediente.direcciones[0].canton}, ${expediente.direcciones[0].provincia}`
                        : "Sin dirección"}
                    </strong>
                </div>
                </div>
            ) : (
                <form
                className="client-form client-edit-form"
                onSubmit={guardarEdicion}
                >
                <div className="form-field">
                    <label htmlFor="editarIdentificacion">
                    Identificación
                    </label>

                    <input
                    id="editarIdentificacion"
                    value={
                        formularioEdicion.identificacion
                    }
                    disabled
                    />

                    {erroresEdicion.identificacion && (
                    <small className="field-error">
                        {
                        erroresEdicion.identificacion
                        }
                    </small>
                    )}
                </div>

                <div className="form-field">
                    <label htmlFor="editarTelefono">
                    Teléfono
                    </label>

                    <input
                    id="editarTelefono"
                    value={
                        formularioEdicion.telefono
                    }
                    onChange={(event) =>
                        setFormularioEdicion(
                        (actual) => ({
                            ...actual,
                            telefono:
                            event.target.value,
                        })
                        )
                    }
                    />

                    {erroresEdicion.telefono && (
                    <small className="field-error">
                        {
                        erroresEdicion.telefono
                        }
                    </small>
                    )}
                </div>

                <div className="form-field">
                    <label htmlFor="editarCorreo">
                    Correo
                    </label>

                    <input
                    id="editarCorreo"
                    type="email"
                    value={
                        formularioEdicion.correo
                    }
                    onChange={(event) =>
                        setFormularioEdicion(
                        (actual) => ({
                            ...actual,
                            correo:
                            event.target.value,
                        })
                        )
                    }
                    />

                    {erroresEdicion.correo && (
                    <small className="field-error">
                        {erroresEdicion.correo}
                    </small>
                    )}
                </div>

                <div className="form-field">
                    <label htmlFor="editarTipoPago">
                    Condición de pago
                    </label>

                    <select
                    id="editarTipoPago"
                    value={
                        formularioEdicion.tipoPagoID
                    }
                    onChange={(event) =>
                        setFormularioEdicion(
                        (actual) => ({
                            ...actual,
                            tipoPagoID:
                            Number(
                                event.target.value
                            ),
                        })
                        )
                    }
                    >
                    <option value={0}>
                        Seleccione una condición
                    </option>

                    {tiposPago.map(
                        (tipoPago) => (
                        <option
                            key={
                            tipoPago.tipoPagoID
                            }
                            value={
                            tipoPago.tipoPagoID
                            }
                        >
                            {
                            tipoPago.descripcion
                            }
                        </option>
                        )
                    )}
                    </select>

                    {erroresEdicion.tipoPagoID && (
                    <small className="field-error">
                        {
                        erroresEdicion.tipoPagoID
                        }
                    </small>
                    )}
                </div>

                <div className="form-field">
                    <label htmlFor="editarProvincia">
                    Provincia
                    </label>

                    <select
                    id="editarProvincia"
                    value={
                        provinciaSeleccionada
                    }
                    onChange={(event) =>
                        void cambiarProvincia(
                        event.target.value
                        )
                    }
                    >
                    <option value="">
                        Seleccione una provincia
                    </option>

                    {provincias.map(
                        (provincia) => (
                        <option
                            key={
                            provincia.provinciaID
                            }
                            value={
                            provincia.provinciaID
                            }
                        >
                            {
                            provincia.nombreProvincia
                            }
                        </option>
                        )
                    )}
                    </select>
                </div>

                <div className="form-field">
                    <label htmlFor="editarCanton">
                    Cantón
                    </label>

                    <select
                    id="editarCanton"
                    value={
                        cantonSeleccionado
                    }
                    disabled={
                        !provinciaSeleccionada
                    }
                    onChange={(event) =>
                        void cambiarCanton(
                        event.target.value
                        )
                    }
                    >
                    <option value="">
                        Seleccione un cantón
                    </option>

                    {cantones.map(
                        (canton) => (
                        <option
                            key={
                            canton.cantonID
                            }
                            value={
                            canton.cantonID
                            }
                        >
                            {
                            canton.nombreCanton
                            }
                        </option>
                        )
                    )}
                    </select>
                </div>

                <div className="form-field">
                    <label htmlFor="editarDistrito">
                    Distrito
                    </label>

                    <select
                    id="editarDistrito"
                    value={
                        formularioEdicion.distritoID
                    }
                    disabled={
                        !cantonSeleccionado
                    }
                    onChange={(event) =>
                        setFormularioEdicion(
                        (actual) => ({
                            ...actual,
                            distritoID:
                            Number(
                                event.target.value
                            ),
                        })
                        )
                    }
                    >
                    <option value={0}>
                        Seleccione un distrito
                    </option>

                    {distritos.map(
                        (distrito) => (
                        <option
                            key={
                            distrito.distritoID
                            }
                            value={
                            distrito.distritoID
                            }
                        >
                            {
                            distrito.nombreDistrito
                            }
                        </option>
                        )
                    )}
                    </select>

                    {erroresEdicion.distritoID && (
                    <small className="field-error">
                        {
                        erroresEdicion.distritoID
                        }
                    </small>
                    )}
                </div>

                <div className="form-field form-field-full">
                    <label htmlFor="editarDireccion">
                    Dirección exacta
                    </label>

                    <textarea
                    id="editarDireccion"
                    rows={3}
                    value={
                        formularioEdicion.direccionExacta
                    }
                    onChange={(event) =>
                        setFormularioEdicion(
                        (actual) => ({
                            ...actual,
                            direccionExacta:
                            event.target.value,
                        })
                        )
                    }
                    />

                    {erroresEdicion.direccionExacta && (
                    <small className="field-error">
                        {
                        erroresEdicion.direccionExacta
                        }
                    </small>
                    )}
                </div>

                {mensajeEdicion && (
                    <div className="form-field-full client-search-message">
                    {mensajeEdicion}
                    </div>
                )}

                <div className="form-actions">
                    <button
                    type="button"
                    className="secondary-button"
                    onClick={() => {
                        setEditando(false);
                        setErroresEdicion({});
                        setMensajeEdicion("");
                    }}
                    >
                    Cancelar
                    </button>

                    <button
                    type="submit"
                    className="primary-button"
                    disabled={guardando}
                    >
                    {guardando
                    ? "Guardando..."
                    : "Guardar cambios"}
                    </button>
                </div>
                </form>
            )}
            </div>
        )}

        {cambioEstado && (
            <CambiarEstadoRegistro
                tipo="cliente"
                id={cambioEstado.clienteID}
                nombre={cambioEstado.nombre}
                activo={cambioEstado.estado === "Activo"}
                onCerrar={() => setCambioEstado(null)}
                onHecho={(mensaje) => {
                    setCambioEstado(null);
                    setAvisoEstado(mensaje);
                    void ejecutarBusqueda(resultado?.pagina ?? 1);
                }}
            />
        )}
        </section>
    );
    }
