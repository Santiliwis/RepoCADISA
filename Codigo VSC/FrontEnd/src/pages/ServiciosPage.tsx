import { useEffect, useState, type FormEvent } from "react";
import { useRouteLoaderData } from "react-router-dom";
import type { Session } from "../api/authApi";
import { ListadoServiciosPanel } from "../components/ListadoServiciosPanel";
import { PageHeading } from "../components/PageHeading";
import { Pestanas } from "../components/Pestanas";
import { normalizarRol } from "../utils/roles";
import {
  actualizarServicio,
  obtenerCategoriasServicio,
  obtenerServicioPorId,
  registrarServicio,
  ServicioValidationError,
  type CategoriaServicio,
  type ServicioDetalle,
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

type FormularioEdicionServicio = {
  descripcion: string;
  categoriaServicioID: string;
  unidadCobro: string;
  precioBase: string;
  impuesto: string;
  estado: string;
};

const formularioInicial: FormularioServicio = {
  codigo: "", nombre: "", descripcion: "", categoriaServicioID: "",
  unidadCobro: "", precioBase: "", impuesto: "", estado: "Activo",
};

const formularioEdicionInicial: FormularioEdicionServicio = {
  descripcion: "", categoriaServicioID: "", unidadCobro: "",
  precioBase: "", impuesto: "", estado: "Activo",
};

const impuestosPermitidos = [
  { valor: "0", texto: "0 %" },
  { valor: "1", texto: "1 %" },
  { valor: "2", texto: "2 %" },
  { valor: "4", texto: "4 %" },
  { valor: "13", texto: "13 %" },
];

export function ServiciosPage() {
  const session = useRouteLoaderData("app") as Session | undefined;
  // Consultar un servicio por ID para editarlo es solo del Administrador en la API.
  const esAdministrador = normalizarRol(session?.role ?? "") === "administrador";
  const [versionListado, setVersionListado] = useState(0);
  const [pestana, setPestana] = useState("listado-servicios");
  // REGISTRO
  const [formulario, setFormulario] = useState<FormularioServicio>(formularioInicial);
  const [categorias, setCategorias] = useState<CategoriaServicio[]>([]);
  const [guardando, setGuardando] = useState(false);
  const [cargandoCategorias, setCargandoCategorias] = useState(true);
  const [errores, setErrores] = useState<Record<string, string>>({});
  const [mensajeGeneral, setMensajeGeneral] = useState("");
  const [mensajeExito, setMensajeExito] = useState("");

  // ACTUALIZACIÓN
  const [servicioIdBusqueda, setServicioIdBusqueda] = useState("");
  const [servicioEditando, setServicioEditando] = useState<ServicioDetalle | null>(null);
  const [formularioEdicion, setFormularioEdicion] =
    useState<FormularioEdicionServicio>(formularioEdicionInicial);
  const [cargandoServicio, setCargandoServicio] = useState(false);
  const [guardandoEdicion, setGuardandoEdicion] = useState(false);
  const [erroresEdicion, setErroresEdicion] = useState<Record<string, string>>({});
  const [mensajeEdicion, setMensajeEdicion] = useState("");
  const [errorEdicion, setErrorEdicion] = useState("");

  useEffect(() => {
    async function cargarCategorias() {
      try {
        setCargandoCategorias(true);
        setCategorias(await obtenerCategoriasServicio());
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

  // =========================================================
  // REGISTRAR SERVICIO
  // =========================================================

  function actualizarCampo(campo: keyof FormularioServicio, valor: string) {
    setFormulario((actual) => ({ ...actual, [campo]: valor }));

    setErrores((actuales) => {
      if (!actuales[campo]) return actuales;

      const copia = { ...actuales };
      delete copia[campo];
      return copia;
    });

    setMensajeGeneral("");
    setMensajeExito("");
  }

  function validarLocalmente(): Record<string, string> {
    const nuevosErrores: Record<string, string> = {};

    if (!formulario.codigo.trim())
      nuevosErrores.codigo = "El código es obligatorio.";
    else if (!/^\d+$/.test(formulario.codigo.trim()))
      nuevosErrores.codigo = "El código solo puede contener números.";
    else if (formulario.codigo.trim().length > 3)
      nuevosErrores.codigo = "El código no puede exceder 3 dígitos.";

    if (!formulario.nombre.trim())
      nuevosErrores.nombre = "El nombre es obligatorio.";
    else if (formulario.nombre.trim().length > 100)
      nuevosErrores.nombre = "El nombre no puede exceder 100 caracteres.";

    if (!formulario.descripcion.trim())
      nuevosErrores.descripcion = "La descripción es obligatoria.";
    else if (formulario.descripcion.trim().length > 250)
      nuevosErrores.descripcion = "La descripción no puede exceder 250 caracteres.";

    if (!formulario.categoriaServicioID)
      nuevosErrores.categoriaServicioID = "Seleccione una categoría.";

    if (!formulario.unidadCobro.trim())
      nuevosErrores.unidadCobro = "La unidad de cobro es obligatoria.";
    else if (formulario.unidadCobro.trim().length > 50)
      nuevosErrores.unidadCobro = "La unidad de cobro no puede exceder 50 caracteres.";

    if (formulario.precioBase.trim() === "") {
      nuevosErrores.precioBase = "El precio base es obligatorio.";
    } else {
      const precio = Number(formulario.precioBase);

      if (Number.isNaN(precio))
        nuevosErrores.precioBase = "Ingrese un precio válido.";
      else if (precio < 0)
        nuevosErrores.precioBase = "El precio base no puede ser negativo.";
    }

    if (formulario.impuesto === "")
      nuevosErrores.impuesto = "Seleccione un impuesto.";
    else if (![0, 1, 2, 4, 13].includes(Number(formulario.impuesto)))
      nuevosErrores.impuesto = "El impuesto debe ser 0, 1, 2, 4 o 13.";

    return nuevosErrores;
  }

  async function manejarEnvio(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    setMensajeGeneral("");
    setMensajeExito("");

    const erroresLocales = validarLocalmente();

    if (Object.keys(erroresLocales).length > 0) {
      setErrores(erroresLocales);
      setMensajeGeneral("Revise los datos indicados antes de guardar.");
      return;
    }

    try {
      setGuardando(true);
      setErrores({});

      const respuesta = await registrarServicio({
        codigo: formulario.codigo.trim(),
        nombre: formulario.nombre.trim(),
        descripcion: formulario.descripcion.trim(),
        categoriaServicioID: Number(formulario.categoriaServicioID),
        unidadCobro: formulario.unidadCobro.trim(),
        precioBase: Number(formulario.precioBase),
        impuesto: Number(formulario.impuesto),
        estado: "Activo",
      });

      setMensajeExito(
        `${respuesta.mensaje} Servicio ID: ${respuesta.servicioId}`
      );

      setFormulario(formularioInicial);
      setVersionListado((v) => v + 1);
    } catch (error) {
      if (error instanceof ServicioValidationError) {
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

  // =========================================================
  // ACTUALIZAR SERVICIO
  // =========================================================

  function actualizarCampoEdicion(
    campo: keyof FormularioEdicionServicio,
    valor: string
  ) {
    setFormularioEdicion((actual) => ({ ...actual, [campo]: valor }));

    setErroresEdicion((actuales) => {
      if (!actuales[campo]) return actuales;

      const copia = { ...actuales };
      delete copia[campo];
      return copia;
    });

    setErrorEdicion("");
    setMensajeEdicion("");
  }

  async function buscarServicio(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    await cargarServicio(servicioIdBusqueda);
  }

  function editarDesdeListado(servicioId: number) {
    setServicioIdBusqueda(String(servicioId));
    setPestana("actualizar-servicio");
    void cargarServicio(String(servicioId));
  }

  async function cargarServicio(idTexto: string) {
    setErrorEdicion("");
    setMensajeEdicion("");
    setErroresEdicion({});

    const servicioId = Number(idTexto);

    if (
      !idTexto.trim() ||
      !Number.isInteger(servicioId) ||
      servicioId <= 0
    ) {
      setServicioEditando(null);
      setErrorEdicion("Ingrese un ID de servicio válido.");
      return;
    }

    try {
      setCargandoServicio(true);

      const servicio = await obtenerServicioPorId(servicioId);

      setServicioEditando(servicio);

      setFormularioEdicion({
        descripcion: servicio.descripcion,
        categoriaServicioID: String(servicio.categoriaServicioID),
        unidadCobro: servicio.unidadCobro,
        precioBase: String(servicio.precioBase),
        impuesto: String(servicio.impuesto),
        estado: servicio.estado,
      });
    } catch (error) {
      setServicioEditando(null);
      setFormularioEdicion(formularioEdicionInicial);

      setErrorEdicion(
        error instanceof Error
          ? error.message
          : "No fue posible cargar el servicio."
      );
    } finally {
      setCargandoServicio(false);
    }
  }

  function validarEdicion(): Record<string, string> {
    const nuevosErrores: Record<string, string> = {};

    if (!formularioEdicion.descripcion.trim())
      nuevosErrores.descripcion = "La descripción es obligatoria.";
    else if (formularioEdicion.descripcion.trim().length > 250)
      nuevosErrores.descripcion =
        "La descripción no puede exceder 250 caracteres.";

    if (!formularioEdicion.categoriaServicioID)
      nuevosErrores.categoriaServicioID = "Seleccione una categoría.";

    if (!formularioEdicion.unidadCobro.trim())
      nuevosErrores.unidadCobro = "La unidad de cobro es obligatoria.";
    else if (formularioEdicion.unidadCobro.trim().length > 50)
      nuevosErrores.unidadCobro =
        "La unidad de cobro no puede exceder 50 caracteres.";

    if (formularioEdicion.precioBase.trim() === "") {
      nuevosErrores.precioBase = "El precio base es obligatorio.";
    } else {
      const precio = Number(formularioEdicion.precioBase);

      if (Number.isNaN(precio))
        nuevosErrores.precioBase = "Ingrese un precio válido.";
      else if (precio < 0)
        nuevosErrores.precioBase = "El precio base no puede ser negativo.";
    }

    if (formularioEdicion.impuesto === "")
      nuevosErrores.impuesto = "Seleccione un impuesto.";
    else if (
      ![0, 1, 2, 4, 13].includes(Number(formularioEdicion.impuesto))
    )
      nuevosErrores.impuesto =
        "El impuesto debe ser 0, 1, 2, 4 o 13.";

    if (!["Activo", "Inactivo"].includes(formularioEdicion.estado))
      nuevosErrores.estado = "Seleccione un estado válido.";

    return nuevosErrores;
  }

  async function manejarActualizacion(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    if (!servicioEditando) return;

    setErrorEdicion("");
    setMensajeEdicion("");

    const erroresLocales = validarEdicion();

    if (Object.keys(erroresLocales).length > 0) {
      setErroresEdicion(erroresLocales);
      setErrorEdicion("Revise los datos indicados antes de guardar.");
      return;
    }

    try {
      setGuardandoEdicion(true);
      setErroresEdicion({});

      const respuesta = await actualizarServicio(
        servicioEditando.servicioId,
        {
          descripcion: formularioEdicion.descripcion.trim(),
          categoriaServicioID: Number(
            formularioEdicion.categoriaServicioID
          ),
          unidadCobro: formularioEdicion.unidadCobro.trim(),
          precioBase: Number(formularioEdicion.precioBase),
          impuesto: Number(formularioEdicion.impuesto),
          estado: formularioEdicion.estado,
        }
      );

      setMensajeEdicion(respuesta.mensaje);
      setVersionListado((v) => v + 1);

      setServicioEditando((actual) =>
        actual
          ? {
              ...actual,
              descripcion: formularioEdicion.descripcion.trim(),
              categoriaServicioID: Number(
                formularioEdicion.categoriaServicioID
              ),
              unidadCobro: formularioEdicion.unidadCobro.trim(),
              precioBase: Number(formularioEdicion.precioBase),
              impuesto: Number(formularioEdicion.impuesto),
              estado: formularioEdicion.estado,
            }
          : actual
      );
    } catch (error) {
      if (error instanceof ServicioValidationError) {
        setErroresEdicion(error.errores);
        setErrorEdicion(error.message);
      } else {
        setErrorEdicion(
          error instanceof Error
            ? error.message
            : "No fue posible actualizar el servicio."
        );
      }
    } finally {
      setGuardandoEdicion(false);
    }
  }

  function CampoError({ campo }: { campo: string }) {
    return errores[campo]
      ? <small className="field-error">{errores[campo]}</small>
      : null;
  }

  function CampoErrorEdicion({ campo }: { campo: string }) {
    return erroresEdicion[campo]
      ? <small className="field-error">{erroresEdicion[campo]}</small>
      : null;
  }


  return (
    <div className="content">
      <PageHeading
        etiqueta="CATÁLOGO"
        titulo="Servicios"
        descripcion="Consulte, registre y actualice los servicios de limpieza que se usan en las órdenes."
      />

      <Pestanas
        etiqueta="Gestión de servicios"
        activa={pestana}
        onCambiar={setPestana}
        pestanas={[
          {
            id: "listado-servicios",
            titulo: "Listado",
            contenido: (
              <ListadoServiciosPanel
                categorias={categorias}
                puedeEditar={esAdministrador}
                onEditar={editarDesdeListado}
                version={versionListado}
              />
            ),
          },
          {
            id: "registrar-servicio",
            titulo: "Registrar",
            contenido: (
              <section className="client-panel">
                <div className="client-panel-heading">
                  <span className="eyebrow">SERVICIOS</span>
                  <h2>Registro de servicio</h2>
                  <p>
                    Registre los servicios de limpieza que podrán utilizarse
                    posteriormente en las órdenes de servicio.
                  </p>
                </div>

                {mensajeGeneral &&
                  <div className="inline-error" role="alert">
                    {mensajeGeneral}
                  </div>
                }

                {mensajeExito &&
                  <div className="inline-success" role="status">
                    {mensajeExito}
                  </div>
                }

                <form className="client-form" onSubmit={manejarEnvio} noValidate>

                  <div className="form-field">
                    <label htmlFor="codigo">Código</label>

                    <input
                      id="codigo"
                      type="text"
                      inputMode="numeric"
                      pattern="[0-9]*"
                      maxLength={3}
                      value={formulario.codigo}
                      onChange={(e) =>
                        actualizarCampo(
                          "codigo",
                          e.target.value.replace(/\D/g, "")
                        )
                      }
                      placeholder="Ej. 001"
                      aria-invalid={!!errores.codigo}
                    />

                    <CampoError campo="codigo" />
                  </div>

                  <div className="form-field">
                    <label htmlFor="nombre">Nombre</label>

                    <input
                      id="nombre"
                      type="text"
                      maxLength={100}
                      value={formulario.nombre}
                      onChange={(e) =>
                        actualizarCampo("nombre", e.target.value)
                      }
                      placeholder="Ej. Limpieza general"
                      aria-invalid={!!errores.nombre}
                    />

                    <CampoError campo="nombre" />
                  </div>

                  <div className="form-field form-field-full">
                    <label htmlFor="descripcion">Descripción</label>

                    <textarea
                      id="descripcion"
                      rows={4}
                      maxLength={250}
                      value={formulario.descripcion}
                      onChange={(e) =>
                        actualizarCampo("descripcion", e.target.value)
                      }
                      placeholder="Detalle del servicio de limpieza."
                      aria-invalid={!!errores.descripcion}
                    />

                    <CampoError campo="descripcion" />
                  </div>

                  <div className="form-section-title">
                    <h3>Clasificación y cobro</h3>
                  </div>

                  <div className="form-field">
                    <label htmlFor="categoriaServicioID">Categoría</label>

                    <select
                      id="categoriaServicioID"
                      value={formulario.categoriaServicioID}
                      disabled={cargandoCategorias}
                      onChange={(e) =>
                        actualizarCampo(
                          "categoriaServicioID",
                          e.target.value
                        )
                      }
                      aria-invalid={!!errores.categoriaServicioID}
                    >
                      <option value="">
                        {cargandoCategorias
                          ? "Cargando categorías..."
                          : "Seleccione una categoría"}
                      </option>

                      {categorias.map((categoria) => (
                        <option
                          key={categoria.categoriaServicioID}
                          value={categoria.categoriaServicioID}
                        >
                          {categoria.descripcionCategoriaServicio}
                        </option>
                      ))}
                    </select>

                    <CampoError campo="categoriaServicioID" />
                  </div>

                  <div className="form-field">
                    <label htmlFor="unidadCobro">Unidad de cobro</label>

                    <input
                      id="unidadCobro"
                      type="text"
                      maxLength={50}
                      value={formulario.unidadCobro}
                      onChange={(e) =>
                        actualizarCampo("unidadCobro", e.target.value)
                      }
                      placeholder="Ej. Hora, metro², servicio"
                      aria-invalid={!!errores.unidadCobro}
                    />

                    <CampoError campo="unidadCobro" />
                  </div>

                  <div className="form-field">
                    <label htmlFor="precioBase">Precio base</label>

                    <input
                      id="precioBase"
                      type="number"
                      min="0"
                      step="0.01"
                      value={formulario.precioBase}
                      onChange={(e) =>
                        actualizarCampo("precioBase", e.target.value)
                      }
                      placeholder="0.00"
                      aria-invalid={!!errores.precioBase}
                    />

                    <CampoError campo="precioBase" />
                  </div>

                  <div className="form-field">
                    <label htmlFor="impuesto">Impuesto</label>

                    <select
                      id="impuesto"
                      value={formulario.impuesto}
                      onChange={(e) =>
                        actualizarCampo("impuesto", e.target.value)
                      }
                      aria-invalid={!!errores.impuesto}
                    >
                      <option value="">
                        Seleccione un impuesto
                      </option>

                      {impuestosPermitidos.map((impuesto) => (
                        <option
                          key={impuesto.valor}
                          value={impuesto.valor}
                        >
                          {impuesto.texto}
                        </option>
                      ))}
                    </select>

                    <CampoError campo="impuesto" />
                  </div>

                  <div className="form-field">
                    <label htmlFor="estado">Estado</label>

                    <input
                      id="estado"
                      type="text"
                      value={formulario.estado}
                      readOnly
                    />

                    <small>
                      Todo servicio nuevo se registra inicialmente como activo.
                    </small>
                  </div>

                  <div className="form-actions">
                    <button
                      type="submit"
                      className="primary-button"
                      disabled={guardando || cargandoCategorias}
                    >
                      {guardando
                        ? "Registrando..."
                        : "Registrar servicio"}
                    </button>
                  </div>

                </form>
              </section>
            ),
          },
          {
            id: "actualizar-servicio",
            titulo: "Actualizar",
            contenido: (
              <section className="client-panel">
                <div className="client-panel-heading">

                  <h2>Actualizar servicio</h2>

                  <p>
                    Busque un servicio por su ID y actualice su descripción,
                    categoría, unidad de cobro, precio, impuesto o estado.
                  </p>
                </div>

                {errorEdicion &&
                  <div className="inline-error" role="alert">
                    {errorEdicion}
                  </div>
                }

                {mensajeEdicion &&
                  <div className="inline-success" role="status">
                    {mensajeEdicion}
                  </div>
                }

                <form
                  className="client-form"
                  onSubmit={buscarServicio}
                  noValidate
                >
                  <div className="form-field">
                    <label htmlFor="servicioIdBusqueda">
                      ID del servicio
                    </label>

                    <input
                      id="servicioIdBusqueda"
                      type="number"
                      min="1"
                      step="1"
                      value={servicioIdBusqueda}
                      onChange={(e) =>
                        setServicioIdBusqueda(e.target.value)
                      }
                      placeholder="Ej. 1"
                    />
                  </div>

                  <div className="form-actions">
                    <button
                      type="submit"
                      className="primary-button"
                      disabled={cargandoServicio}
                    >
                      {cargandoServicio
                        ? "Buscando..."
                        : "Buscar servicio"}
                    </button>
                  </div>
                </form>

                {servicioEditando && (
                  <form
                    className="client-form"
                    onSubmit={manejarActualizacion}
                    noValidate
                  >

                    <div className="form-field">
                      <label htmlFor="editarCodigo">Código</label>

                      <input
                        id="editarCodigo"
                        type="text"
                        value={servicioEditando.codigo}
                        readOnly
                      />

                      <small>
                        El código no se modifica en esta funcionalidad.
                      </small>
                    </div>

                    <div className="form-field">
                      <label htmlFor="editarNombre">Nombre</label>

                      <input
                        id="editarNombre"
                        type="text"
                        value={servicioEditando.nombre}
                        readOnly
                      />

                      <small>
                        El nombre no se modifica en esta funcionalidad.
                      </small>
                    </div>

                    <div className="form-field form-field-full">
                      <label htmlFor="editarDescripcion">
                        Descripción
                      </label>

                      <textarea
                        id="editarDescripcion"
                        rows={4}
                        maxLength={250}
                        value={formularioEdicion.descripcion}
                        onChange={(e) =>
                          actualizarCampoEdicion(
                            "descripcion",
                            e.target.value
                          )
                        }
                        aria-invalid={!!erroresEdicion.descripcion}
                      />

                      <CampoErrorEdicion campo="descripcion" />
                    </div>

                    <div className="form-section-title">
                      <h3>Clasificación y cobro</h3>
                    </div>

                    <div className="form-field">
                      <label htmlFor="editarCategoriaServicioID">
                        Categoría
                      </label>

                      <select
                        id="editarCategoriaServicioID"
                        value={formularioEdicion.categoriaServicioID}
                        disabled={cargandoCategorias}
                        onChange={(e) =>
                          actualizarCampoEdicion(
                            "categoriaServicioID",
                            e.target.value
                          )
                        }
                        aria-invalid={
                          !!erroresEdicion.categoriaServicioID
                        }
                      >
                        <option value="">
                          Seleccione una categoría
                        </option>

                        {categorias.map((categoria) => (
                          <option
                            key={categoria.categoriaServicioID}
                            value={categoria.categoriaServicioID}
                          >
                            {categoria.descripcionCategoriaServicio}
                          </option>
                        ))}
                      </select>

                      <CampoErrorEdicion campo="categoriaServicioID" />
                    </div>

                    <div className="form-field">
                      <label htmlFor="editarUnidadCobro">
                        Unidad de cobro
                      </label>

                      <input
                        id="editarUnidadCobro"
                        type="text"
                        maxLength={50}
                        value={formularioEdicion.unidadCobro}
                        onChange={(e) =>
                          actualizarCampoEdicion(
                            "unidadCobro",
                            e.target.value
                          )
                        }
                        aria-invalid={!!erroresEdicion.unidadCobro}
                      />

                      <CampoErrorEdicion campo="unidadCobro" />
                    </div>

                    <div className="form-field">
                      <label htmlFor="editarPrecioBase">
                        Precio base
                      </label>

                      <input
                        id="editarPrecioBase"
                        type="number"
                        min="0"
                        step="0.01"
                        value={formularioEdicion.precioBase}
                        onChange={(e) =>
                          actualizarCampoEdicion(
                            "precioBase",
                            e.target.value
                          )
                        }
                        aria-invalid={!!erroresEdicion.precioBase}
                      />

                      <CampoErrorEdicion campo="precioBase" />
                    </div>

                    <div className="form-field">
                      <label htmlFor="editarImpuesto">
                        Impuesto
                      </label>

                      <select
                        id="editarImpuesto"
                        value={formularioEdicion.impuesto}
                        onChange={(e) =>
                          actualizarCampoEdicion(
                            "impuesto",
                            e.target.value
                          )
                        }
                        aria-invalid={!!erroresEdicion.impuesto}
                      >
                        <option value="">
                          Seleccione un impuesto
                        </option>

                        {impuestosPermitidos.map((impuesto) => (
                          <option
                            key={impuesto.valor}
                            value={impuesto.valor}
                          >
                            {impuesto.texto}
                          </option>
                        ))}
                      </select>

                      <CampoErrorEdicion campo="impuesto" />
                    </div>

                    <div className="form-field">
                      <label htmlFor="editarEstado">
                        Estado
                      </label>

                      <select
                        id="editarEstado"
                        value={formularioEdicion.estado}
                        onChange={(e) =>
                          actualizarCampoEdicion(
                            "estado",
                            e.target.value
                          )
                        }
                        aria-invalid={!!erroresEdicion.estado}
                      >
                        <option value="Activo">Activo</option>
                        <option value="Inactivo">Inactivo</option>
                      </select>

                      <CampoErrorEdicion campo="estado" />

                      <small>
                        Al marcarlo como inactivo, el servicio conserva su historial.
                      </small>
                    </div>

                    <div className="form-actions">
                      <button
                        type="submit"
                        className="primary-button"
                        disabled={
                          guardandoEdicion ||
                          cargandoCategorias
                        }
                      >
                        {guardandoEdicion
                          ? "Guardando..."
                          : "Guardar cambios"}
                      </button>
                    </div>

                  </form>
                )}

              </section>
            ),
          },
        ]}
      />
    </div>
  );
}