import { describe, expect, it } from "vitest";
import { diaCostaRica, dineroLegible, fechaHoraServicio, fechaInstanteLegible, fechaLegible, formatearColones } from "./formato";
import { normalizarRol } from "./roles";

// Intl usa espacios especiales (no separables) según el navegador; se normalizan.
const texto = (valor: string) => valor.replace(/\s/g, " ");

describe("formatos comunes", () => {
  it("formatea montos en colones", () => {
    expect(texto(formatearColones(62150))).toBe("₡62 150,00");
    expect(dineroLegible(null)).toBe("No disponible");
  });

  it("muestra la fecha del servicio sin correrla por la zona horaria", () => {
    expect(texto(fechaLegible("2026-10-25T00:00:00"))).toContain("25");
    expect(texto(fechaLegible("2026-10-25T00:00:00Z"))).toContain("25 oct 2026");
    expect(texto(fechaHoraServicio("2026-10-25T11:00:00Z"))).toContain("11:00");
    expect(fechaLegible(null)).toBe("Fecha no registrada");
  });

  it("muestra los instantes UTC de facturas y pagos en hora de Costa Rica", () => {
    // 18:30 UTC del 11 de noviembre = 12:30 en Costa Rica: sigue siendo el 11.
    expect(texto(fechaInstanteLegible("2026-11-11T18:30:00"))).toContain("11 nov 2026");
    // 02:00 UTC del 12 = 20:00 del 11 en Costa Rica.
    expect(texto(fechaInstanteLegible("2026-11-12T02:00:00Z"))).toContain("11 nov 2026");
    expect(diaCostaRica("2026-11-12T02:00:00")).toBe("2026-11-11");
    expect(diaCostaRica("2026-12-11T06:00:00")).toBe("2026-12-11");
    expect(fechaInstanteLegible(null)).toBe("—");
  });

  it("normaliza roles sin tildes ni mayúsculas", () => {
    expect(normalizarRol("Técnico")).toBe("tecnico");
    expect(normalizarRol("Administrador")).toBe("administrador");
  });
});
