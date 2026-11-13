import { useCallback, useEffect, useState, type FormEvent } from "react";
import {
  consultarBitacoraAuditoria,
  type RegistroBitacoraAuditoria,
} from "../api/administracionApi";

const CATEGORIAS_POR_DEFECTO = [
  "Acceso y seguridad",
  "Clientes",
  "Servicios",
  "Órdenes",
  "Facturación y pagos",
  "Administración",
];

// RQNF-013: panel de consulta de la bitácora y auditoría de acciones críticas para el Administrador.
export function BitacoraAuditoriaPanel() {
  const [registros, setRegistros] = useState<RegistroBitacoraAuditoria[]>([]);
  const [categorias, setCategorias] = useState<string[]>(CATEGORIAS_POR_DEFECTO);
  const [categoria, setCategoria] = useState("");
  const [busqueda, setBusqueda] = useState("");
  const [limite, setLimite] = useState(50);
  const [cargando, setCargando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const cargar = useCallback(
    async (categoriaActual: string, busquedaActual: string, limiteActual: number) => {
      setCargando(true);
      setError(null);
      try {
        const respuesta = await consultarBitacoraAuditoria({
          categoria: categoriaActual || undefined,
          busqueda: busquedaActual || undefined,
          limite: limiteActual,
        });
        setRegistros(Array.isArray(respuesta?.registros) ? respuesta.registros : []);
        if (Array.isArray(respuesta?.categoriasDisponibles) && respuesta.categoriasDisponibles.length > 0) {
          setCategorias(respuesta.categoriasDisponibles);
        }
      } catch (err) {
        setError(err instanceof Error ? err.message : "No se pudo consultar la bitácora de auditoría.");
      } finally {
        setCargando(false);
      }
    },
    [],
  );

  useEffect(() => {
    void cargar("", "", 50);
  }, [cargar]);

  function manejarSubmit(evento: FormEvent<HTMLFormElement>) {
    evento.preventDefault();
    void cargar(categoria, busqueda, limite);
  }

  return (
    <section className="status-section" aria-labelledby="bitacora-auditoria-titulo">
      <div className="section-heading">
        <div>
          <span className="eyebrow">AUDITORÍA (RQNF-013)</span>
          <h2 id="bitacora-auditoria-titulo">Bitácora de acciones críticas</h2>
        </div>
        <button
          className="secondary-button"
          type="button"
          onClick={() => void cargar(categoria, busqueda, limite)}
          disabled={cargando}
        >
          {cargando ? "Consultando…" : "Actualizar bitácora"}
        </button>
      </div>

      <form className="filters-bar" onSubmit={manejarSubmit}>
        <label className="field">
          <span>Categoría</span>
          <select
            aria-label="Categoría de auditoría"
            value={categoria}
            onChange={(e) => {
              const nueva = e.target.value;
              setCategoria(nueva);
              void cargar(nueva, busqueda, limite);
            }}
          >
            <option value="">Todas las categorías</option>
            {categorias.map((cat) => (
              <option key={cat} value={cat}>
                {cat}
              </option>
            ))}
          </select>
        </label>

        <label className="field">
          <span>Buscar en bitácora</span>
          <input
            type="search"
            aria-label="Buscar en bitácora"
            placeholder="Usuario, operación, entidad o valor…"
            value={busqueda}
            onChange={(e) => setBusqueda(e.target.value)}
          />
        </label>

        <label className="field">
          <span>Límite</span>
          <select
            aria-label="Límite de registros"
            value={limite}
            onChange={(e) => {
              const nuevoLimite = Number(e.target.value);
              setLimite(nuevoLimite);
              void cargar(categoria, busqueda, nuevoLimite);
            }}
          >
            <option value={25}>25 registros</option>
            <option value={50}>50 registros</option>
            <option value={100}>100 registros</option>
          </select>
        </label>

        <button className="primary-button" type="submit" disabled={cargando}>
          Filtrar
        </button>
      </form>

      {error && (
        <div className="notice error" role="alert">
          {error}
        </div>
      )}

      <div className="table-wrap">
        <table className="data-table" aria-label="Registros de bitácora de auditoría">
          <thead>
            <tr>
              <th>Fecha (UTC / local)</th>
              <th>Usuario</th>
              <th>Categoría</th>
              <th>Entidad</th>
              <th>Operación</th>
              <th>Valores relevantes</th>
            </tr>
          </thead>
          <tbody>
            {registros.length === 0 ? (
              <tr>
                <td colSpan={6} className="empty-cell">
                  {cargando
                    ? "Cargando registros de auditoría…"
                    : "No se encontraron registros para el filtro seleccionado."}
                </td>
              </tr>
            ) : (
              registros.map((item) => (
                <tr key={item.bitacoraId}>
                  <td>{new Date(item.fechaUtc).toLocaleString("es-CR")}</td>
                  <td>{item.usuario}</td>
                  <td>{item.categoria}</td>
                  <td>{item.entidad}</td>
                  <td>
                    <strong>{item.operacion}</strong>
                  </td>
                  <td>{item.valoresRelevantes || "—"}</td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </section>
  );
}
