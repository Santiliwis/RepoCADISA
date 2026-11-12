import { useEffect, useId, useRef, useState, type KeyboardEvent } from "react";
import { buscarClientes, type ClienteBusquedaResultado } from "../api/clientesApi";

type Props = {
  onSeleccionar: (cliente: ClienteBusquedaResultado) => void;
  error?: string;
};

const MINIMO_CARACTERES = 2;
const ESPERA_MS = 300;
const MAXIMO_SUGERENCIAS = 8;

// Busca mientras se escribe y muestra las coincidencias debajo del campo, sin botón
// ni tabla aparte. Se elige con clic o con las flechas y Enter.
export function BuscadorCliente({ onSeleccionar, error }: Props) {
  const idLista = useId();
  const [termino, setTermino] = useState("");
  const [sugerencias, setSugerencias] = useState<ClienteBusquedaResultado[]>([]);
  const [abierta, setAbierta] = useState(false);
  const [activa, setActiva] = useState(-1);
  const [buscando, setBuscando] = useState(false);
  const [aviso, setAviso] = useState("");
  const consulta = useRef(0);

  useEffect(() => {
    const texto = termino.trim();
    if (texto.length < MINIMO_CARACTERES) return;

    const numero = ++consulta.current;
    const temporizador = window.setTimeout(() => {
      buscarClientes(texto, 1, MAXIMO_SUGERENCIAS)
        .then((resultado) => {
          if (numero !== consulta.current) return;
          setSugerencias(resultado.clientes);
          setActiva(resultado.clientes.length > 0 ? 0 : -1);
          setAviso(resultado.clientes.length === 0 ? "No hay clientes que coincidan." : "");
        })
        .catch((e: unknown) => {
          if (numero !== consulta.current) return;
          setSugerencias([]);
          setAviso(e instanceof Error ? e.message : "No fue posible buscar clientes.");
        })
        .finally(() => {
          if (numero === consulta.current) setBuscando(false);
        });
    }, ESPERA_MS);

    return () => window.clearTimeout(temporizador);
  }, [termino]);

  const elegir = (cliente: ClienteBusquedaResultado) => {
    setAbierta(false);
    setTermino("");
    setSugerencias([]);
    onSeleccionar(cliente);
  };

  const manejarTeclas = (evento: KeyboardEvent<HTMLInputElement>) => {
    if (evento.key === "ArrowDown" && sugerencias.length > 0) {
      evento.preventDefault();
      setAbierta(true);
      setActiva((actual) => (actual + 1) % sugerencias.length);
    } else if (evento.key === "ArrowUp" && sugerencias.length > 0) {
      evento.preventDefault();
      setActiva((actual) => (actual <= 0 ? sugerencias.length - 1 : actual - 1));
    } else if (evento.key === "Enter") {
      // Enter elige la sugerencia marcada y nunca envía el formulario de la orden.
      evento.preventDefault();
      if (abierta && activa >= 0 && sugerencias[activa]) elegir(sugerencias[activa]);
    } else if (evento.key === "Escape") {
      setAbierta(false);
    }
  };

  const mostrarLista = abierta && termino.trim().length >= MINIMO_CARACTERES;

  return (
    <div className="form-field buscador-cliente">
      <label htmlFor="buscarCliente">Cliente</label>
      <input
        id="buscarCliente"
        type="search"
        role="combobox"
        autoComplete="off"
        aria-expanded={mostrarLista}
        aria-controls={idLista}
        aria-autocomplete="list"
        aria-activedescendant={mostrarLista && activa >= 0 ? `${idLista}-${activa}` : undefined}
        aria-invalid={!!error}
        value={termino}
        placeholder="Escriba nombre, cédula, teléfono o correo"
        onChange={(e) => {
          const valor = e.target.value;
          setTermino(valor);
          setAbierta(true);
          if (valor.trim().length >= MINIMO_CARACTERES) {
            setBuscando(true);
          } else {
            consulta.current += 1;
            setSugerencias([]);
            setAviso("");
            setBuscando(false);
          }
        }}
        onFocus={() => setAbierta(true)}
        onBlur={() => window.setTimeout(() => setAbierta(false), 150)}
        onKeyDown={manejarTeclas}
      />

      {mostrarLista && (
        <ul id={idLista} role="listbox" aria-label="Clientes encontrados" className="buscador-cliente-lista">
          {buscando && sugerencias.length === 0 && <li className="buscador-cliente-aviso">Buscando…</li>}
          {!buscando && aviso && <li className="buscador-cliente-aviso">{aviso}</li>}
          {sugerencias.map((cliente, indice) => (
            <li
              key={cliente.clienteID}
              id={`${idLista}-${indice}`}
              role="option"
              aria-selected={indice === activa}
              className={indice === activa ? "activa" : undefined}
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => elegir(cliente)}
              onMouseEnter={() => setActiva(indice)}
            >
              <strong>{cliente.nombre}</strong>
              <span>
                {cliente.identificacion}
                {cliente.telefono ? ` · ${cliente.telefono}` : ""}
                {cliente.correo ? ` · ${cliente.correo}` : ""}
              </span>
            </li>
          ))}
        </ul>
      )}

      {!mostrarLista && termino.trim().length > 0 && termino.trim().length < MINIMO_CARACTERES && (
        <small className="buscador-cliente-ayuda">Escriba al menos {MINIMO_CARACTERES} caracteres.</small>
      )}
      {error && <span className="field-error" role="alert">{error}</span>}
    </div>
  );
}
