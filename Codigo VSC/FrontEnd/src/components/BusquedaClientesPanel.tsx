import { useState, type FormEvent } from "react";
import {
    buscarClientes,
    type ResultadoBusquedaClientes,
    } from "../api/clientesApi";

    export function BusquedaClientesPanel({ canRegister }: { canRegister: boolean }) {
    const [termino, setTermino] = useState("");
    const [resultado, setResultado] =
        useState<ResultadoBusquedaClientes | null>(null);
    const [buscando, setBuscando] = useState(false);
    const [error, setError] = useState("");

    async function ejecutarBusqueda(
        pagina = 1,
        terminoBusqueda = termino
    ) {
        const valor = terminoBusqueda.trim();

        if (!valor) {
        setError(
            "Ingrese una identificación, teléfono, correo, nombre o razón social."
        );
        return;
        }

        try {
        setBuscando(true);
        setError("");

        const datos = await buscarClientes(
            valor,
            pagina,
            10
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

    async function manejarBusqueda(
        event: FormEvent<HTMLFormElement>
    ) {
        event.preventDefault();
        await ejecutarBusqueda(1);
    }

    function limpiarBusqueda() {
        setTermino("");
        setResultado(null);
        setError("");
    }

    function irARegistro() {
        limpiarBusqueda();

        document
        .getElementById("registro-cliente")
        ?.scrollIntoView({
            behavior: "smooth",
        });
    }

    return (
        <section className="client-panel search-panel">
        <div className="client-panel-heading">
            <span className="eyebrow">CLIENTES</span>

            <h2>Buscar clientes</h2>

            <p>
            Busque por identificación, teléfono, correo,
            nombre o razón social.
            </p>
        </div>

        <form
            className="client-search-form"
            onSubmit={manejarBusqueda}
        >
            <div className="form-field search-field">
            <label htmlFor="buscarCliente">
                Datos del cliente
            </label>

            <input
                id="buscarCliente"
                type="search"
                value={termino}
                placeholder="Buscar cliente..."
                onChange={(event) =>
                setTermino(event.target.value)
                }
            />
            </div>

            <div className="search-actions">
            <button
                type="submit"
                className="primary-button"
                disabled={buscando}
            >
                {buscando ? "Buscando..." : "Buscar"}
            </button>

            {(termino || resultado) && (
                <button
                type="button"
                className="secondary-button"
                onClick={limpiarBusqueda}
                >
                Limpiar
                </button>
            )}
            </div>
        </form>

        {error && (
            <div className="client-search-message error-message">
            {error}
            </div>
        )}

        {resultado &&
            resultado.totalRegistros === 0 && (
            <div className="client-empty-state">
                <h3>No se encontraron clientes</h3>

                <p>
                No existe ningún cliente que coincida con
                los datos ingresados.
                </p>

                <div className="search-actions">
                <button
                    type="button"
                    className="secondary-button"
                    onClick={limpiarBusqueda}
                >
                    Limpiar filtros
                </button>

                {canRegister && <button
                    type="button"
                    className="primary-button"
                    onClick={irARegistro}
                >
                    Registrar cliente
                </button>}
                </div>
            </div>
            )}

        {resultado &&
            resultado.totalRegistros > 0 && (
            <>
                <div className="search-summary">
                <strong>
                    {resultado.totalRegistros}
                </strong>{" "}
                {resultado.totalRegistros === 1
                    ? "cliente encontrado"
                    : "clientes encontrados"}

                {resultado.coincidenciaExacta && (
                    <span className="exact-match">
                    Coincidencia exacta
                    </span>
                )}
                </div>

                <div className="client-results-wrapper">
                <table className="client-results-table">
                    <thead>
                    <tr>
                        <th>Identificación</th>
                        <th>Cliente</th>
                        <th>Teléfono</th>
                        <th>Correo</th>
                        <th>Estado</th>
                        <th>Dirección</th>
                    </tr>
                    </thead>

                    <tbody>
                    {resultado.clientes.map((cliente) => {
                        const direccion =
                        cliente.direcciones[0];

                        return (
                        <tr key={cliente.clienteID}>
                            <td>
                            {cliente.identificacion}
                            </td>

                            <td>
                            <strong>
                                {cliente.nombre}
                            </strong>

                            <div className="client-type">
                                {cliente.tipoCliente}
                            </div>
                            </td>

                            <td>{cliente.telefono}</td>

                            <td>{cliente.correo}</td>

                            <td>{cliente.estado}</td>

                            <td>
                            {direccion ? (
                                <>
                                <div>
                                    {
                                    direccion.direccionExacta
                                    }
                                </div>

                                <div className="client-type">
                                    {direccion.distrito},{" "}
                                    {direccion.canton},{" "}
                                    {direccion.provincia}
                                </div>
                                </>
                            ) : (
                                "Sin dirección"
                            )}
                            </td>
                        </tr>
                        );
                    })}
                    </tbody>
                </table>
                </div>

                {resultado.totalPaginas > 1 && (
                <div className="pagination">
                    <button
                    type="button"
                    className="secondary-button"
                    disabled={resultado.pagina <= 1}
                    onClick={() =>
                        ejecutarBusqueda(
                        resultado.pagina - 1
                        )
                    }
                    >
                    Anterior
                    </button>

                    <span>
                    Página {resultado.pagina} de{" "}
                    {resultado.totalPaginas}
                    </span>

                    <button
                    type="button"
                    className="secondary-button"
                    disabled={
                        resultado.pagina >=
                        resultado.totalPaginas
                    }
                    onClick={() =>
                        ejecutarBusqueda(
                        resultado.pagina + 1
                        )
                    }
                    >
                    Siguiente
                    </button>
                </div>
                )}
            </>
            )}
        </section>
    );
    }
