
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { RouterProvider, createMemoryRouter } from "react-router-dom";
import { afterEach, describe, expect, it, vi } from "vitest";
import { routes } from "./routes";
import Swal from "sweetalert2";

vi.mock("sweetalert2", () => ({
  default: { fire: vi.fn().mockResolvedValue({ isConfirmed: true }) },
}));

const administrator = { id: 1, name: "Ana Admin", email: "ana@cadisa.test", role: "Administrador" };
// El saludo cambia según la hora (Buenos días, Buenas tardes, Buenas noches).
const SALUDO_ANA = /^Buen(os días|as tardes|as noches), Ana$/;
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
  "/mi-agenda",
  "/mi-agenda/123",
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
    expect(await screen.findByRole("heading", { name: SALUDO_ANA })).toBeInTheDocument();
    expect(screen.getByRole("navigation", { name: "Navegación principal" })).toHaveTextContent("Usuarios");
    expect(screen.getByRole("img", { name: "CADISA, Calidad y Distinción" })).toBeInTheDocument();
  });

  it.each([
    ["Administrador", ["Órdenes", "Agenda", "Clientes", "Servicios", "Facturación", "Usuarios", "Mi cuenta"]],
    ["Operaciones", ["Órdenes", "Agenda", "Clientes", "Servicios", "Mi cuenta"]],
    ["Técnico", ["Órdenes", "Mi agenda", "Mi cuenta"]],
    ["Facturación", ["Facturación", "Mi cuenta"]],
  ])("muestra en Inicio solo las áreas permitidas a %s", async (rol, areas) => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond({ ...administrator, role: rol })));
    renderAt("/");
    await screen.findByRole("heading", { name: SALUDO_ANA });

    const enlaces = screen.getAllByRole("link")
      .filter((enlace) => enlace.classList.contains("area-card"))
      .map((enlace) => enlace.querySelector("strong")?.textContent);
    expect(enlaces).toEqual(areas);
    expect(screen.getByRole("navigation", { name: "Navegación principal" })).toHaveTextContent(areas[0]);
  });

  it("muestra la barra lateral contraída en Inicio y permite expandirla", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond(administrator)));
    renderAt("/");
    const boton = await screen.findByRole("button", { name: "Expandir barra lateral" });
    expect(boton).toHaveAttribute("aria-expanded", "false");
    expect(document.querySelector(".app-shell")).toHaveClass("collapsed");
    expect(screen.getByRole("link", { name: "Clientes" })).toHaveAttribute("title", "Clientes");

    fireEvent.click(boton);
    expect(screen.getByRole("button", { name: "Contraer barra lateral" })).toHaveAttribute("aria-expanded", "true");
    expect(document.querySelector(".app-shell")).not.toHaveClass("collapsed");
  });

  it("abre el menú de perfil con Mi cuenta, Cambiar contraseña y Cerrar sesión", async () => {
    vi.stubGlobal("fetch", vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me" ? respond(administrator) : respond([]),
    )));
    renderAt("/clientes");
    const perfil = await screen.findByRole("button", { name: "Perfil de Ana Admin" });
    expect(screen.getByRole("navigation", { name: "Navegación principal" })).not.toHaveTextContent("Mi cuenta");

    fireEvent.click(perfil);
    const menu = screen.getByRole("menu", { name: "Opciones de la cuenta" });
    expect(menu).toHaveTextContent("ana@cadisa.test");
    expect(screen.getAllByRole("menuitem").map((item) => item.textContent)).toEqual([
      "Mi cuenta",
      "Cambiar contraseña",
      "Cerrar sesión",
    ]);

    fireEvent.keyDown(window, { key: "Escape" });
    expect(screen.queryByRole("menu")).not.toBeInTheDocument();
    expect(perfil).toHaveAttribute("aria-expanded", "false");
  });

  it("abre Clientes en el listado y registra desde el botón del encabezado, como Órdenes", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url.startsWith("/api/clientes/buscar?")
          ? respond({ clientes: [], pagina: 1, tamanoPagina: 10, totalRegistros: 0, totalPaginas: 0, coincidenciaExacta: false })
          : respond([]),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/clientes");

    expect(await screen.findByRole("search", { name: "Buscar clientes" })).toBeInTheDocument();
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith(
      "/api/clientes/buscar?termino=&pagina=1&tamanoPagina=10",
      expect.anything(),
    ));
    expect(screen.queryByRole("tab")).not.toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Registrar cliente" }));
    expect(screen.getByText("Registrar cliente", { selector: "[aria-current]" })).toBeInTheDocument();
    expect(screen.queryByRole("search", { name: "Buscar clientes" })).not.toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "‹ Volver al listado" }));
    expect(await screen.findByRole("search", { name: "Buscar clientes" })).toBeInTheDocument();
  });

  it("busca clientes con la barra común y muestra el listado estándar", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url.startsWith("/api/clientes/buscar?")
          ? respond({
              clientes: [{
                clienteID: 4, identificacion: "101110111", nombre: "Ana Prueba", tipoCliente: "Persona física",
                telefono: "88887777", correo: "ana@cliente.test", estado: "Activo",
                direcciones: [{ direccionExacta: "Centro", distrito: "Carmen", canton: "San José", provincia: "San José" }],
              }],
              pagina: 1, tamanoPagina: 10, totalRegistros: 1, totalPaginas: 1, coincidenciaExacta: false,
            })
          : respond([]),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/clientes");

    const barra = await screen.findByRole("search", { name: "Buscar clientes" });
    fireEvent.change(screen.getByLabelText("Datos del cliente"), { target: { value: "Ana" } });
    fireEvent.submit(barra);

    expect(await screen.findByText("1 cliente (filtrados)")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Ver expediente de Ana Prueba" })).toBeInTheDocument();
    expect(screen.getByText("Activo", { selector: "span" })).toHaveClass("status-pill");
  });

  it("muestra Facturación como listado y abre el estado de cuenta desde la fila", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url.startsWith("/api/facturacion/facturas")
          ? respond([{
              facturaID: 1, numeroFactura: "FAC-0001", clienteID: 4, clienteNombre: "Ana Prueba",
              fechaEmision: "2026-10-20T00:00:00", fechaVencimiento: null,
              total: 25000, abonado: 0, saldoPendiente: 25000, estado: "Pendiente",
            }])
          : url === "/api/facturacion/estado-cuenta/4"
            ? respond({ clienteNombre: "Ana Prueba", saldoTotal: 25000, movimientos: [] })
            : respond([]),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/facturacion");

    expect(await screen.findByRole("heading", { name: "Facturación" })).toBeInTheDocument();
    expect(await screen.findByText("FAC-0001")).toBeInTheDocument();
    expect(screen.getByText("Pendiente", { selector: "span" })).toHaveClass("status-pill", "estado-pendiente");
    expect(screen.getAllByText(/25\s?000,00/).length).toBeGreaterThan(0);

    fireEvent.click(screen.getByRole("button", { name: "Estado de cuenta de Ana Prueba" }));
    expect(screen.getByText("Estado de cuenta · Ana Prueba", { selector: "[aria-current]" })).toBeInTheDocument();
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/facturacion/estado-cuenta/4", expect.anything()));
    expect(await screen.findByText("Saldo total actual")).toBeInTheDocument();
  });

  it("en Facturación avisa cuando la API o la base no están actualizadas", async () => {
    vi.stubGlobal("fetch", vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url.startsWith("/api/facturacion/facturas")
          ? respond({ mensaje: "La base de datos no está actualizada. Ejecute Codigo BD\\Actualizar-BaseDatos.ps1 y reinicie la API." }, 503)
          : url === "/api/facturacion/ordenes-por-facturar"
            ? respond(null, 404)
            : respond([]),
    )));
    renderAt("/facturacion");

    expect(await screen.findByText(/La base de datos no está actualizada/)).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Órdenes por facturar" }));
    expect(await screen.findByText("La API no está actualizada. Reiníciela después de actualizar el código.")).toBeInTheDocument();
  });

  it("no deja entrar a Facturación a un técnico", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond({ ...administrator, role: "Técnico" })));
    renderAt("/facturacion");

    await screen.findByRole("heading", { name: SALUDO_ANA });
    expect(screen.queryByRole("heading", { name: "Facturación" })).not.toBeInTheDocument();
  });

  it("genera la factura desde Órdenes por facturar y abre su detalle", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string, opciones?: RequestInit) => Promise.resolve(
      url === "/api/auth/me"
        ? respond({ ...administrator, role: "Facturación" })
        : url === "/api/auth/csrf"
          ? respond({ token: "csrf" })
          : url === "/api/facturacion/ordenes-por-facturar"
            ? respond([{
                ordenCompletaID: 7, numeroOrden: "ORD-000007", clienteID: 4, clienteNombre: "Ana Prueba",
                fechaServicio: "2026-11-02T00:00:00", montoEstimado: 30000, estado: "Finalizada",
              }])
            : url === "/api/facturacion/ordenes/7/factura" && opciones?.method === "POST"
              ? respond({ facturaId: 9, numeroFactura: "F-00000009", mensaje: "Factura generada exitosamente." }, 201)
              : url === "/api/facturacion/facturas/9"
                ? respond({
                    facturaID: 9, numeroFactura: "F-00000009", ordenCompletaID: 7, numeroOrden: "ORD-000007",
                    clienteID: 4, clienteNombre: "Ana Prueba", clienteIdentificacion: "101110111",
                    abonado: 0, pagos: [], fechaEmision: "2026-11-11T18:00:00",
                    fechaVencimiento: "2026-12-11T00:00:00", estado: "Pendiente",
                    subtotal: 20000, impuestos: 2600, total: 22600, saldoPendiente: 22600,
                    detalles: [{ descripcion: "Limpieza general", cantidad: 2, precioUnitario: 10000, subtotalLinea: 20000 }],
                  })
                : respond([]),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/facturacion");

    fireEvent.click(await screen.findByRole("button", { name: "Órdenes por facturar" }));
    fireEvent.click(await screen.findByRole("button", { name: "Generar factura de ORD-000007" }));

    expect(await screen.findByText("Factura F-00000009 generada para la orden ORD-000007.")).toBeInTheDocument();
    const detalle = await screen.findByRole("dialog", { name: "F-00000009" });
    expect(detalle).toHaveTextContent("Limpieza general");
    expect(detalle).toHaveTextContent("Ana Prueba");
    expect(detalle).toHaveTextContent("ORD-000007");
    expect(detalle).toHaveTextContent("Todavía no hay pagos registrados.");
    expect(screen.getByRole("button", { name: "Descargar PDF" })).toBeInTheDocument();
  });

  it("lista los empleados con nombre completo, filtro y estado", async () => {
    vi.stubGlobal("fetch", vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond({ ...administrator, role: "Operaciones" })
        : url === "/api/empleados"
          ? respond([
              { empleadoId: 1, cedula: "101", nombre: "Carlos", apellido1: "Mora", apellido2: "Solís", correo: null, estadoId: 9, estadoNombre: "Activo" },
              { empleadoId: 2, cedula: "202", nombre: "Daniela", apellido1: "Rojas", apellido2: "", correo: "d@cadisa.test", estadoId: 10, estadoNombre: "Inactivo" },
            ])
          : respond([]),
    )));
    renderAt("/empleados");

    expect(await screen.findByText("Carlos Mora Solís")).toBeInTheDocument();
    expect(screen.getByText("2 empleados")).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText("Buscar"), { target: { value: "daniela" } });
    expect(screen.queryByText("Carlos Mora Solís")).not.toBeInTheDocument();
    expect(screen.getByText("1 empleado (filtrados)")).toBeInTheDocument();
  });

  it("no muestra Registrar cliente a Operaciones", async () => {
    const operador = { ...administrator, role: "Operaciones" };
    vi.stubGlobal("fetch", vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me" ? respond(operador) : respond([]),
    )));
    renderAt("/clientes");

    expect(await screen.findByRole("heading", { name: "Clientes" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Registrar cliente" })).not.toBeInTheDocument();
  });

  it("permite contraer la barra lateral en escritorio", async () => {
    vi.stubGlobal("fetch", vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me" ? respond(administrator) : respond([]),
    )));
    renderAt("/clientes");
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
    expect(await screen.findByRole("heading", { name: SALUDO_ANA })).toBeInTheDocument();
    expect(screen.getByRole("navigation", { name: "Navegación principal" })).not.toHaveTextContent("Usuarios");
  });

  it("redirige a Operaciones si intenta abrir la gestión de usuarios directamente", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(respond({ ...administrator, role: "Operaciones" })));
    renderAt("/usuarios");
    expect(await screen.findByRole("heading", { name: SALUDO_ANA })).toBeInTheDocument();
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

  it("permite al técnico consultar solo el listado asignado y no ofrece acciones operativas", async () => {
    const tecnico = { id: 7, name: "Luis Mora", email: "luis@cadisa.test", role: "Técnico" };
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(tecnico)
        : url.startsWith("/api/ordenes?")
          ? respond({
              ordenes: [{
                ordenCompletaID: 12,
                numeroOrden: "ORD-000012",
                clienteNombre: "Cliente de prueba",
                fechaServicio: "2026-10-09T00:00:00",
                tecnicoNombre: "Luis Mora",
                montoEstimado: 25000,
                estado: "Asignada",
              }],
              pagina: 1,
              tamanoPagina: 10,
              totalRegistros: 1,
              totalPaginas: 1,
            })
          : url === "/api/servicios/activos"
            ? respond([])
            : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/ordenes");

    expect(await screen.findByText("ORD-000012")).toBeInTheDocument();
    expect(screen.getByText(/únicamente las órdenes asignadas/i)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Ver detalle" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Modificar" })).not.toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith(
      "/api/ordenes?pagina=1&tamanoPagina=10",
      { credentials: "same-origin" },
    );
  });

  it.each([
    ["Operaciones", false],
    ["Administrador", true],
  ])("lista las órdenes y muestra el detalle a %s (exportar: %s)", async (rol, puedeExportar) => {
    const operador = { ...administrator, role: rol };
    const orden = {
      ordenCompletaID: 12,
      numeroOrden: "ORD-000012",
      clienteNombre: "Cliente de prueba",
      fechaServicio: "2026-10-09T00:00:00",
      tecnicoNombre: "Luis Mora",
      montoEstimado: 25000,
      estado: "Asignada",
    };
    const detalle = {
      ...orden,
      clienteID: 3,
      direccionID: 5,
      direcciones: [{ direccionID: 5, descripcion: "San José - Centro" }],
      horaInicio: "09:00:00",
      prioridad: "Normal",
      observaciones: "Revisar equipo",
      servicios: [{
        servicioID: 2,
        nombreServicio: "Mantenimiento",
        codigoServicio: "MANT",
        cantidad: 1,
      }],
      asignaciones: [],
      historialEstados: [],
      documentos: [],
    };
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(operador)
        : url.startsWith("/api/ordenes?")
          ? respond({
              ordenes: [orden],
              pagina: 1,
              tamanoPagina: 10,
              totalRegistros: 1,
              totalPaginas: 1,
            })
          : url === "/api/ordenes/12/detalle"
            ? respond(detalle)
            : url === "/api/ordenes/estados"
              ? respond(["Pendiente", "Asignada", "En progreso", "Finalizada"])
              : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/ordenes");

    expect(await screen.findByText("ORD-000012")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Filtros" }));
    await waitFor(() => expect(
      [...screen.getByRole("option", { name: "Todos los estados" }).closest("select")!.options].map((o) => o.text),
    ).toEqual(["Todos los estados", "Pendiente", "Asignada", "En progreso", "Finalizada"]));
    expect(fetchMock).toHaveBeenCalledWith(
      "/api/ordenes?pagina=1&tamanoPagina=10",
      { credentials: "same-origin" },
    );
    fireEvent.click(screen.getByRole("button", { name: "Ver detalle" }));

    expect(await screen.findByText("San José - Centro")).toBeInTheDocument();
    expect(screen.getByText("MANT · Mantenimiento")).toBeInTheDocument();
    await waitFor(() => expect(screen.getByRole("heading", { name: "Detalle · ORD-000012" })).toHaveFocus());

    if (puedeExportar) {
      expect(screen.getByRole("button", { name: "Exportar PDF" })).toBeInTheDocument();
      expect(screen.getByRole("link", { name: "Imprimir" })).toHaveAttribute("href", "/ordenes/12/imprimir");
    } else {
      expect(screen.queryByRole("button", { name: "Exportar PDF" })).not.toBeInTheDocument();
      expect(screen.queryByRole("link", { name: "Imprimir" })).not.toBeInTheDocument();
    }
  });

  it("en Crear orden busca el cliente mientras se escribe y lo elige con Enter", async () => {
    const operador = { ...administrator, role: "Operaciones" };
    const cliente = {
      clienteID: 2, tipoClienteID: 1, tipoCliente: "Persona física", identificacion: "999990002",
      nombre: "Luis Prueba", telefono: "88880002", correo: "luis@example.test", estadoID: 1, estado: "Activo",
      tipoPagoID: 1, tipoPago: "Contado",
      direcciones: [{ direccionID: 7, provincia: "San José", canton: "San José", distrito: "Merced", direccionExacta: "Calle 1" }],
    };
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(operador)
        : url.startsWith("/api/ordenes?")
          ? respond({ ordenes: [], pagina: 1, tamanoPagina: 10, totalRegistros: 0, totalPaginas: 0 })
          : url === "/api/servicios/activos"
            ? respond([])
            : url.startsWith("/api/clientes/buscar?")
              ? respond({ clientes: [cliente], pagina: 1, tamanoPagina: 8, totalRegistros: 1, totalPaginas: 1, coincidenciaExacta: false })
              : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/ordenes");

    fireEvent.click(await screen.findByRole("button", { name: "Crear orden" }));
    const buscador = await screen.findByRole("combobox", { name: "Cliente" });
    fireEvent.change(buscador, { target: { value: "Lu" } });

    expect(await screen.findByRole("option", { name: /Luis Prueba/ })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith(expect.stringContaining("/api/clientes/buscar?termino=Lu"), expect.anything());
    expect(screen.queryByRole("button", { name: "Buscar cliente" })).not.toBeInTheDocument();

    fireEvent.keyDown(buscador, { key: "Enter" });

    expect(await screen.findByText("Luis Prueba")).toBeInTheDocument();
    // Una sola dirección: queda elegida.
    expect(screen.getByLabelText("Dirección del servicio")).toHaveValue("7");
    expect(screen.getByRole("button", { name: "Cambiar cliente" })).toBeInTheDocument();
  });

  it("registra un servicio nuevo desde Crear orden y lo deja seleccionado", async () => {
    const operador = { ...administrator, role: "Operaciones" };
    let registrado = false;
    const fetchMock = vi.fn().mockImplementation((url: string, opciones?: RequestInit) => {
      if (url === "/api/servicios" && opciones?.method === "POST") {
        registrado = true;
        return Promise.resolve(respond({ servicioId: 9, codigo: "004", mensaje: "Servicio 004 registrado correctamente y habilitado para nuevas órdenes." }, 201));
      }
      return Promise.resolve(
        url === "/api/auth/me"
          ? respond(operador)
          : url === "/api/auth/csrf"
            ? respond({ token: "csrf" })
            : url.startsWith("/api/ordenes?")
              ? respond({ ordenes: [], pagina: 1, tamanoPagina: 10, totalRegistros: 0, totalPaginas: 0 })
              : url === "/api/servicios/categorias"
                ? respond([{ categoriaServicioID: 2, descripcionCategoriaServicio: "Limpieza" }])
                : url === "/api/servicios/activos"
                  ? respond(registrado
                    ? [{ servicioId: 9, codigo: "004", nombre: "Pulido de pisos", unidadCobro: "Servicio", precioBase: 35000, impuesto: 13 }]
                    : [])
                  : respond(null, 404),
      );
    });
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/ordenes");

    fireEvent.click(await screen.findByRole("button", { name: "Crear orden" }));
    fireEvent.click(await screen.findByRole("button", { name: "¿No existe? Registrar servicio nuevo" }));

    const dialogo = await screen.findByRole("dialog", { name: "Registrar servicio nuevo" });
    expect(dialogo).toHaveTextContent("El código se asigna automáticamente.");
    fireEvent.change(screen.getByLabelText("Nombre *"), { target: { value: "Pulido de pisos" } });
    fireEvent.change(await screen.findByLabelText("Categoría *"), { target: { value: "2" } });
    fireEvent.change(screen.getByLabelText("Precio base (₡) *"), { target: { value: "35000" } });
    fireEvent.click(screen.getByRole("button", { name: "Registrar y agregar" }));

    expect(await screen.findByText("Servicio 004 registrado correctamente y habilitado para nuevas órdenes.")).toBeInTheDocument();
    expect(await screen.findByDisplayValue(/Pulido de pisos/)).toBeInTheDocument();
    expect(screen.queryByRole("dialog", { name: "Registrar servicio nuevo" })).not.toBeInTheDocument();
    const envio = fetchMock.mock.calls.find(([url, opciones]) => url === "/api/servicios" && opciones?.method === "POST");
    expect(JSON.parse(String(envio?.[1]?.body))).not.toHaveProperty("codigo");
    // Registrar el servicio no envía la orden ni saca al usuario del formulario.
    expect(fetchMock.mock.calls.some(([url, opciones]) => url === "/api/ordenes" && opciones?.method === "POST")).toBe(false);
    expect(screen.queryByText("Revise los datos indicados antes de guardar.")).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Crear orden de servicio" })).toBeInTheDocument();
  });

  it("al intentar crear una orden sube hasta el mensaje del resultado", async () => {
    const operador = { ...administrator, role: "Operaciones" };
    vi.stubGlobal("fetch", vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(operador)
        : url.startsWith("/api/ordenes?")
          ? respond({ ordenes: [], pagina: 1, tamanoPagina: 10, totalRegistros: 0, totalPaginas: 0 })
          : url === "/api/servicios/activos"
            ? respond([])
            : respond(null, 404),
    )));
    const scrollTo = vi.spyOn(window, "scrollTo");
    renderAt("/ordenes");

    fireEvent.click(await screen.findByRole("button", { name: "Crear orden" }));
    fireEvent.click(await screen.findByRole("button", { name: "Crear orden de servicio" }));

    expect(await screen.findByText("Revise los datos indicados antes de guardar.")).toBeInTheDocument();
    expect(scrollTo).toHaveBeenCalledWith({ top: 0, behavior: "smooth" });
    scrollTo.mockRestore();
  });

  it("filtra las órdenes con la barra compacta y la lista de técnicos", async () => {
    const operador = { ...administrator, role: "Operaciones" };
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(operador)
        : url.startsWith("/api/ordenes?")
          ? respond({ ordenes: [], pagina: 1, tamanoPagina: 10, totalRegistros: 0, totalPaginas: 0 })
          : url === "/api/agenda/opciones"
            ? respond({ categorias: [], tecnicos: [{ empleadoId: 7, nombre: "Luis Mora", categoriaServicioIds: [] }] })
            : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/ordenes");

    const barra = await screen.findByRole("search", { name: "Filtrar órdenes" });
    const menu = screen.getByRole("button", { name: "Filtros" });
    expect(menu).toHaveAttribute("aria-expanded", "false");
    fireEvent.click(menu);
    expect(menu).toHaveAttribute("aria-expanded", "true");
    const tecnico = await screen.findByRole("option", { name: "Luis Mora" });
    fireEvent.change(tecnico.closest("select")!, { target: { value: "7" } });
    expect(screen.getByRole("button", { name: /Filtros/ })).toHaveTextContent("1");
    fireEvent.submit(barra);

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith(
      expect.stringMatching(/^\/api\/ordenes\?.*tecnicoId=7/),
      { credentials: "same-origin" },
    ));
  });

  it("muestra el listado de servicios con filtros y lleva a editar al Administrador", async () => {
    const servicios = [
      { servicioId: 1, codigo: "LIM-01", nombre: "Limpieza general", categoriaServicioID: 1, categoria: "Oficinas", unidadCobro: "Hora", precioBase: 25000, impuesto: 13, tiempoEstimado: "2 horas", estado: "Activo" },
      { servicioId: 2, codigo: "VID-02", nombre: "Ventanales", categoriaServicioID: 2, categoria: "Fachadas", unidadCobro: "m2", precioBase: 1800, impuesto: 13, tiempoEstimado: null, estado: "Inactivo" },
    ];
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url === "/api/servicios"
          ? respond(servicios)
          : url === "/api/servicios/categorias"
            ? respond([
              { categoriaServicioID: 1, descripcionCategoriaServicio: "Oficinas" },
              { categoriaServicioID: 2, descripcionCategoriaServicio: "Fachadas" },
            ])
            : url === "/api/servicios/2"
              ? respond({ ...servicios[1], descripcion: "Vidrios" })
              : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/servicios");

    expect(await screen.findByText("Limpieza general")).toBeInTheDocument();
    expect(screen.queryByRole("tab")).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Registrar servicio" })).toBeInTheDocument();
    expect(screen.getByText("2 servicios")).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText("Buscar"), { target: { value: "ventan" } });
    expect(screen.queryByText("Limpieza general")).not.toBeInTheDocument();
    expect(screen.getByText("1 servicio (filtrados)")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Editar Ventanales" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/servicios/2", expect.anything()));
    expect(await screen.findByText("Editar VID-02", { selector: "[aria-current]" })).toBeInTheDocument();
    expect(screen.getByLabelText("Código")).toBeDisabled();
  });

  it("busca, valida y reprograma una orden desde el flujo de modificación", async () => {
    const operador = { ...administrator, role: "Operaciones" };
    const fechaOriginal = new Date();
    fechaOriginal.setDate(fechaOriginal.getDate() + 1);
    const fechaNueva = new Date(fechaOriginal);
    fechaNueva.setDate(fechaNueva.getDate() + 1);
    const comoFecha = (fecha: Date) => [
      fecha.getFullYear(),
      String(fecha.getMonth() + 1).padStart(2, "0"),
      String(fecha.getDate()).padStart(2, "0"),
    ].join("-");
    const orden = {
      ordenCompletaID: 12,
      numeroOrden: "ORD-000012",
      clienteNombre: "Cliente de prueba",
      fechaServicio: `${comoFecha(fechaOriginal)}T00:00:00`,
      tecnicoNombre: "Luis Mora",
      montoEstimado: 25000,
      estado: "Asignada",
    };
    const detalle = {
      ...orden,
      clienteID: 3,
      direccionID: 5,
      direcciones: [{ direccionID: 5, descripcion: "San José - Centro" }],
      horaInicio: "09:00:00",
      prioridad: "Normal",
      observaciones: "Revisar equipo",
      servicios: [{
        servicioID: 2,
        nombreServicio: "Mantenimiento",
        codigoServicio: "MANT",
        cantidad: 1,
      }],
    };
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(operador)
        : url.startsWith("/api/ordenes?")
          ? respond({
              ordenes: [orden],
              pagina: 1,
              tamanoPagina: 10,
              totalRegistros: 1,
              totalPaginas: 1,
            })
          : url === "/api/ordenes/buscar?numeroOrden=ORD-000012"
            ? respond(detalle)
            : url === "/api/servicios/activos"
              ? respond([{
                  servicioId: 2,
                  codigo: "MANT",
                  nombre: "Mantenimiento",
                  unidadCobro: "Unidad",
                  precioBase: 25000,
                  impuesto: 13,
                }])
              : url === "/api/auth/csrf"
                ? respond({ token: "csrf-test" })
                : url === "/api/ordenes/12"
                  ? respond({
                      mensaje: "La orden fue reprogramada.",
                      estado: "Reprogramada",
                      cambios: [{
                        campo: "fechaServicio",
                        valorAnterior: comoFecha(fechaOriginal),
                        valorNuevo: comoFecha(fechaNueva),
                      }],
                    })
                  : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/ordenes");

    expect(await screen.findByText("ORD-000012")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Modificar" }));
    fireEvent.change(await screen.findByLabelText("Fecha del servicio"), {
      target: { value: comoFecha(fechaNueva) },
    });
    fireEvent.click(screen.getByRole("button", { name: "Guardar cambios" }));
    expect(await screen.findByText("Revise los datos indicados antes de guardar.")).toBeInTheDocument();
    expect(fetchMock).not.toHaveBeenCalledWith(
      "/api/ordenes/12",
      expect.objectContaining({ method: "PUT" }),
    );

    fireEvent.change(screen.getByLabelText("Motivo de reprogramación"), {
      target: { value: "Solicitud del cliente" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Guardar cambios" }));

    await waitFor(() => expect(Swal.fire).toHaveBeenCalledWith(
      expect.objectContaining({ icon: "success", title: "Guardado correctamente" }),
    ));
    expect(fetchMock).toHaveBeenCalledWith(
      "/api/ordenes/12",
      expect.objectContaining({
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-TOKEN": "csrf-test",
        },
        body: JSON.stringify({
          direccionID: 5,
          fechaServicio: `${comoFecha(fechaNueva)}T00:00:00`,
          horaInicio: "09:00:00",
          observaciones: "Revisar equipo",
          estado: "Asignada",
          motivoReprogramacion: "Solicitud del cliente",
          servicios: [{ servicioID: 2, cantidad: 1 }],
        }),
      }),
    );
  });

  it("confirma visiblemente el cambio de rol de una cuenta", async () => {
    const operador = { id: 2, name: "Luis Mora", email: "luis@cadisa.test", role: "Operaciones", status: "Activo" };
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/users" ? respond([operador]) : url === "/api/auth/csrf" ? respond({ token: "t" }) : respond(administrator),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/usuarios");
    fireEvent.change(await screen.findByLabelText("Rol de Luis Mora"), { target: { value: "Gerente" } });
    expect(await screen.findByText("El rol de Luis Mora cambió a Gerente.")).toHaveAttribute("role", "status");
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

  it("RM-10-01: prevalida un archivo Excel en Clientes y muestra el resumen al importar", async () => {
    const prevalidacion = {
      nombreArchivo: "lote.xlsx",
      totalFilas: 2,
      filasValidas: 1,
      filasDuplicadas: 1,
      filasConError: 0,
      columnasFaltantes: [],
      tieneErroresCriticos: false,
      puedeImportar: true,
      mensaje: "Prevalidación lista: 1 fila(s) válida(s) y 1 duplicada(s).",
      filas: [
        {
          fila: 2,
          estado: "valida",
          tipoCliente: "Persona física",
          identificacion: "105550666",
          nombre: "Elena Mora Solís",
          telefono: "88112233",
          correo: "elena@ejemplo.cr",
          ubicacion: "San José, Central, Carmen",
          condicionPago: "Contado",
          detalle: "Lista para importar.",
        },
        {
          fila: 3,
          estado: "duplicada",
          tipoCliente: "Persona jurídica",
          identificacion: "3101555666",
          nombre: "Inversiones del Valle S. A.",
          telefono: "22334455",
          correo: "contacto@valle.cr",
          ubicacion: "Heredia, Central, Heredia",
          condicionPago: "Crédito",
          detalle: "Ya existe un cliente con esta identificación en el sistema.",
        },
      ],
      errores: [],
      reporteErroresBase64: "UEs=",
      resumen: null,
    };

    const importado = {
      ...prevalidacion,
      puedeImportar: false,
      mensaje: "Importación completada: se registraron 1 cliente(s) en una sola transacción y se omitieron 1 duplicado(s).",
      resumen: {
        usuario: "Ana Solís",
        fecha: "2026-11-11T18:30:00Z",
        totalFilas: 2,
        importadas: 1,
        duplicadasOmitidas: 1,
        conError: 0,
      },
    };

    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url === "/api/auth/csrf"
          ? respond({ token: "csrf-excel" })
          : url.startsWith("/api/clientes/buscar")
            ? respond({ clientes: [], pagina: 1, tamanoPagina: 10, totalRegistros: 0, totalPaginas: 0 })
            : url === "/api/catalogos/provincias" || url === "/api/catalogos/tipos-pago"
              ? respond([])
              : url === "/api/administracion/importaciones/clientes/validar"
                ? respond(prevalidacion)
                : url === "/api/administracion/importaciones/clientes/importar"
                  ? respond(importado)
                  : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/clientes");

    fireEvent.click(await screen.findByRole("button", { name: "Importar desde Excel" }));
    const inputArchivo = await screen.findByLabelText("Archivo Excel (.xlsx)");
    const archivo = new File(["contenido-xlsx"], "lote.xlsx", {
      type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    });
    fireEvent.change(inputArchivo, { target: { files: [archivo] } });

    fireEvent.click(screen.getByRole("button", { name: "Validar archivo" }));
    expect(await screen.findByText("Elena Mora Solís")).toBeInTheDocument();
    expect(screen.getByText("Válida")).toBeInTheDocument();
    expect(screen.getByText("Duplicada")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Confirmar e importar (1)" }));
    expect(await screen.findByText(/Importación completada/)).toBeInTheDocument();
    expect(screen.getByText("Ana Solís")).toBeInTheDocument();
  });

  it("RM-10-02: exige motivo al desactivar un usuario y protege la cuenta propia del administrador", async () => {
    const usuarios = [
      { id: 1, name: "Ana Solís", email: "admin@cadisa.test", role: "Administrador", status: "Activo" },
      { id: 2, name: "Luis Mora", email: "luis@cadisa.test", role: "Operaciones", status: "Activo" },
    ];
    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url === "/api/users"
          ? respond(usuarios)
          : url === "/api/auth/csrf"
            ? respond({ token: "csrf-estado" })
            : url === "/api/administracion/registros/usuario/2/estado"
              ? respond({ mensaje: "El usuario quedó desactivado. No se podrá usar en operaciones nuevas; su historial se conserva." })
              : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/usuarios");

    await screen.findByText("Luis Mora");
    expect(screen.getByRole("button", { name: "Desactivar a Ana Solís" })).toBeDisabled();
    const botonLuis = screen.getByRole("button", { name: "Desactivar a Luis Mora" });
    expect(botonLuis).toBeEnabled();

    fireEvent.click(botonLuis);
    expect(await screen.findByRole("dialog", { name: "Desactivar usuario" })).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Desactivar" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Indique el motivo");

    fireEvent.change(screen.getByLabelText("Motivo *"), {
      target: { value: "Salida de la empresa" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Desactivar" }));

    expect(await screen.findByText(/El usuario quedó desactivado/)).toBeInTheDocument();
  });

  it("RQNF-013: muestra y filtra la bitácora de acciones críticas en Estado del sistema", async () => {
    const bitacoraInicial = {
      registros: [
        {
          bitacoraId: 101,
          fechaUtc: "2026-11-11T19:00:00Z",
          actorUsuarioId: 1,
          usuario: "Ana Solís (admin@cadisa.test)",
          usuarioAfectadoId: null,
          correoIntentado: null,
          categoria: "Facturación y pagos",
          entidad: "Factura",
          operacion: "FacturaGenerada",
          valoresRelevantes: "Entidad=Factura;FacturaID=12;Numero=F-00000012;OrdenID=34;Total=45200.00",
        },
        {
          bitacoraId: 102,
          fechaUtc: "2026-11-11T19:05:00Z",
          actorUsuarioId: 1,
          usuario: "Ana Solís (admin@cadisa.test)",
          usuarioAfectadoId: null,
          correoIntentado: null,
          categoria: "Clientes",
          entidad: "Cliente",
          operacion: "ClienteActualizado",
          valoresRelevantes: "ClienteID=5; Campo=Teléfono; Anterior=88881111; Nuevo=88882222",
        },
      ],
      categoriasDisponibles: [
        "Acceso y seguridad",
        "Clientes",
        "Servicios",
        "Órdenes",
        "Facturación y pagos",
        "Administración",
      ],
      totalMostrado: 2,
    };

    const bitacoraFiltrada = {
      ...bitacoraInicial,
      registros: [bitacoraInicial.registros[0]],
      totalMostrado: 1,
    };

    const fetchMock = vi.fn().mockImplementation((url: string) => Promise.resolve(
      url === "/api/auth/me"
        ? respond(administrator)
        : url === "/api/system/status"
          ? respond({ api: "available", database: "available", checkedAtUtc: "2026-11-11T19:10:00Z" })
          : url.startsWith("/api/administracion/bitacora") && url.includes("categoria=")
            ? respond(bitacoraFiltrada)
            : url.startsWith("/api/administracion/bitacora")
              ? respond(bitacoraInicial)
              : respond(null, 404),
    ));
    vi.stubGlobal("fetch", fetchMock);
    renderAt("/estado");

    expect(await screen.findByText("FacturaGenerada")).toBeInTheDocument();
    expect(screen.getByText("ClienteActualizado")).toBeInTheDocument();
    expect(screen.getByText(/Numero=F-00000012/)).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText("Categoría de auditoría"), {
      target: { value: "Facturación y pagos" },
    });

    await waitFor(() => expect(screen.queryByText("ClienteActualizado")).not.toBeInTheDocument());
    expect(screen.getByText("FacturaGenerada")).toBeInTheDocument();
  });
});
