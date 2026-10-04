import {
  useEffect,
  useState,
  type FormEvent,
} from "react";

import {
  obtenerCategoriasServicio,
  registrarServicio,
  ServicioValidationError,
  type CategoriaServicio,
} from "../api/serviciosApi";

type FormularioServicio = {
  codigo: string;
  nombre: string;
  descripcion: string;
  categoriaServicioID: string;
  unidadCobro: string;
  precioBase: string;
  impuesto: string;
  estado: string;
};

const formularioInicial: FormularioServicio = {
  codigo: "",
  nombre: "",
  descripcion: "",
  categoriaServicioID: "",
  unidadCobro: "",
  precioBase: "",
  impuesto: "",
  estado: "Activo",
};

const impuestosPermitidos = [
  { valor: "0", texto: "0 %" },
  { valor: "1", texto: "1 %" },
  { valor: "2", texto: "2 %" },
  { valor: "4", texto: "4 %" },
  { valor: "13", texto: "13 %" },
];

export function ServiciosPage() {
  const [formulario, setFormulario] =
    useState<FormularioServicio>(formularioInicial);

  const [categorias, setCategorias] =
    useState<CategoriaServicio[]>([]);

  const [guardando, setGuardando] =
    useState(false);

  const [cargandoCategorias, setCargandoCategorias] =
    useState(true);

  const [errores, setErrores] =
    useState<Record<string, string>>({});

  const [mensajeGeneral, setMensajeGeneral] =
    useState("");

  const [mensajeExito, setMensajeExito] =
    useState("");

  useEffect(() => {
    async function cargarCategorias() {
      try {
        setCargandoCategorias(true);

        const datos =
          await obtenerCategoriasServicio();

        setCategorias(datos);
      } catch (error) {
        setMensajeGeneral(
          error instanceof Error
            ? error.message
            : "No fue posible cargar las categorías de servicio."
        );
      } finally {
        setCargandoCategorias(false);
      }
    }

    cargarCategorias();
  }, []);

  function actualizarCampo(
    campo: keyof FormularioServicio,
    valor: string
  ) {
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
  }

  function validarLocalmente():
    Record<string, string> {

    const nuevosErrores:
      Record<string, string> = {};

    if (!formulario.codigo.trim()) {
      nuevosErrores.codigo =
        "El código es obligatorio.";
    } else if (
      formulario.codigo.trim().length > 30
    ) {
      nuevosErrores.codigo =
        "El código no puede exceder 30 caracteres.";
    }

    if (!formulario.nombre.trim()) {
      nuevosErrores.nombre =
        "El nombre es obligatorio.";
    } else if (
      formulario.nombre.trim().length > 100
    ) {
      nuevosErrores.nombre =
        "El nombre no puede exceder 100 caracteres.";
    }

    if (!formulario.descripcion.trim()) {
      nuevosErrores.descripcion =
        "La descripción es obligatoria.";
    } else if (
      formulario.descripcion.trim().length > 250
    ) {
      nuevosErrores.descripcion =
        "La descripción no puede exceder 250 caracteres.";
    }

    if (!formulario.categoriaServicioID) {
      nuevosErrores.categoriaServicioID =
        "Seleccione una categoría.";
    }

    if (!formulario.unidadCobro.trim()) {
      nuevosErrores.unidadCobro =
        "La unidad de cobro es obligatoria.";
    } else if (
      formulario.unidadCobro.trim().length > 50
    ) {
      nuevosErrores.unidadCobro =
        "La unidad de cobro no puede exceder 50 caracteres.";
    }

    if (formulario.precioBase.trim() === "") {
      nuevosErrores.precioBase =
        "El precio base es obligatorio.";
    } else {
      const precio =
        Number(formulario.precioBase);

      if (Number.isNaN(precio)) {
        nuevosErrores.precioBase =
          "Ingrese un precio válido.";
      } else if (precio < 0) {
        nuevosErrores.precioBase =
          "El precio base no puede ser negativo.";
      }
    }

    if (formulario.impuesto === "") {
      nuevosErrores.impuesto =
        "Seleccione un impuesto.";
    } else {
      const impuesto =
        Number(formulario.impuesto);

      if (
        ![0, 1, 2, 4, 13].includes(impuesto)
      ) {
        nuevosErrores.impuesto =
          "El impuesto debe ser 0, 1, 2, 4 o 13.";
      }
    }

    return nuevosErrores;
  }

  async function manejarEnvio(
    event: FormEvent<HTMLFormElement>
  ) {
    event.preventDefault();

    setMensajeGeneral("");
    setMensajeExito("");

    const erroresLocales =
      validarLocalmente();

    if (
      Object.keys(erroresLocales).length > 0
    ) {
      setErrores(erroresLocales);

      setMensajeGeneral(
        "Revise los datos indicados antes de guardar."
      );

      return;
    }

    try {
      setGuardando(true);
      setErrores({});

      const respuesta =
        await registrarServicio({
          codigo:
            formulario.codigo.trim(),

          nombre:
            formulario.nombre.trim(),

          descripcion:
            formulario.descripcion.trim(),

          categoriaServicioID:
            Number(
              formulario.categoriaServicioID
            ),

          unidadCobro:
            formulario.unidadCobro.trim(),

          precioBase:
            Number(formulario.precioBase),

          impuesto:
            Number(formulario.impuesto),

          estado: "Activo",
        });

      setMensajeExito(
        `${respuesta.mensaje} Servicio ID: ${respuesta.servicioId}`
      );

      setFormulario(
        formularioInicial
      );
    } catch (error) {
      if (
        error instanceof
        ServicioValidationError
      ) {
        setErrores(error.errores);
        setMensajeGeneral(error.message);
      } else {
        setMensajeGeneral(
          error instanceof Error
            ? error.message
            : "No fue posible registrar el servicio."
        );
      }
    } finally {
      setGuardando(false);
    }
  }

  function CampoError({
    campo,
  }: {
    campo: string;
  }) {
    return errores[campo] ? (
      <small className="field-error">
        {errores[campo]}
      </small>
    ) : null;
  }

  return (
    <div className="content">
      <section className="client-panel">
        <div className="client-panel-heading">
          <span className="eyebrow">
            SERVICIOS
          </span>

          <h2>
            Registro de servicio
          </h2>

          <p>
            Registre los servicios de limpieza
            que podrán utilizarse posteriormente
            en las órdenes de servicio.
          </p>
        </div>

        {mensajeGeneral && (
          <div
            className="inline-error"
            role="alert"
          >
            {mensajeGeneral}
          </div>
        )}

        {mensajeExito && (
          <div
            className="inline-success"
            role="status"
          >
            {mensajeExito}
          </div>
        )}

        <form
          className="client-form"
          onSubmit={manejarEnvio}
          noValidate
        >
          <div className="form-field">
            <label htmlFor="codigo">
              Código
            </label>

            <input
              id="codigo"
              type="text"
              maxLength={30}
              value={formulario.codigo}
              onChange={(event) =>
                actualizarCampo(
                  "codigo",
                  event.target.value
                )
              }
              placeholder="Ej. LIM-001"
              aria-invalid={
                !!errores.codigo
              }
            />

            <CampoError campo="codigo" />
          </div>

          <div className="form-field">
            <label htmlFor="nombre">
              Nombre
            </label>

            <input
              id="nombre"
              type="text"
              maxLength={100}
              value={formulario.nombre}
              onChange={(event) =>
                actualizarCampo(
                  "nombre",
                  event.target.value
                )
              }
              placeholder="Ej. Limpieza general"
              aria-invalid={
                !!errores.nombre
              }
            />

            <CampoError campo="nombre" />
          </div>

          <div className="form-field form-field-full">
            <label htmlFor="descripcion">
              Descripción
            </label>

            <textarea
              id="descripcion"
              rows={4}
              maxLength={250}
              value={
                formulario.descripcion
              }
              onChange={(event) =>
                actualizarCampo(
                  "descripcion",
                  event.target.value
                )
              }
              placeholder="Detalle del servicio de limpieza."
              aria-invalid={
                !!errores.descripcion
              }
            />

            <CampoError campo="descripcion" />
          </div>

          <div className="form-section-title">
            <h3>
              Clasificación y cobro
            </h3>
          </div>

          <div className="form-field">
            <label htmlFor="categoriaServicioID">
              Categoría
            </label>

            <select
              id="categoriaServicioID"
              value={
                formulario.categoriaServicioID
              }
              disabled={cargandoCategorias}
              onChange={(event) =>
                actualizarCampo(
                  "categoriaServicioID",
                  event.target.value
                )
              }
              aria-invalid={
                !!errores.categoriaServicioID
              }
            >
              <option value="">
                {cargandoCategorias
                  ? "Cargando categorías..."
                  : "Seleccione una categoría"}
              </option>

              {categorias.map(
                (categoria) => (
                  <option
                    key={
                      categoria.categoriaServicioID
                    }
                    value={
                      categoria.categoriaServicioID
                    }
                  >
                    {
                      categoria.descripcionCategoriaServicio
                    }
                  </option>
                )
              )}
            </select>

            <CampoError
              campo="categoriaServicioID"
            />
          </div>

          <div className="form-field">
            <label htmlFor="unidadCobro">
              Unidad de cobro
            </label>

            <input
              id="unidadCobro"
              type="text"
              maxLength={50}
              value={
                formulario.unidadCobro
              }
              onChange={(event) =>
                actualizarCampo(
                  "unidadCobro",
                  event.target.value
                )
              }
              placeholder="Ej. Hora, metro², servicio"
              aria-invalid={
                !!errores.unidadCobro
              }
            />

            <CampoError
              campo="unidadCobro"
            />
          </div>

          <div className="form-field">
            <label htmlFor="precioBase">
              Precio base
            </label>

            <input
              id="precioBase"
              type="number"
              min="0"
              step="0.01"
              value={
                formulario.precioBase
              }
              onChange={(event) =>
                actualizarCampo(
                  "precioBase",
                  event.target.value
                )
              }
              placeholder="0.00"
              aria-invalid={
                !!errores.precioBase
              }
            />

            <CampoError
              campo="precioBase"
            />
          </div>

          <div className="form-field">
            <label htmlFor="impuesto">
              Impuesto
            </label>

            <select
              id="impuesto"
              value={formulario.impuesto}
              onChange={(event) =>
                actualizarCampo(
                  "impuesto",
                  event.target.value
                )
              }
              aria-invalid={
                !!errores.impuesto
              }
            >
              <option value="">
                Seleccione un impuesto
              </option>

              {impuestosPermitidos.map(
                (impuesto) => (
                  <option
                    key={impuesto.valor}
                    value={impuesto.valor}
                  >
                    {impuesto.texto}
                  </option>
                )
              )}
            </select>

            <CampoError campo="impuesto" />
          </div>

          <div className="form-field">
            <label htmlFor="estado">
              Estado
            </label>

            <input
              id="estado"
              type="text"
              value={formulario.estado}
              readOnly
            />

            <small>
              Todo servicio nuevo se registra
              inicialmente como activo.
            </small>
          </div>

          <div className="form-actions">
            <button
              type="submit"
              className="primary-button"
              disabled={
                guardando ||
                cargandoCategorias
              }
            >
              {guardando
                ? "Registrando..."
                : "Registrar servicio"}
            </button>
          </div>
        </form>
      </section>
    </div>
  );
}