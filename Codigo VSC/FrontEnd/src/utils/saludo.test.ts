import { describe, expect, it } from "vitest";
import { saludoSegunHora } from "./saludo";

describe("saludoSegunHora", () => {
  it.each([
    [0, "Buenos días"],
    [11, "Buenos días"],
    [12, "Buenas tardes"],
    [18, "Buenas tardes"],
    [19, "Buenas noches"],
    [23, "Buenas noches"],
  ])("a las %i h saluda con «%s»", (hora, saludo) => {
    expect(saludoSegunHora(hora)).toBe(saludo);
  });
});
