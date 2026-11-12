import { useState, type FormEvent } from "react";
import { createPortal } from "react-dom";
import { cambiarEstadoRegistro, type TipoRegistro } from "../api/administracionApi";

type Props = {
  tipo: TipoRegistro;
  id: number;
  nombre: string;
  activo: boolean;
  onHecho: (mensaje: string) => void;
  onCerrar: () => void;
};

const NOMBRES: Record<TipoRegistro, string> = { usuario: "usuario", cliente: "cliente", tecnico: "técnico" };
const LARGO_MINIMO = 5;
const LARGO_MAXIMO = 150;

// RM-10-02: confirma la activación o desactivación de un registro. Al desactivar pide el
// motivo, que queda en la bitácora. Nada se borra: el historial se conserva.
export function CambiarEstadoRegistro({ tipo, id, nombre, activo, onHecho, onCerrar }: Props) {
  const [motivo, setMotivo] = useState("");
  const [error, setError] = useState("");
  const [guardando, setGuardando] = useState(false);
  const desactivar = activo;

  const cerrar = () => {
    if (!guardando) onCerrar();
  };

  const confirmar = async (evento: FormEvent<HTMLFormElement>) => {
    evento.preventDefault();
    evento.stopPropagation();
    if (guardando) return;

    if (desactivar && motivo.trim().length < LARGO_MINIMO) {
      setError(`Indique el motivo (al menos ${LARGO_MINIMO} caracteres).`);
      return;
    }

    setGuardando(true);
    setError("");
    try {
      onHecho(await cambiarEstadoRegistro(tipo, id, !desactivar, motivo));
    } catch (e) {
      setError(e instanceof Error ? e.message : "No se pudo cambiar el estado.");
    } finally {
      setGuardando(false);
    }
  };

  return createPortal(
    <div className="modal-backdrop" onClick={cerrar}>
      <div
        className="modal-panel"
        role="dialog"
        aria-modal="true"
        aria-labelledby="titulo-estado-registro"
        onClick={(evento) => evento.stopPropagation()}
        onKeyDown={(evento) => {
          if (evento.key === "Escape") cerrar();
        }}
      >
        <h3 id="titulo-estado-registro">
          {desactivar ? "Desactivar" : "Reactivar"} {NOMBRES[tipo]}
        </h3>
        <p className="modal-subtitulo">
          <strong>{nombre}</strong> ·{" "}
          {desactivar
            ? "no se podrá usar en operaciones nuevas. Su historial (órdenes, facturas, pagos y bitácora) se conserva."
            : "se podrá usar otra vez en operaciones nuevas."}
        </p>

        {error && <div className="inline-error separado" role="alert">{error}</div>}

        <form onSubmit={(evento) => void confirmar(evento)} noValidate>
          <div className="form-field modal-campo">
            <label htmlFor="motivo-estado">{desactivar ? "Motivo *" : "Nota (opcional)"}</label>
            <textarea
              id="motivo-estado"
              rows={3}
              maxLength={LARGO_MAXIMO}
              value={motivo}
              onChange={(e) => setMotivo(e.target.value)}
              disabled={guardando}
              placeholder={desactivar ? "Ej.: el cliente cerró su negocio" : ""}
              autoFocus
            />
            <small className="buscador-cliente-ayuda">{motivo.length}/{LARGO_MAXIMO} caracteres. Queda en la bitácora.</small>
          </div>

          <div className="modal-acciones">
            <button type="button" className="secondary-button" onClick={cerrar} disabled={guardando}>
              Cancelar
            </button>
            <button type="submit" className={desactivar ? "danger-button" : "primary-button"} disabled={guardando}>
              {guardando ? "Guardando..." : desactivar ? "Desactivar" : "Reactivar"}
            </button>
          </div>
        </form>
      </div>
    </div>,
    document.body,
  );
}
