import { describe, expect, it } from "vitest";
import { claseEstadoOrden, esEstadoCerrado } from "./estadosOrden";

describe("estados de orden", () => {
  it.each([
    ["Pendiente", "estado-pendiente"],
    ["Asignada", "estado-asignada"],
    ["En progreso", "estado-en-progreso"],
    ["Reprogramada", "estado-reprogramada"],
    ["Finalizada", "estado-finalizada"],
    ["Cancelada", "estado-cancelada"],
    ["Otro estado", "estado-otro"],
  ])("«%s» usa la clase %s", (estado, clase) => {
    expect(claseEstadoOrden(estado)).toBe(`order-state-pill ${clase}`);
  });

  it("reconoce los estados cerrados sin importar mayúsculas", () => {
    expect(esEstadoCerrado("finalizada")).toBe(true);
    expect(esEstadoCerrado("Cancelada")).toBe(true);
    expect(esEstadoCerrado("Asignada")).toBe(false);
  });
});
