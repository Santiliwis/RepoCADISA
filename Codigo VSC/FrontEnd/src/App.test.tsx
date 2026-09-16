import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { App } from "./App";
import { modules } from "./modules";

describe("SGO-CADISA application shell", () => {
  afterEach(() => {
    cleanup();
    vi.unstubAllGlobals();
  });

  beforeEach(() => {
    window.history.pushState({}, "", "/");
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({
      ok: true,
      json: async () => ({
        api: "available",
        database: "available",
        checkedAtUtc: "2026-09-15T18:00:00Z",
      }),
    }));
  });

  it("renders the real environment status and ten planned modules", async () => {
    render(<App />);

    expect(await screen.findByText("Disponibilidad del ambiente")).toBeInTheDocument();
    expect(await screen.findByText("Base de datos")).toBeInTheDocument();
    expect(screen.getAllByText("Disponible")).toHaveLength(2);
    expect(screen.getAllByText("Usuarios y seguridad")).toHaveLength(2);
    expect(screen.getAllByText("Administración de datos")).toHaveLength(2);
  });

  it.each(modules)("opens the $title route with an honest empty state", ({ path, title }) => {
    window.history.pushState({}, "", path);

    render(<App />);

    expect(screen.getByRole("heading", { level: 1, name: title })).toBeInTheDocument();
    expect(screen.getByRole("heading", {
      level: 2,
      name: "Funcionalidad pendiente del sprint correspondiente",
    })).toBeInTheDocument();
  });
});
