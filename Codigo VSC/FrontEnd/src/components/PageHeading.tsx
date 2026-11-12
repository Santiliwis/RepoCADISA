import type { ReactNode } from "react";
import { VolverAlListado } from "./VolverAlListado";

type Props = {
  etiqueta: string;
  titulo: string;
  descripcion: string;
  acciones?: ReactNode;
  // En un formulario o vista secundaria: enlace de regreso arriba del título,
  // fuera del área de trabajo del módulo.
  volver?: { titulo: string; onVolver: () => void };
};

// Encabezado común de las pantallas: regreso opcional, etiqueta, título (h1), descripción y acciones.
export function PageHeading({ etiqueta, titulo, descripcion, acciones, volver }: Props) {
  return (
    <>
      {volver && <VolverAlListado titulo={volver.titulo} onVolver={volver.onVolver} />}
      <div className={acciones ? "page-heading page-heading-bloque page-heading-con-acciones" : "page-heading page-heading-bloque"}>
        <div>
          <p className="overline">{etiqueta}</p>
          <h1>{titulo}</h1>
          <p>{descripcion}</p>
        </div>

        {acciones && <div className="page-heading-acciones">{acciones}</div>}
      </div>
    </>
  );
}
