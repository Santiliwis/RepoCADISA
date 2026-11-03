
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
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";

import {
  MemoryRouter,
  Route,
  Routes,
} from "react-router-dom";

import {
  obtenerMiAgendaTecnico,
  type MiAgendaTecnico,
  type MiOrdenTecnico,
} from "../api/ordenesApi";

import { MiAgendaTecnicoPage } from "./MiAgendaTecnicoPage";

vi.mock("../api/ordenesApi", () => ({
  obtenerMiAgendaTecnico: vi.fn(),
}));

const obtenerAgendaMock = vi.mocked(
  obtenerMiAgendaTecnico
);

const ordenAsignada: MiOrdenTecnico = {
  ordenCompletaID: 12,
  numeroOrden: "ORD-000012",
  fechaServicio: "2026-11-10T00:00:00",
  horaInicio: "09:00:00",
  estado: "Asignada",
  direccion: "San José, Central, Carmen",
  clienteNombre: "Carlos Mora",
  telefonoContacto: "88887777",
  observaciones: "Realizar limpieza general",
  servicios: [
    {
      servicioID: 2,
      codigoServicio: "LIM-01",
      nombreServicio: "Limpieza general",
      cantidad: 2,
      tiempoEstimado: "2 horas",
    },
  ],
};

function crearRespuesta(
  ordenes: MiOrdenTecnico[],
  pagina = 1,
  totalRegistros = ordenes.length,
  totalPaginas = 1
): MiAgendaTecnico {
  return {
    ordenes,
    pagina,
    tamanoPagina: 10,
    totalRegistros,
    totalPaginas,
  };
}

function renderizarAgenda() {
  return render(
    <MemoryRouter initialEntries={["/mi-agenda"]}>
      <Routes>
        <Route
          path="/mi-agenda"
          element={<MiAgendaTecnicoPage />}
        />
        <Route
          path="/mi-agenda/:id"
          element={<p>Detalle de la orden</p>}
        />
      </Routes>
    </MemoryRouter>
  );
}

beforeEach(() => {
  obtenerAgendaMock.mockReset();
});

afterEach(() => {
  cleanup();
});

describe("MiAgendaTecnicoPage - Sprint 3", () => {
  it("consulta la agenda del técnico autenticado", async () => {
    obtenerAgendaMock.mockResolvedValue(
      crearRespuesta([ordenAsignada])
    );

    renderizarAgenda();

    expect(
      await screen.findByText("ORD-000012")
    ).toBeInTheDocument();

    expect(
      obtenerAgendaMock
    ).toHaveBeenCalledWith(1);
  });

  it("muestra los datos de la orden asignada", async () => {
    obtenerAgendaMock.mockResolvedValue(
      crearRespuesta([ordenAsignada])
    );

    renderizarAgenda();

    expect(
      await screen.findByText("ORD-000012")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Carlos Mora")
    ).toBeInTheDocument();

    expect(
      screen.getByText("San José, Central, Carmen")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Asignada")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Limpieza general (2)")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Realizar limpieza general")
    ).toBeInTheDocument();

    expect(
      screen.getByRole("link", {
        name: "88887777",
      })
    ).toHaveAttribute("href", "tel:88887777");

    expect(
      screen.getByRole("link", {
        name: "Ver detalle de la orden",
      })
    ).toHaveAttribute(
      "href",
      "/mi-agenda/12"
    );
  });

  it("muestra un mensaje cuando no hay órdenes asignadas", async () => {
    obtenerAgendaMock.mockResolvedValue(
      crearRespuesta([])
    );

    renderizarAgenda();

    expect(
      await screen.findByText(
        "No tiene órdenes asignadas en esta página."
      )
    ).toBeInTheDocument();
  });

  it("permite consultar la siguiente página", async () => {
    const segundaOrden: MiOrdenTecnico = {
      ...ordenAsignada,
      ordenCompletaID: 25,
      numeroOrden: "ORD-000025",
    };

    obtenerAgendaMock
      .mockResolvedValueOnce(
        crearRespuesta(
          [ordenAsignada],
          1,
          11,
          2
        )
      )
      .mockResolvedValueOnce(
        crearRespuesta(
          [segundaOrden],
          2,
          11,
          2
        )
      );

    renderizarAgenda();

    expect(
      await screen.findByText("ORD-000012")
    ).toBeInTheDocument();

    fireEvent.click(
      screen.getByRole("button", {
        name: "Siguiente",
      })
    );

    await waitFor(() => {
      expect(
        obtenerAgendaMock
      ).toHaveBeenCalledWith(2);
    });

    expect(
      await screen.findByText("ORD-000025")
    ).toBeInTheDocument();

    expect(
      screen.getByText("Página 2 de 2")
    ).toBeInTheDocument();
  });

  it("muestra un error si falla la consulta", async () => {
    obtenerAgendaMock.mockRejectedValue(
      new Error("Error de conexión con el servidor.")
    );

    renderizarAgenda();

    expect(
      await screen.findByRole("alert")
    ).toHaveTextContent(
      "Error de conexión con el servidor."
    );
  });
});
