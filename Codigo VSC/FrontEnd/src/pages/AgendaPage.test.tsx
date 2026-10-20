import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { AgendaPage } from "./AgendaPage";
import { MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD } from "../utils/funcionalidades";

function respond(body: unknown, status = 200) {
  return { ok: status < 400, status, json: async () => body };
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("agenda de disponibilidad", () => {
  it("consulta por hora de inicio y permite cambiar fecha u horario si no hay técnicos disponibles", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/agenda/opciones"
        ? respond({
            categorias: [{ categoriaServicioId: 3, nombre: "Mantenimiento" }],
            tecnicos: [{ empleadoId: 8, nombre: "Luis Mora", categoriaServicioIds: [3] }],
          })
        : respond({
            fecha: "2026-10-20",
            horaInicio: "09:00",
            horaFin: "11:00",
            hayDisponibles: false,
            mensaje: "No hay técnicos disponibles. Seleccione otra fecha u horario.",
            tecnicos: [],
          }),
    ));
    vi.stubGlobal("fetch", fetchMock);

    render(<AgendaPage />);
    fireEvent.click(await screen.findByRole("button", { name: "Consultar disponibilidad" }));

    expect(await screen.findByText(/No hay técnicos disponibles/)).toBeInTheDocument();
    expect(screen.getByLabelText("Fecha")).toBeInTheDocument();
    expect(screen.getByLabelText("Hora de inicio")).toBeInTheDocument();
    expect(screen.queryByLabelText("Hora de fin") !== null)
      .toBe(MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD);
    const urlConsulta = String(fetchMock.mock.calls.find(
      ([url]) => String(url).startsWith("/api/agenda/disponibilidad"),
    )?.[0]);
    expect(urlConsulta.includes("horaFin=")).toBe(MOSTRAR_HORA_FIN_CONSULTA_DISPONIBILIDAD);
    expect(fetchMock).toHaveBeenCalledWith(
      expect.stringMatching(/^\/api\/agenda\/disponibilidad\?/),
      expect.objectContaining({ credentials: "same-origin" }),
    );
  });
});
