import { useLoaderData, useRevalidator } from "react-router-dom";
import { BitacoraAuditoriaPanel } from "../components/BitacoraAuditoriaPanel";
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
        titulo="Estado del sistema y bitácora"
        descripcion="Revise la disponibilidad del ambiente y audite los accesos y cambios críticos registrados."
      />
      <SystemStatusPanel status={status} isChecking={revalidator.state === "loading"} onRecheck={() => revalidator.revalidate()} />
      <BitacoraAuditoriaPanel />
    </div>
  );
}
