import { describe, expect, it } from "vitest";
import { dineroLegible, fechaHoraServicio, fechaLegible, formatearColones } from "./formato";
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

  it("normaliza roles sin tildes ni mayúsculas", () => {
    expect(normalizarRol("Técnico")).toBe("tecnico");
    expect(normalizarRol("Administrador")).toBe("administrador");
  });
});
