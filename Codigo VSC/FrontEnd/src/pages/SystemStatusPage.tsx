import { useLoaderData, useRevalidator } from "react-router-dom";
import { PageHeading } from "../components/PageHeading";
import { SystemStatusPanel } from "../components/SystemStatusPanel";
import type { SystemStatusResult } from "../types/systemStatus";

export function SystemStatusPage() {
  const status = useLoaderData() as SystemStatusResult;
  const revalidator = useRevalidator();
  return (
    <div className="content">
      <PageHeading
        etiqueta="ADMINISTRACIÓN"
        titulo="Estado del sistema"
        descripcion="Revise si la API y la base de datos responden."
      />
      <SystemStatusPanel status={status} isChecking={revalidator.state === "loading"} onRecheck={() => revalidator.revalidate()} />
    </div>
  );
}
