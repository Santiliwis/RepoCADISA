import {
  useEffect,
  useState,
  type FormEvent,
} from "react";

import {
  ClienteValidationError,
  obtenerCantones,
  obtenerDistritos,
  obtenerProvincias,
  obtenerTiposPago,
  registrarCliente,
  type Canton,
  type Distrito,
  type Provincia,
  type TipoPago,
} from "../api/clientesApi";

import { BusquedaClientesPanel } from "../components/BusquedaClientesPanel";
import { useRouteLoaderData } from "react-router-dom";
import type { Session } from "../api/authApi";
import { PageHeading } from "../components/PageHeading";
import { Pestanas } from "../components/Pestanas";

type TipoCliente = "fisica" | "juridica";

type FormularioCliente = {
  tipoCliente: TipoCliente;
  identificacion: string;
  nombre: string;
  apellido1: string;
  apellido2: string;
  razonSocial: string;
  telefono: string;
  correo: string;
  provincia: string;
  canton: string;
  distrito: string;
  direccionExacta: string;
  tipoPago: string;
};

const formularioInicial: FormularioCliente = {
  tipoCliente: "fisica",
  identificacion: "",
  nombre: "",
  apellido1: "",
  apellido2: "",
  razonSocial: "",
  telefono: "",
  correo: "",
  provincia: "",
  canton: "",
  distrito: "",
  direccionExacta: "",
  tipoPago: "",
};

// Filtra el valor para dejar solo dígitos, respetando el máximo.
function soloDigitos(valor: string, maximo: number): string {
  return valor.replace(/\D/g, "").slice(0, maximo);
}

// Mapea las claves que devuelve el backend
// a las claves del formulario en el frontend.
const mapaErroresBackend: Record<string, keyof FormularioCliente> = {
  cedula: "identificacion",
  tipoClienteID: "tipoCliente",
  nombre: "nombre",
  apellido1: "apellido1",
  apellido2: "apellido2",
  razonSocial: "razonSocial",
  telefono: "telefono",
  correo: "correo",
  distritoID: "distrito",
  direccionExacta: "direccionExacta",
  tipoPagoID: "tipoPago",
};

export function ClientesPage() {
  const session = useRouteLoaderData("app") as Session;
  const canRegister = session.role === "Administrador";
  const [pestana, setPestana] = useState("buscar-cliente");

  const [formulario, setFormulario] =
    useState<FormularioCliente>(formularioInicial);

  const [provincias, setProvincias] = useState<Provincia[]>([]);
  const [cantones, setCantones] = useState<Canton[]>([]);
  const [distritos, setDistritos] = useState<Distrito[]>([]);
  const [tiposPago, setTiposPago] = useState<TipoPago[]>([]);

  const [guardando, setGuardando] = useState(false);
  const [errores, setErrores] = useState<Record<string, string>>({});
  const [mensajeGeneral, setMensajeGeneral] = useState("");
  const [mensajeExito, setMensajeExito] = useState("");

  useEffect(() => {
    async function cargarCatalogosIniciales() {
      try {
        const [datosProvincias, datosTiposPago] = await Promise.all([
          obtenerProvincias(),
          obtenerTiposPago(),
        ]);
        setProvincias(datosProvincias);
        setTiposPago(datosTiposPago);
      } catch {
        // silencioso
      }
    }
    cargarCatalogosIniciales();
  }, []);

  useEffect(() => {
    async function cargarCantones() {
      if (!formulario.provincia) {
        setCantones([]);
        return;
      }
      try {
        const datos = await obtenerCantones(Number(formulario.provincia));
        setCantones(datos);
      } catch {
        setCantones([]);
      }
    }
    cargarCantones();
  }, [formulario.provincia]);

  useEffect(() => {
    async function cargarDistritos() {
      if (!formulario.canton) {
        setDistritos([]);
        return;
      }
      try {
        const datos = await obtenerDistritos(Number(formulario.canton));
        setDistritos(datos);
      } catch {
        setDistritos([]);
      }
    }
    cargarDistritos();
  }, [formulario.canton]);

  function actualizarCampo(campo: keyof FormularioCliente, valor: string) {
    setFormulario((actual) => ({ ...actual, [campo]: valor }));
    setErrores((actuales) => {
      if (!actuales[campo]) return actuales;
      const copia = { ...actuales };
      delete copia[campo];
      return copia;
    });
    setMensajeGeneral("");
  }

  function cambiarTipoCliente(tipoCliente: TipoCliente) {
    setFormulario((actual) => ({
      ...actual,
      tipoCliente,
      nombre: "",
      apellido1: "",
      apellido2: "",
      razonSocial: "",
      identificacion: "",
    }));
    setErrores({});
    setMensajeGeneral("");
  }

  // Validación local: mismas reglas que el backend.
  function validarLocalmente(): Record<string, string> {
    const e: Record<string, string> = {};

    const cedulaDigitos = formulario.identificacion.replace(/\D/g, "");
    if (formulario.tipoCliente === "fisica") {
      if (cedulaDigitos.length !== 9)
        e.identificacion = "La cédula de persona física debe tener 9 dígitos.";

      if (!formulario.nombre.trim())
        e.nombre = "El nombre es obligatorio.";
      else if (formulario.nombre.trim().length > 100)
        e.nombre = "El nombre no puede exceder 100 caracteres.";

      if (!formulario.apellido1.trim())
        e.apellido1 = "El primer apellido es obligatorio.";
      else if (formulario.apellido1.trim().length > 100)
        e.apellido1 = "El primer apellido no puede exceder 100 caracteres.";

      if (formulario.apellido2.trim().length > 100)
        e.apellido2 = "El segundo apellido no puede exceder 100 caracteres.";
    } else {
      if (cedulaDigitos.length !== 10)
        e.identificacion = "La cédula jurídica debe tener 10 dígitos.";

      if (!formulario.razonSocial.trim())
        e.razonSocial = "La razón social es obligatoria.";
      else if (formulario.razonSocial.trim().length > 200)
        e.razonSocial = "La razón social no puede exceder 200 caracteres.";
    }

    const telDigitos = formulario.telefono.replace(/\D/g, "");
    if (telDigitos.length !== 8)
      e.telefono = "El teléfono debe tener 8 dígitos.";

    if (!formulario.correo.trim())
      e.correo = "El correo electrónico es obligatorio.";
    else if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(formulario.correo.trim()))
      e.correo = "Ingrese un correo válido, por ejemplo nombre@dominio.com.";

    if (!formulario.provincia) e.provincia = "Seleccione una provincia.";
    if (!formulario.canton) e.canton = "Seleccione un cantón.";
    if (!formulario.distrito) e.distrito = "Seleccione un distrito.";
    if (!formulario.tipoPago) e.tipoPago = "Seleccione una condición de pago.";

    if (!formulario.direccionExacta.trim())
      e.direccionExacta = "La dirección exacta es obligatoria.";
    else if (formulario.direccionExacta.trim().length > 300)
      e.direccionExacta = "La dirección no puede exceder 300 caracteres.";

    return e;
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

      const respuesta = await registrarCliente({
        tipoClienteID: formulario.tipoCliente === "fisica" ? 1 : 2,
        cedula: formulario.identificacion.trim(),
        nombre:
          formulario.tipoCliente === "fisica" ? formulario.nombre.trim() : "",
        apellido1:
          formulario.tipoCliente === "fisica"
            ? formulario.apellido1.trim()
            : "",
        apellido2:
          formulario.tipoCliente === "fisica"
            ? formulario.apellido2.trim()
            : "",
        razonSocial:
          formulario.tipoCliente === "juridica"
            ? formulario.razonSocial.trim()
            : "",
        telefono: formulario.telefono.trim(),
        correo: formulario.correo.trim(),
        distritoID: Number(formulario.distrito),
        direccionExacta: formulario.direccionExacta.trim(),
        tipoPagoID: Number(formulario.tipoPago),
        estadoID: 1,
      });

      setMensajeExito(
        `${respuesta.mensaje} Cliente ID: ${respuesta.clienteId}`
      );
      setFormulario(formularioInicial);
      setCantones([]);
      setDistritos([]);
    } catch (error) {
      if (error instanceof ClienteValidationError) {
        const mapeados: Record<string, string> = {};
        for (const [campoBackend, mensaje] of Object.entries(error.errores)) {
          const campoForm =
            mapaErroresBackend[campoBackend] ??
            (campoBackend as keyof FormularioCliente);
          mapeados[campoForm] = mensaje;
        }
        setErrores(mapeados);
        setMensajeGeneral(error.message);
      } else {
        setMensajeGeneral(
          error instanceof Error
            ? error.message
            : "No fue posible registrar el cliente."
        );
      }
    } finally {
      setGuardando(false);
    }
  }

  function CampoError({ campo }: { campo: string }) {
    return errores[campo] ? (
      <small className="field-error">{errores[campo]}</small>
    ) : null;
  }

  const maxCedula = formulario.tipoCliente === "fisica" ? 9 : 10;

  return (
    <div className="content">
      <PageHeading
        etiqueta="GESTIÓN DE CLIENTES"
        titulo="Clientes"
        descripcion="Busque, registre y actualice los expedientes de personas físicas y jurídicas."
      />

      {canRegister ? (
        <Pestanas
          etiqueta="Gestión de clientes"
          activa={pestana}
          onCambiar={setPestana}
          pestanas={[
            {
              id: "buscar-cliente",
              titulo: "Buscar",
              contenido: (
                <BusquedaClientesPanel
                  canRegister
                  onRegistrar={() => setPestana("registrar-cliente")}
                />
              ),
            },
            {
              id: "registrar-cliente",
              titulo: "Registrar",
              contenido: (
                  <section id="registro-cliente" className="client-panel">
                    <div className="client-panel-heading">
                      <span className="eyebrow">CLIENTES</span>
                      <h2>Registro de cliente</h2>
                      <p>
                        Registre una persona física o jurídica para incorporarla al
                        sistema CADISA.
                      </p>
                    </div>

                    {mensajeGeneral && (
                      <div className="inline-error" role="alert">
                        {mensajeGeneral}
                      </div>
                    )}

                    {mensajeExito && (
                      <div className="notice" role="status">
                        <strong>{mensajeExito}</strong>
                      </div>
                    )}

                    <form className="client-form" onSubmit={manejarEnvio} noValidate>
                      <div className="form-field">
                        <label htmlFor="tipoCliente">Tipo de cliente</label>
                        <select
                          id="tipoCliente"
                          value={formulario.tipoCliente}
                          onChange={(e) =>
                            cambiarTipoCliente(e.target.value as TipoCliente)
                          }
                        >
                          <option value="fisica">Persona física</option>
                          <option value="juridica">Persona jurídica</option>
                        </select>
                        <CampoError campo="tipoCliente" />
                      </div>

                      <div className="form-field">
                        <label htmlFor="identificacion">
                          {formulario.tipoCliente === "fisica"
                            ? "Cédula"
                            : "Cédula jurídica"}
                        </label>
                        <input
                          id="identificacion"
                          type="text"
                          inputMode="numeric"
                          value={formulario.identificacion}
                          maxLength={maxCedula}
                          onChange={(e) =>
                            actualizarCampo(
                              "identificacion",
                              soloDigitos(e.target.value, maxCedula)
                            )
                          }
                          aria-invalid={!!errores.identificacion}
                        />
                        <CampoError campo="identificacion" />
                      </div>

                      {formulario.tipoCliente === "fisica" ? (
                        <>
                          <div className="form-field">
                            <label htmlFor="nombre">Nombre</label>
                            <input
                              id="nombre"
                              type="text"
                              value={formulario.nombre}
                              onChange={(e) => actualizarCampo("nombre", e.target.value)}
                              aria-invalid={!!errores.nombre}
                            />
                            <CampoError campo="nombre" />
                          </div>

                          <div className="form-field">
                            <label htmlFor="apellido1">Primer apellido</label>
                            <input
                              id="apellido1"
                              type="text"
                              value={formulario.apellido1}
                              onChange={(e) =>
                                actualizarCampo("apellido1", e.target.value)
                              }
                              aria-invalid={!!errores.apellido1}
                            />
                            <CampoError campo="apellido1" />
                          </div>

                          <div className="form-field">
                            <label htmlFor="apellido2">Segundo apellido</label>
                            <input
                              id="apellido2"
                              type="text"
                              value={formulario.apellido2}
                              onChange={(e) =>
                                actualizarCampo("apellido2", e.target.value)
                              }
                              aria-invalid={!!errores.apellido2}
                            />
                            <CampoError campo="apellido2" />
                          </div>
                        </>
                      ) : (
                        <div className="form-field">
                          <label htmlFor="razonSocial">Razón social</label>
                          <input
                            id="razonSocial"
                            type="text"
                            value={formulario.razonSocial}
                            onChange={(e) =>
                              actualizarCampo("razonSocial", e.target.value)
                            }
                            aria-invalid={!!errores.razonSocial}
                          />
                          <CampoError campo="razonSocial" />
                        </div>
                      )}

                      <div className="form-section-title">
                        <h3>Contacto</h3>
                      </div>

                      <div className="form-field">
                        <label htmlFor="telefono">Teléfono</label>
                        <input
                          id="telefono"
                          type="tel"
                          inputMode="numeric"
                          value={formulario.telefono}
                          maxLength={8}
                          onChange={(e) =>
                            actualizarCampo("telefono", soloDigitos(e.target.value, 8))
                          }
                          placeholder="88888888"
                          aria-invalid={!!errores.telefono}
                        />
                        <CampoError campo="telefono" />
                      </div>

                      <div className="form-field">
                        <label htmlFor="correo">Correo electrónico</label>
                        <input
                          id="correo"
                          type="email"
                          value={formulario.correo}
                          onChange={(e) => actualizarCampo("correo", e.target.value)}
                          placeholder="cliente@correo.com"
                          aria-invalid={!!errores.correo}
                        />
                        <CampoError campo="correo" />
                      </div>

                      <div className="form-section-title">
                        <h3>Ubicación y pago</h3>
                      </div>

                      <div className="form-field">
                        <label htmlFor="provincia">Provincia</label>
                        <select
                          id="provincia"
                          value={formulario.provincia}
                          onChange={(e) => {
                            setFormulario((actual) => ({
                              ...actual,
                              provincia: e.target.value,
                              canton: "",
                              distrito: "",
                            }));
                            setDistritos([]);
                            setErrores((actuales) => {
                              const copia = { ...actuales };
                              delete copia.provincia;
                              delete copia.canton;
                              delete copia.distrito;
                              return copia;
                            });
                          }}
                          aria-invalid={!!errores.provincia}
                        >
                          <option value="">Seleccione una provincia</option>
                          {provincias.map((p) => (
                            <option key={p.provinciaID} value={p.provinciaID}>
                              {p.nombreProvincia}
                            </option>
                          ))}
                        </select>
                        <CampoError campo="provincia" />
                      </div>

                      <div className="form-field">
                        <label htmlFor="canton">Cantón</label>
                        <select
                          id="canton"
                          value={formulario.canton}
                          disabled={!formulario.provincia}
                          onChange={(e) => {
                            setFormulario((actual) => ({
                              ...actual,
                              canton: e.target.value,
                              distrito: "",
                            }));
                            setErrores((actuales) => {
                              const copia = { ...actuales };
                              delete copia.canton;
                              delete copia.distrito;
                              return copia;
                            });
                          }}
                          aria-invalid={!!errores.canton}
                        >
                          <option value="">Seleccione un cantón</option>
                          {cantones.map((c) => (
                            <option key={c.cantonID} value={c.cantonID}>
                              {c.nombreCanton}
                            </option>
                          ))}
                        </select>
                        <CampoError campo="canton" />
                      </div>

                      <div className="form-field">
                        <label htmlFor="distrito">Distrito</label>
                        <select
                          id="distrito"
                          value={formulario.distrito}
                          disabled={!formulario.canton}
                          onChange={(e) => actualizarCampo("distrito", e.target.value)}
                          aria-invalid={!!errores.distrito}
                        >
                          <option value="">Seleccione un distrito</option>
                          {distritos.map((d) => (
                            <option key={d.distritoID} value={d.distritoID}>
                              {d.nombreDistrito}
                            </option>
                          ))}
                        </select>
                        <CampoError campo="distrito" />
                      </div>

                      <div className="form-field">
                        <label htmlFor="tipoPago">Condición de pago</label>
                        <select
                          id="tipoPago"
                          value={formulario.tipoPago}
                          onChange={(e) => actualizarCampo("tipoPago", e.target.value)}
                          aria-invalid={!!errores.tipoPago}
                        >
                          <option value="">Seleccione una condición</option>
                          {tiposPago.map((tp) => (
                            <option key={tp.tipoPagoID} value={tp.tipoPagoID}>
                              {tp.descripcion}
                            </option>
                          ))}
                        </select>
                        <CampoError campo="tipoPago" />
                      </div>

                      <div className="form-field form-field-full">
                        <label htmlFor="direccionExacta">Dirección exacta</label>
                        <textarea
                          id="direccionExacta"
                          rows={4}
                          value={formulario.direccionExacta}
                          onChange={(e) =>
                            actualizarCampo("direccionExacta", e.target.value)
                          }
                          placeholder="Indique señas adicionales de la dirección."
                          aria-invalid={!!errores.direccionExacta}
                        />
                        <CampoError campo="direccionExacta" />
                      </div>

                      <div className="form-actions">
                        <button
                          type="submit"
                          className="primary-button"
                          disabled={guardando}
                        >
                          {guardando ? "Registrando..." : "Registrar cliente"}
                        </button>
                      </div>
                    </form>
                  </section>
              ),
            },
          ]}
        />
      ) : (
        <BusquedaClientesPanel canRegister={false} />
      )}
    </div>
  );
}
