import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { ReportesPage } from "./ReportesPage";

function respond(body: unknown, status = 200) {
  return {
    ok: status < 400,
    status,
    json: async () => body,
    blob: async () => new Blob(["ok"]),
    headers: new Headers(),
  };
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("ReportesPage", () => {
  it("valida el rango de fechas antes de consultar la API", async () => {
    const fetchMock = vi.fn();
    vi.stubGlobal("fetch", fetchMock);

    render(<ReportesPage />);

    fireEvent.change(screen.getByLabelText("Desde"), { target: { value: "2026-12-10" } });
    fireEvent.change(screen.getByLabelText("Hasta"), { target: { value: "2026-12-01" } });
    fireEvent.click(screen.getByRole("button", { name: "Generar reporte" }));

    expect(await screen.findByRole("alert")).toHaveTextContent(/fecha de inicio/i);
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("muestra indicadores operativos y abre el modal de desglose", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => {
      if (url.includes("/desglose/op.ordenesPendientes")) {
        return Promise.resolve(
          respond({
            indicadorCodigo: "op.ordenesPendientes",
            total: 2,
            registros: [
              { numeroOrden: "ORD-000001", clienteNombre: "Inversiones del Valle S. A.", monto: 45000 },
            ],
          }),
        );
      }

      return Promise.resolve(
        respond({
          tipo: "operativo",
          fechaInicio: "2026-11-01",
          fechaFin: "2026-11-30",
          generadoUtc: "2026-12-09T18:00:00Z",
          sinDatos: false,
          indicadores: [
            { codigo: "op.ordenes", nombre: "Órdenes en el período", valor: 5, cantidadRegistros: 5, tieneDesglose: true },
            { codigo: "op.ordenesPendientes", nombre: "Órdenes pendientes", valor: 2, cantidadRegistros: 2, tieneDesglose: true },
          ],
        }),
      );
    });
    vi.stubGlobal("fetch", fetchMock);

    render(<ReportesPage />);

    fireEvent.change(screen.getByLabelText("Tipo de reporte"), { target: { value: "operativo" } });
    fireEvent.change(screen.getByLabelText("Desde"), { target: { value: "2026-11-01" } });
    fireEvent.change(screen.getByLabelText("Hasta"), { target: { value: "2026-11-30" } });
    fireEvent.click(screen.getByRole("button", { name: "Generar reporte" }));

    expect(await screen.findByText("Órdenes pendientes")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Exportar PDF" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Exportar Excel" })).toBeInTheDocument();

    const botonesDesglose = screen.getAllByRole("button", { name: "Ver Desglose" });
    fireEvent.click(botonesDesglose[1]);

    expect(await screen.findByRole("dialog")).toBeInTheDocument();
    expect(await screen.findByText("Inversiones del Valle S. A.")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Cerrar" }));
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });
});
