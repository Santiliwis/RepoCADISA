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
      String(url).startsWith("/api/agenda/calendario")
        ? respond({ desde: "2026-10-19", hasta: "2026-10-25", tecnicos: [], asignaciones: [] })
        : url === "/api/agenda/opciones"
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

  it("muestra en el calendario semanal qué técnico atiende cada orden y a qué hora", async () => {
    const hoy = new Date();
    const fecha = [
      hoy.getFullYear(),
      String(hoy.getMonth() + 1).padStart(2, "0"),
      String(hoy.getDate()).padStart(2, "0"),
    ].join("-");
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      String(url).startsWith("/api/agenda/calendario")
        ? respond({
            desde: fecha,
            hasta: fecha,
            tecnicos: [{ empleadoId: 8, nombre: "Luis Mora" }, { empleadoId: 9, nombre: "Ana Solís" }],
            asignaciones: [
              { ordenCompletaId: 12, numeroOrden: "ORD-000012", empleadoId: 8, fecha: `${fecha}T00:00:00`, horaInicio: "09:00:00", horaFin: "11:30:00", estado: "Asignada" },
              { ordenCompletaId: 13, numeroOrden: "ORD-000013", empleadoId: 9, fecha: `${fecha}T00:00:00`, horaInicio: "14:00:00", horaFin: null, estado: "Pendiente" },
            ],
          })
        : respond({ categorias: [], tecnicos: [] }),
    ));
    vi.stubGlobal("fetch", fetchMock);

    render(<AgendaPage />);

    expect(await screen.findByText("ORD-000012")).toBeInTheDocument();
    expect(screen.getByText("09:00–11:30")).toBeInTheDocument();
    expect(screen.getByText("14:00")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith(
      expect.stringMatching(/^\/api\/agenda\/calendario\?desde=\d{4}-\d{2}-\d{2}&hasta=/),
      expect.objectContaining({ credentials: "same-origin" }),
    );

    fireEvent.change(screen.getByLabelText("Técnico"), { target: { value: "9" } });
    expect(screen.queryByText("ORD-000012")).not.toBeInTheDocument();
    expect(screen.getByText("ORD-000013")).toBeInTheDocument();
  });
});
