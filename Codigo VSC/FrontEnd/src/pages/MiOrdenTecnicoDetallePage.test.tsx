
import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  vi,
} from "vitest";

import {
  cleanup,
  render,
  screen,
} from "@testing-library/react";

import {
  MemoryRouter,
  Route,
  Routes,
} from "react-router-dom";

import {
  obtenerDetalleSeguimientoOrden,
  type DetalleSeguimientoOrdenServicio,
} from "../api/ordenesApi";

import { MiOrdenTecnicoDetallePage } from "./MiOrdenTecnicoDetallePage";

vi.mock("../api/ordenesApi", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../api/ordenesApi")>()),
  obtenerDetalleSeguimientoOrden: vi.fn(),
  obtenerObservacionesOrden: vi.fn().mockResolvedValue([]),
}));

const obtenerDetalleMock = vi.mocked(
  obtenerDetalleSeguimientoOrden
);

const ordenAsignada: DetalleSeguimientoOrdenServicio = {
  ordenCompletaID: 12,
  numeroOrden: "ORD-000012",
  clienteID: 3,
  clienteNombre: "Carlos Mora",
  telefonoContacto: "88887777",
  estado: "Asignada",
  direccionID: 5,
  direcciones: [
    {
      direccionID: 5,
      descripcion: "San José, Central, Carmen",
    },
  ],
  fechaServicio: "2026-11-10T00:00:00",
  horaInicio: "09:00:00",
  horaFinEstimada: "11:00:00",
  prioridad: "Alta",
  observaciones: "Realizar limpieza general",
  montoEstimado: 25000,
  servicios: [
    {
      servicioID: 2,
      codigoServicio: "LIM-01",
      nombreServicio: "Limpieza general",
      cantidad: 2,
      tiempoEstimado: "2 horas",
    },
  ],
  asignaciones: [],
  historialEstados: [],
  documentos: [],
};

function renderizarDetalle(ruta = "/mi-agenda/12") {
  return render(
    <MemoryRouter initialEntries={[ruta]}>
      <Routes>
        <Route
          path="/mi-agenda/:id"
          element={<MiOrdenTecnicoDetallePage />}
        />
        <Route
          path="/mi-agenda"
          element={<p>Agenda del técnico</p>}
        />
      </Routes>
    </MemoryRouter>
  );
}

beforeEach(() => {
  obtenerDetalleMock.mockReset();
});

afterEach(() => {
  cleanup();
});

describe("MiOrdenTecnicoDetallePage - Sprint 3", () => {
  it("consulta el detalle de la orden seleccionada", async () => {
    obtenerDetalleMock.mockResolvedValue(ordenAsignada);

    renderizarDetalle();

    expect(
      await screen.findByText("Carlos Mora")
    ).toBeInTheDocument();

    expect(obtenerDetalleMock).toHaveBeenCalledWith(12);
  });

  it("muestra la información completa del trabajo", async () => {
    obtenerDetalleMock.mockResolvedValue(ordenAsignada);

    renderizarDetalle();

    expect(
      await screen.findByText("Carlos Mora")
    ).toBeInTheDocument();

    expect(
      screen.getByText("San José, Central, Carmen")
    ).toBeInTheDocument();

    expect(
      screen.getByText(/Estado actual/)
    ).toHaveTextContent("Asignada");

    expect(
      screen.getByText("Alta")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Realizar limpieza general")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Limpieza general")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Cantidad: 2")
    ).toBeInTheDocument();
  });

  it("permite llamar al cliente desde el teléfono", async () => {
    obtenerDetalleMock.mockResolvedValue(ordenAsignada);

    renderizarDetalle();

    expect(
      await screen.findByRole("link", {
        name: "Llamar al cliente",
      })
    ).toHaveAttribute("href", "tel:88887777");
  });

  it("permite regresar a la agenda del técnico", async () => {
    obtenerDetalleMock.mockResolvedValue(ordenAsignada);

    renderizarDetalle();

    expect(
      await screen.findByRole("link", {
        name: /Volver a mi agenda/i,
      })
    ).toHaveAttribute("href", "/mi-agenda");
  });

  it("muestra un error cuando se deniega una orden ajena", async () => {
    obtenerDetalleMock.mockRejectedValue(
      new Error("No se encontró la orden de servicio.")
    );

    renderizarDetalle("/mi-agenda/999");

    expect(
      await screen.findByRole("alert")
    ).toHaveTextContent(
      "No se encontró la orden de servicio."
    );

    expect(
      screen.queryByText("Carlos Mora")
    ).not.toBeInTheDocument();

    expect(
      screen.queryByRole("link", {
        name: "Llamar al cliente",
      })
    ).not.toBeInTheDocument();
  });

  it("rechaza un identificador de orden inválido", async () => {
    renderizarDetalle("/mi-agenda/abc");

    expect(
      await screen.findByRole("alert")
    ).toHaveTextContent(
      "La orden solicitada no es válida."
    );

    expect(obtenerDetalleMock).not.toHaveBeenCalled();
  });

  it("muestra un mensaje cuando la orden no tiene servicios", async () => {
    obtenerDetalleMock.mockResolvedValue({
      ...ordenAsignada,
      servicios: [],
    });

    renderizarDetalle();

    expect(
      await screen.findByText("Sin servicios registrados")
    ).toBeInTheDocument();
  });

  it("oculta la opción de llamar si no existe teléfono", async () => {
    obtenerDetalleMock.mockResolvedValue({
      ...ordenAsignada,
      telefonoContacto: null,
    });

    renderizarDetalle();

    expect(
      await screen.findByText("Sin teléfono registrado")
    ).toBeInTheDocument();

    expect(
      screen.queryByRole("link", {
        name: "Llamar al cliente",
      })
    ).not.toBeInTheDocument();
  });

  it("no permite modificar ni reasignar órdenes desde el detalle", async () => {
    obtenerDetalleMock.mockResolvedValue(ordenAsignada);

    renderizarDetalle();

    expect(
      await screen.findByText("Carlos Mora")
    ).toBeInTheDocument();

    expect(
      screen.queryByRole("button", {
        name: /Modificar orden/i,
      })
    ).not.toBeInTheDocument();

    expect(
      screen.queryByRole("button", {
        name: /Reasignar técnico/i,
      })
    ).not.toBeInTheDocument();
  });
});
