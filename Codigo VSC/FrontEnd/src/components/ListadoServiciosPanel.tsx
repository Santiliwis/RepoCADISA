import { useEffect, useMemo, useState } from "react";
import {
  obtenerServicios,
  type CategoriaServicio,
  type ServicioListado,
} from "../api/serviciosApi";
import { formatearColones } from "../utils/formato";
import { BarraFiltros, CampoFiltro } from "./BarraFiltros";

type Props = {
  categorias: CategoriaServicio[];
  puedeEditar: boolean;
  onEditar: (servicioId: number) => void;
  // Cambia después de registrar o actualizar para volver a cargar la lista.
  version: number;
};

type Filtros = { texto: string; categoriaId: string; estado: string };

const filtrosVacios: Filtros = { texto: "", categoriaId: "", estado: "" };
const TAMANO_PAGINA = 10;

function normalizar(texto: string): string {
  return texto.normalize("NFD").replace(/[̀-ͯ]/g, "").toLocaleLowerCase("es");
}

// El catálogo de servicios es pequeño: se carga completo y se filtra en el navegador,
// así los filtros responden al escribir sin pulsar Buscar.
export function ListadoServiciosPanel({ categorias, puedeEditar, onEditar, version }: Props) {
  const [servicios, setServicios] = useState<ServicioListado[]>([]);
  // "Cargando" se deriva de qué versión de la lista ya llegó (sin setState dentro del efecto).
  const [versionCargada, setVersionCargada] = useState<number | null>(null);
  const cargando = versionCargada !== version;
  const [error, setError] = useState("");
  const [filtros, setFiltros] = useState<Filtros>(filtrosVacios);
  const [pagina, setPagina] = useState(1);

  useEffect(() => {
    const controller = new AbortController();
    obtenerServicios(controller.signal)
      .then((lista) => {
        setServicios(lista);
        setError("");
      })
      .catch((cause: unknown) => {
        if (cause instanceof DOMException && cause.name === "AbortError") return;
        setError(cause instanceof Error ? cause.message : "No fue posible cargar los servicios.");
      })
      .finally(() => {
        if (!controller.signal.aborted) setVersionCargada(version);
      });
    return () => controller.abort();
  }, [version]);

  const filtrados = useMemo(() => {
    const texto = normalizar(filtros.texto.trim());
    return servicios.filter((servicio) =>
      (!texto
        || normalizar(servicio.nombre).includes(texto)
        || normalizar(servicio.codigo).includes(texto))
      && (!filtros.categoriaId || String(servicio.categoriaServicioID) === filtros.categoriaId)
      && (!filtros.estado || servicio.estado === filtros.estado));
  }, [servicios, filtros]);

  const totalPaginas = Math.max(1, Math.ceil(filtrados.length / TAMANO_PAGINA));
  const paginaActual = Math.min(pagina, totalPaginas);
  const visibles = filtrados.slice((paginaActual - 1) * TAMANO_PAGINA, paginaActual * TAMANO_PAGINA);
  const hayFiltros = filtros.texto !== "" || filtros.categoriaId !== "" || filtros.estado !== "";
  const estados = [...new Set(servicios.map((servicio) => servicio.estado).filter(Boolean))].sort();

  function cambiarFiltro(campo: keyof Filtros, valor: string) {
    setFiltros((actual) => ({ ...actual, [campo]: valor }));
    setPagina(1);
  }

  return (
    <section className="order-tracking" aria-label="Listado de servicios">
      <BarraFiltros
        etiqueta="Filtrar servicios"
        onLimpiar={() => {
          setFiltros(filtrosVacios);
          setPagina(1);
        }}
        puedeLimpiar={hayFiltros}
      >
        <CampoFiltro id="filtroServicioTexto" etiqueta="Buscar" ancho="largo">
          <input
            id="filtroServicioTexto"
            type="search"
            placeholder="Nombre o código"
            value={filtros.texto}
            onChange={(e) => cambiarFiltro("texto", e.target.value)}
          />
        </CampoFiltro>
        <CampoFiltro id="filtroServicioCategoria" etiqueta="Categoría">
          <select
            id="filtroServicioCategoria"
            value={filtros.categoriaId}
            onChange={(e) => cambiarFiltro("categoriaId", e.target.value)}
          >
            <option value="">Todas las categorías</option>
            {categorias.map((categoria) => (
              <option key={categoria.categoriaServicioID} value={categoria.categoriaServicioID}>
                {categoria.descripcionCategoriaServicio}
              </option>
            ))}
          </select>
        </CampoFiltro>
        <CampoFiltro id="filtroServicioEstado" etiqueta="Estado" ancho="corto">
          <select
            id="filtroServicioEstado"
            value={filtros.estado}
            onChange={(e) => cambiarFiltro("estado", e.target.value)}
          >
            <option value="">Todos</option>
            {estados.map((estado) => (
              <option key={estado} value={estado}>{estado}</option>
            ))}
          </select>
        </CampoFiltro>
      </BarraFiltros>

      <p className="list-summary" role="status">
        {filtrados.length} {filtrados.length === 1 ? "servicio" : "servicios"}
        {hayFiltros ? " (filtrados)" : ""}
      </p>

      {error && <div className="inline-error separado" role="alert">{error}</div>}

      {cargando && <p className="order-loading" role="status">Cargando servicios...</p>}

      {!cargando && !error && filtrados.length === 0 && (
        <div className="client-empty-state">
          <h3>No se encontraron servicios</h3>
          <p>
            {hayFiltros
              ? "Ningún servicio cumple con los filtros. Pruebe con otros criterios."
              : "Cuando registre servicios, aparecerán aquí."}
          </p>
        </div>
      )}

      {!cargando && visibles.length > 0 && (
        <>
          <div className="order-list-scroll">
            <table className="order-list-table">
              <thead>
                <tr>
                  <th>Código</th>
                  <th>Servicio</th>
                  <th>Categoría</th>
                  <th>Unidad</th>
                  <th>Precio base</th>
                  <th>Impuesto</th>
                  <th>Estado</th>
                  {puedeEditar && <th>Acciones</th>}
                </tr>
              </thead>
              <tbody>
                {visibles.map((servicio) => (
                  <tr key={servicio.servicioId}>
                    {/* data-label: en celular cada fila se muestra como tarjeta, igual que en órdenes */}
                    <td className="celda-numero"><strong>{servicio.codigo}</strong></td>
                    <td className="celda-cliente" data-label="Servicio">{servicio.nombre}</td>
                    <td data-label="Categoría">{servicio.categoria || "—"}</td>
                    <td data-label="Unidad">{servicio.unidadCobro}</td>
                    <td data-label="Precio">{formatearColones(servicio.precioBase)}</td>
                    <td data-label="Impuesto">{servicio.impuesto} %</td>
                    <td className="celda-estado">
                      <span
                        className={servicio.estado === "Activo"
                          ? "order-state-pill estado-finalizada"
                          : "order-state-pill estado-otro"}
                      >
                        {servicio.estado || "Sin estado"}
                      </span>
                    </td>
                    {puedeEditar && (
                      <td className="order-row-actions">
                        <button
                          type="button"
                          className="secondary-button"
                          onClick={() => onEditar(servicio.servicioId)}
                          aria-label={`Editar ${servicio.nombre}`}
                        >
                          Editar
                        </button>
                      </td>
                    )}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {totalPaginas > 1 && (
            <nav className="order-pagination" aria-label="Paginación de servicios">
              <button
                type="button"
                className="secondary-button"
                onClick={() => setPagina(paginaActual - 1)}
                disabled={paginaActual <= 1}
              >
                Anterior
              </button>
              <span>Página {paginaActual} de {totalPaginas}</span>
              <button
                type="button"
                className="secondary-button"
                onClick={() => setPagina(paginaActual + 1)}
                disabled={paginaActual >= totalPaginas}
              >
                Siguiente
              </button>
            </nav>
          )}
        </>
      )}
    </section>
  );
}
