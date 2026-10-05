import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { RouterProvider, createMemoryRouter } from "react-router-dom";
import { afterEach, describe, expect, it, vi } from "vitest";
import { routes } from "./routes";

const administrator = { id: 1, name: "Ana Admin", email: "ana@cadisa.test", role: "Administrador" };
const protectedRoutes = [
  "/",
  "/usuarios",
  "/mi-cuenta",
  "/usuarios/cambiar-contraseña",
  "/clientes",
  "/estado",
  "/servicios",
  "/ordenes",
  "/agenda",
  "/tecnicos",
  "/facturacion",
  "/cuentas-por-cobrar",
  "/reportes",
  "/administracion",
];

function respond(body: unknown, status = 200) {
  return { ok: status < 400, status, json: async () => body };
}

function renderAt(path: string) {
  return render(<RouterProvider router={createMemoryRouter(routes, { initialEntries: [path] })} />);
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("rutas de SGO-CADISA", () => {
  it.each(protectedRoutes)("redirige a iniciar sesión desde %s sin sesión", async (path) => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond(null, 401)));
    renderAt(path);
    expect(await screen.findByRole("heading", { name: "Iniciar sesión" })).toBeInTheDocument();
  });

  it("muestra la entrada profesional y la navegación propia del administrador", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond(administrator)));
    renderAt("/");
    expect(await screen.findByRole("heading", { name: "Buen día, Ana" })).toBeInTheDocument();
    expect(screen.getByRole("navigation", { name: "Navegación principal" })).toHaveTextContent("Usuarios");
    expect(screen.getByRole("img", { name: "CADISA, Calidad y Distinción" })).toBeInTheDocument();
  });

  it("permite contraer la barra lateral en escritorio", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond(administrator)));
    renderAt("/");
    fireEvent.click(await screen.findByRole("button", { name: "Contraer barra lateral" }));
    expect(screen.getByRole("button", { name: "Expandir barra lateral" })).toHaveAttribute("aria-expanded", "false");
    expect(screen.getByRole("link", { name: "Clientes" })).toHaveAttribute("title", "Clientes");
    fireEvent.click(screen.getByRole("button", { name: "Expandir barra lateral" }));
  });

  it("permite ver y ocultar la contraseña al iniciar sesión", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond(null, 401)));
    renderAt("/iniciar-sesion");
    const password = await screen.findByLabelText("Contraseña");
    expect(password).toHaveAttribute("type", "password");
    fireEvent.click(screen.getByRole("button", { name: "Mostrar contraseña" }));
    expect(password).toHaveAttribute("type", "text");
    fireEvent.click(screen.getByRole("button", { name: "Ocultar contraseña" }));
    expect(password).toHaveAttribute("type", "password");
  });

  it("no ofrece gestión de usuarios a Operaciones", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond({ ...administrator, role: "Operaciones" })));
    renderAt("/");
    expect(await screen.findByRole("heading", { name: "Buen día, Ana" })).toBeInTheDocument();
    expect(screen.getByRole("navigation", { name: "Navegación principal" })).not.toHaveTextContent("Usuarios");
  });

  it("redirige a Operaciones si intenta abrir la gestión de usuarios directamente", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond({ ...administrator, role: "Operaciones" })));
    renderAt("/usuarios");
    expect(await screen.findByRole("heading", { name: "Buen día, Ana" })).toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: "Nueva cuenta" })).not.toBeInTheDocument();
  });

  it("muestra usuarios reales sin métricas inventadas", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/users" ? respond([{ ...administrator, status: "Activo" }]) : respond(administrator),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/usuarios");
    expect(await screen.findByRole("heading", { name: "Usuarios" })).toBeInTheDocument();
    expect(await screen.findByText("ana@cadisa.test")).toBeInTheDocument();
  });

  it("confirma visiblemente el cambio de rol de una cuenta", async () => {
    const operador = { id: 2, name: "Luis Mora", email: "luis@cadisa.test", role: "Operaciones", status: "Activo" };
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/users" ? respond([operador]) : url === "/api/auth/csrf" ? respond({ token: "t" }) : respond(administrator),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/usuarios");
    fireEvent.change(await screen.findByLabelText("Rol de Luis Mora"), { target: { value: "Gerente" } });
    expect(await screen.findByRole("status")).toHaveTextContent("Rol actualizado: Luis Mora ahora tiene el rol Gerente.");
  });

  it("revalida el estado real del sistema sin recargar la aplicación", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/system/status"
        ? respond({ api: "available", database: "available", checkedAtUtc: "2026-09-23T18:00:00Z" })
        : respond(administrator),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/estado");
    expect(await screen.findByText("Base de datos")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Volver a comprobar" }));
    await waitFor(() => expect(fetchMock.mock.calls.filter(([url]) => url === "/api/system/status")).toHaveLength(2));
  });
});
