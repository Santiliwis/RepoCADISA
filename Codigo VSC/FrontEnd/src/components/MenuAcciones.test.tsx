import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { MenuAcciones } from "./MenuAcciones";

afterEach(cleanup);

describe("MenuAcciones", () => {
  it("muestra hasta 3 acciones en línea sin botón de tres puntos", () => {
    render(
      <MenuAcciones
        etiquetaMenu="Más acciones"
        acciones={[
          { etiqueta: "Ver", onClick: vi.fn() },
          { etiqueta: "Editar", onClick: vi.fn() },
          { etiqueta: "Asignar", onClick: vi.fn() },
        ]}
      />,
    );

    expect(screen.getByRole("button", { name: "Ver" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Editar" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Asignar" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Más acciones" })).not.toBeInTheDocument();
  });

  it("agrupa las acciones adicionales en el menú de tres puntos cuando hay más de 3", () => {
    const exportar = vi.fn();
    render(
      <MenuAcciones
        etiquetaMenu="Más acciones para ORD-000001"
        acciones={[
          { etiqueta: "Ver detalle", onClick: vi.fn() },
          { etiqueta: "Asignar técnico", onClick: vi.fn(), primaria: true },
          { etiqueta: "Modificar", onClick: vi.fn() },
          { etiqueta: "Exportar PDF", onClick: exportar },
          { etiqueta: "Imprimir", onClick: vi.fn() },
        ]}
      />,
    );

    const botonMenu = screen.getByRole("button", { name: "Más acciones para ORD-000001" });
    expect(botonMenu).toHaveAttribute("aria-expanded", "false");
    expect(screen.queryByRole("menuitem", { name: "Exportar PDF" })).not.toBeInTheDocument();

    fireEvent.click(botonMenu);
    expect(botonMenu).toHaveAttribute("aria-expanded", "true");

    const itemPdf = screen.getByRole("menuitem", { name: "Exportar PDF" });
    fireEvent.click(itemPdf);
    expect(exportar).toHaveBeenCalledTimes(1);
    expect(screen.queryByRole("menu")).not.toBeInTheDocument();

    fireEvent.click(botonMenu);
    expect(screen.getByRole("menu")).toBeInTheDocument();
    fireEvent.keyDown(document, { key: "Escape" });
    expect(screen.queryByRole("menu")).not.toBeInTheDocument();
  });
});
