import {
  useEffect,
  useState,
  type FormEvent,
} from "react";

import {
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

type TipoCliente =
  | "fisica"
  | "juridica";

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

export function ClientesPage() {
  const session = useRouteLoaderData("app") as Session;
  const canRegister = session.role === "Administrador";
  const [formulario, setFormulario] =
    useState<FormularioCliente>(
      formularioInicial
    );

  const [provincias, setProvincias] =
    useState<Provincia[]>([]);

  const [cantones, setCantones] =
    useState<Canton[]>([]);

  const [distritos, setDistritos] =
    useState<Distrito[]>([]);

  const [tiposPago, setTiposPago] =
    useState<TipoPago[]>([]);

  const [guardando, setGuardando] =
    useState(false);

  useEffect(() => {
    async function cargarCatalogosIniciales() {
      try {
        const [
          datosProvincias,
          datosTiposPago,
        ] = await Promise.all([
          obtenerProvincias(),
          obtenerTiposPago(),
        ]);

        setProvincias(
          datosProvincias
        );

        setTiposPago(
          datosTiposPago
        );
      } catch (error) {
        const mensaje =
          error instanceof Error
            ? error.message
            : "No fue posible cargar los catálogos.";

        alert(mensaje);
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
        const datos =
          await obtenerCantones(
            Number(
              formulario.provincia
            )
          );

        setCantones(datos);
      } catch (error) {
        console.error(error);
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
        const datos =
          await obtenerDistritos(
            Number(
              formulario.canton
            )
          );

        setDistritos(datos);
      } catch (error) {
        console.error(error);
        setDistritos([]);
      }
    }

    cargarDistritos();
  }, [formulario.canton]);

  function actualizarCampo(
    campo: keyof FormularioCliente,
    valor: string
  ) {
    setFormulario(
      (actual) => ({
        ...actual,
        [campo]: valor,
      })
    );
  }

  function cambiarTipoCliente(
    tipoCliente: TipoCliente
  ) {
    setFormulario(
      (actual) => ({
        ...actual,
        tipoCliente,
        nombre: "",
        apellido1: "",
        apellido2: "",
        razonSocial: "",
      })
    );
  }

  async function manejarEnvio(
    event: FormEvent<HTMLFormElement>
  ) {
    event.preventDefault();

    if (
      !formulario.identificacion.trim()
    ) {
      alert(
        "La identificación es obligatoria."
      );

      return;
    }

    if (
      formulario.tipoCliente ===
        "fisica" &&
      (!formulario.nombre.trim() ||
        !formulario.apellido1.trim())
    ) {
      alert(
        "El nombre y el primer apellido son obligatorios."
      );

      return;
    }

    if (
      formulario.tipoCliente ===
        "juridica" &&
      !formulario.razonSocial.trim()
    ) {
      alert(
        "La razón social es obligatoria."
      );

      return;
    }

    if (
      !formulario.telefono.trim()
    ) {
      alert(
        "El teléfono es obligatorio."
      );

      return;
    }

    if (
      !formulario.correo.trim()
    ) {
      alert(
        "El correo electrónico es obligatorio."
      );

      return;
    }

    const correoValido =
      /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(
        formulario.correo
      );

    if (!correoValido) {
      alert(
        "Ingrese un correo electrónico válido."
      );

      return;
    }

    if (!formulario.provincia) {
      alert(
        "Seleccione una provincia."
      );

      return;
    }

    if (!formulario.canton) {
      alert(
        "Seleccione un cantón."
      );

      return;
    }

    if (!formulario.distrito) {
      alert(
        "Seleccione un distrito."
      );

      return;
    }

    if (!formulario.tipoPago) {
      alert(
        "Seleccione una condición de pago."
      );

      return;
    }

    try {
      setGuardando(true);

      const respuesta =
        await registrarCliente({
          tipoClienteID:
            formulario.tipoCliente ===
            "fisica"
              ? 1
              : 2,

          cedula:
            formulario.identificacion.trim(),

          nombre:
            formulario.tipoCliente ===
            "fisica"
              ? formulario.nombre.trim()
              : "",

          apellido1:
            formulario.tipoCliente ===
            "fisica"
              ? formulario.apellido1.trim()
              : "",

          apellido2:
            formulario.tipoCliente ===
            "fisica"
              ? formulario.apellido2.trim()
              : "",

          razonSocial:
            formulario.tipoCliente ===
            "juridica"
              ? formulario.razonSocial.trim()
              : "",

          telefono:
            formulario.telefono.trim(),

          correo:
            formulario.correo.trim(),

          distritoID:
            Number(
              formulario.distrito
            ),

          direccionExacta:
            formulario.direccionExacta.trim(),

          tipoPagoID:
            Number(
              formulario.tipoPago
            ),

          estadoID: 1,
        });

      alert(
        `${respuesta.mensaje}\nCliente ID: ${respuesta.clienteId}`
      );

      setFormulario(
        formularioInicial
      );

      setCantones([]);
      setDistritos([]);
    } catch (error) {
      const mensaje =
        error instanceof Error
          ? error.message
          : "No fue posible registrar el cliente.";

      alert(mensaje);
    } finally {
      setGuardando(false);
    }
  }

  return (
    <div className="content">
      <BusquedaClientesPanel canRegister={canRegister} />

      {canRegister && (
      <section
        id="registro-cliente"
        className="client-panel"
      >
        <div className="client-panel-heading">
          <span className="eyebrow">
            CLIENTES
          </span>

          <h2>
            Registro de cliente
          </h2>

          <p>
            Registre una persona física
            o jurídica para incorporarla
            al sistema CADISA.
          </p>
        </div>

        <form
          className="client-form"
          onSubmit={manejarEnvio}
        >
          <div className="form-field">
            <label htmlFor="tipoCliente">
              Tipo de cliente
            </label>

            <select
              id="tipoCliente"
              value={
                formulario.tipoCliente
              }
              onChange={(event) =>
                cambiarTipoCliente(
                  event.target
                    .value as TipoCliente
                )
              }
            >
              <option value="fisica">
                Persona física
              </option>

              <option value="juridica">
                Persona jurídica
              </option>
            </select>
          </div>

          <div className="form-field">
            <label htmlFor="identificacion">
              {formulario.tipoCliente ===
              "fisica"
                ? "Cédula"
                : "Cédula jurídica"}
            </label>

            <input
              id="identificacion"
              type="text"
              value={
                formulario.identificacion
              }
              onChange={(event) =>
                actualizarCampo(
                  "identificacion",
                  event.target.value
                )
              }
            />
          </div>

          {formulario.tipoCliente ===
          "fisica" ? (
            <>
              <div className="form-field">
                <label htmlFor="nombre">
                  Nombre
                </label>

                <input
                  id="nombre"
                  type="text"
                  value={
                    formulario.nombre
                  }
                  onChange={(event) =>
                    actualizarCampo(
                      "nombre",
                      event.target.value
                    )
                  }
                />
              </div>

              <div className="form-field">
                <label htmlFor="apellido1">
                  Primer apellido
                </label>

                <input
                  id="apellido1"
                  type="text"
                  value={
                    formulario.apellido1
                  }
                  onChange={(event) =>
                    actualizarCampo(
                      "apellido1",
                      event.target.value
                    )
                  }
                />
              </div>

              <div className="form-field">
                <label htmlFor="apellido2">
                  Segundo apellido
                </label>

                <input
                  id="apellido2"
                  type="text"
                  value={
                    formulario.apellido2
                  }
                  onChange={(event) =>
                    actualizarCampo(
                      "apellido2",
                      event.target.value
                    )
                  }
                />
              </div>
            </>
          ) : (
            <div className="form-field">
              <label htmlFor="razonSocial">
                Razón social
              </label>

              <input
                id="razonSocial"
                type="text"
                value={
                  formulario.razonSocial
                }
                onChange={(event) =>
                  actualizarCampo(
                    "razonSocial",
                    event.target.value
                  )
                }
              />
            </div>
          )}

          <div className="form-section-title">
            <h3>Contacto</h3>
          </div>

          <div className="form-field">
            <label htmlFor="telefono">
              Teléfono
            </label>

            <input
              id="telefono"
              type="tel"
              value={
                formulario.telefono
              }
              onChange={(event) =>
                actualizarCampo(
                  "telefono",
                  event.target.value
                )
              }
              placeholder="8888-8888"
            />
          </div>

          <div className="form-field">
            <label htmlFor="correo">
              Correo electrónico
            </label>

            <input
              id="correo"
              type="email"
              value={
                formulario.correo
              }
              onChange={(event) =>
                actualizarCampo(
                  "correo",
                  event.target.value
                )
              }
              placeholder="cliente@correo.com"
            />
          </div>

          <div className="form-section-title">
            <h3>
              Ubicación y pago
            </h3>
          </div>

          <div className="form-field">
            <label htmlFor="provincia">
              Provincia
            </label>

            <select
              id="provincia"
              value={
                formulario.provincia
              }
              onChange={(event) => {
                setFormulario(
                  (actual) => ({
                    ...actual,
                    provincia:
                      event.target.value,
                    canton: "",
                    distrito: "",
                  })
                );

                setDistritos([]);
              }}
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
            <label htmlFor="canton">
              Cantón
            </label>

            <select
              id="canton"
              value={
                formulario.canton
              }
              disabled={
                !formulario.provincia
              }
              onChange={(event) =>
                setFormulario(
                  (actual) => ({
                    ...actual,
                    canton:
                      event.target.value,
                    distrito: "",
                  })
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
            <label htmlFor="distrito">
              Distrito
            </label>

            <select
              id="distrito"
              value={
                formulario.distrito
              }
              disabled={
                !formulario.canton
              }
              onChange={(event) =>
                actualizarCampo(
                  "distrito",
                  event.target.value
                )
              }
            >
              <option value="">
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
          </div>

          <div className="form-field">
            <label htmlFor="tipoPago">
              Condición de pago
            </label>

            <select
              id="tipoPago"
              value={
                formulario.tipoPago
              }
              onChange={(event) =>
                actualizarCampo(
                  "tipoPago",
                  event.target.value
                )
              }
            >
              <option value="">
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
          </div>

          <div className="form-field form-field-full">
            <label htmlFor="direccionExacta">
              Dirección exacta
            </label>

            <textarea
              id="direccionExacta"
              rows={4}
              value={
                formulario.direccionExacta
              }
              onChange={(event) =>
                actualizarCampo(
                  "direccionExacta",
                  event.target.value
                )
              }
              placeholder="Indique señas adicionales de la dirección."
            />
          </div>

          <div className="form-actions">
            <button
              type="submit"
              className="primary-button"
              disabled={guardando}
            >
              {guardando
                ? "Registrando..."
                : "Registrar cliente"}
            </button>
          </div>
        </form>
      </section>
      )}
    </div>
  );
}
