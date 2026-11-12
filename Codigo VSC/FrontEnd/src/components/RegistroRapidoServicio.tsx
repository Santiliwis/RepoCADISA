import { useEffect, useState, type FormEvent } from "react";
import { createPortal } from "react-dom";
import {
  obtenerCategoriasServicio,
  registrarServicio,
  ServicioValidationError,
  type CategoriaServicio,
} from "../api/serviciosApi";

type Props = {
  onRegistrado: (servicioId: number, mensaje: string) => void;
  onCerrar: () => void;
};

const IMPUESTOS = [13, 4, 2, 1, 0];

// Registro rápido de un servicio que todavía no existe, sin salir de «Crear orden».
// Usa la misma API que la pantalla de Servicios; el código lo asigna el sistema.
// Se dibuja en document.body: un formulario dentro del de la orden enviaría la orden.
export function RegistroRapidoServicio({ onRegistrado, onCerrar }: Props) {
  const [categorias, setCategorias] = useState<CategoriaServicio[]>([]);
  const [nombre, setNombre] = useState("");
  const [categoria, setCategoria] = useState("");
  const [precio, setPrecio] = useState("");
  const [impuesto, setImpuesto] = useState("13");
  const [unidad, setUnidad] = useState("Servicio");
  const [errores, setErrores] = useState<Record<string, string>>({});
  const [mensaje, setMensaje] = useState("");
  const [guardando, setGuardando] = useState(false);

  useEffect(() => {
    obtenerCategoriasServicio()
      .then((datos) => {
        setCategorias(datos);
        if (datos.length === 1) setCategoria(String(datos[0].categoriaServicioID));
      })
      .catch(() => setMensaje("No se pudieron cargar las categorías de servicio."));
  }, []);

  const cerrar = () => {
    if (!guardando) onCerrar();
  };

  const guardar = async (evento: FormEvent<HTMLFormElement>) => {
    evento.preventDefault();
    // En React el envío sigue subiendo por el árbol hasta el formulario de la orden.
    evento.stopPropagation();
    if (guardando) return;

    const locales: Record<string, string> = {};
    if (!nombre.trim()) locales.nombre = "El nombre es obligatorio.";
    if (!categoria) locales.categoriaServicioID = "Seleccione una categoría.";
    if (precio.trim() === "" || Number.isNaN(Number(precio)) || Number(precio) < 0)
      locales.precioBase = "Indique un precio válido, cero o mayor.";
    if (!unidad.trim()) locales.unidadCobro = "La unidad de cobro es obligatoria.";

    setErrores(locales);
    if (Object.keys(locales).length > 0) {
      setMensaje("Revise los datos indicados antes de guardar.");
      return;
    }

    setGuardando(true);
    setMensaje("");
    try {
      const respuesta = await registrarServicio({
        nombre: nombre.trim(),
        descripcion: nombre.trim(),
        categoriaServicioID: Number(categoria),
        unidadCobro: unidad.trim(),
        precioBase: Number(precio),
        impuesto: Number(impuesto),
        estado: "Activo",
      });
      onRegistrado(respuesta.servicioId, respuesta.mensaje);
    } catch (error) {
      if (error instanceof ServicioValidationError) setErrores(error.errores);
      setMensaje(error instanceof Error ? error.message : "No fue posible registrar el servicio.");
    } finally {
      setGuardando(false);
    }
  };

  const error = (campo: string) =>
    errores[campo] ? <span className="field-error">{errores[campo]}</span> : null;

  return createPortal(
    <div className="modal-backdrop" onClick={cerrar}>
      <div
        className="modal-panel"
        role="dialog"
        aria-modal="true"
        aria-labelledby="titulo-servicio-rapido"
        onClick={(evento) => evento.stopPropagation()}
        onKeyDown={(evento) => {
          if (evento.key === "Escape") cerrar();
        }}
      >
        <h3 id="titulo-servicio-rapido">Registrar servicio nuevo</h3>
        <p className="modal-subtitulo">
          Queda activo en el catálogo y se agrega a esta orden. El código se asigna automáticamente.
        </p>

        {mensaje && <div className="inline-error separado" role="alert">{mensaje}</div>}

        <form onSubmit={(evento) => void guardar(evento)} noValidate>
          <div className="form-field modal-campo">
            <label htmlFor="servicio-rapido-nombre">Nombre *</label>
            <input
              id="servicio-rapido-nombre"
              value={nombre}
              maxLength={100}
              onChange={(e) => setNombre(e.target.value)}
              disabled={guardando}
              aria-invalid={!!errores.nombre}
              autoFocus
            />
            {error("nombre")}
          </div>

          <div className="form-field modal-campo">
            <label htmlFor="servicio-rapido-categoria">Categoría *</label>
            <select
              id="servicio-rapido-categoria"
              value={categoria}
              onChange={(e) => setCategoria(e.target.value)}
              disabled={guardando}
              aria-invalid={!!errores.categoriaServicioID}
            >
              <option value="">Seleccione</option>
              {categorias.map((c) => (
                <option key={c.categoriaServicioID} value={c.categoriaServicioID}>
                  {c.descripcionCategoriaServicio}
                </option>
              ))}
            </select>
            {error("categoriaServicioID")}
          </div>

          <div className="form-field modal-campo">
            <label htmlFor="servicio-rapido-precio">Precio base (₡) *</label>
            <input
              id="servicio-rapido-precio"
              type="number"
              min="0"
              step="0.01"
              value={precio}
              onChange={(e) => setPrecio(e.target.value)}
              disabled={guardando}
              aria-invalid={!!errores.precioBase}
            />
            {error("precioBase")}
          </div>

          <div className="form-field modal-campo">
            <label htmlFor="servicio-rapido-impuesto">Impuesto (%) *</label>
            <select
              id="servicio-rapido-impuesto"
              value={impuesto}
              onChange={(e) => setImpuesto(e.target.value)}
              disabled={guardando}
            >
              {IMPUESTOS.map((valor) => (
                <option key={valor} value={valor}>{valor} %</option>
              ))}
            </select>
          </div>

          <div className="form-field modal-campo">
            <label htmlFor="servicio-rapido-unidad">Unidad de cobro *</label>
            <input
              id="servicio-rapido-unidad"
              value={unidad}
              maxLength={50}
              onChange={(e) => setUnidad(e.target.value)}
              disabled={guardando}
              aria-invalid={!!errores.unidadCobro}
            />
            {error("unidadCobro")}
          </div>

          <div className="modal-acciones">
            <button type="button" className="secondary-button" onClick={cerrar} disabled={guardando}>
              Cancelar
            </button>
            <button type="submit" className="primary-button" disabled={guardando}>
              {guardando ? "Guardando..." : "Registrar y agregar"}
            </button>
          </div>
        </form>
      </div>
    </div>,
    document.body,
  );
}
