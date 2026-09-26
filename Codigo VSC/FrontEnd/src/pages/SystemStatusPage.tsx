import { useLoaderData, useRevalidator } from "react-router-dom";
import { SystemStatusPanel } from "../components/SystemStatusPanel";
import type { SystemStatusResult } from "../types/systemStatus";

export function SystemStatusPage() {
  const status = useLoaderData() as SystemStatusResult;
  const revalidator = useRevalidator();
  return (
    <div className="page">
      <div className="page-heading"><p className="overline">ADMINISTRACIÓN</p><h1>Estado del sistema</h1></div>
      <SystemStatusPanel status={status} isChecking={revalidator.state === "loading"} onRecheck={() => revalidator.revalidate()} />
    </div>
  );
}
