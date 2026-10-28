import type { ReactNode } from "react";

type Props = {
  etiqueta: string;
  titulo: string;
  descripcion: string;
  acciones?: ReactNode;
};

// Encabezado común de las pantallas: etiqueta, título (h1), descripción y acciones.
export function PageHeading({ etiqueta, titulo, descripcion, acciones }: Props) {
  return (
    <div className={acciones ? "page-heading page-heading-bloque page-heading-con-acciones" : "page-heading page-heading-bloque"}>
      <div>
        <p className="overline">{etiqueta}</p>
        <h1>{titulo}</h1>
        <p>{descripcion}</p>
      </div>

      {acciones && <div className="page-heading-acciones">{acciones}</div>}
    </div>
  );
}
