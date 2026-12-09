import { lazy, Suspense, type ReactNode } from "react";
import {
  redirect,
  type LoaderFunctionArgs,
  type RouteObject,
} from "react-router-dom";

import {
  getSession,
  listUsers,
} from "./api/authApi";

import { getSystemStatus } from "./api/systemApi";

import { AppLayout } from "./components/AppLayout";
import { AppLoading } from "./components/AppLoading";

import { normalizarRol, puedeFacturar } from "./utils/roles";

import { ActivatePage } from "./pages/ActivatePage";
import { DashboardPage } from "./pages/DashboardPage";
import { ErrorPage } from "./pages/ErrorPage";
import { ForgotPasswordPage } from "./pages/ForgotPasswordPage";
import { LoginPage } from "./pages/LoginPage";
import { ResetPasswordPage } from "./pages/ResetPasswordPage";
import { SystemStatusPage } from "./pages/SystemStatusPage";
import { UsersPage } from "./pages/UsersPage";

import EmpleadosPanel from "./components/EmpleadosPanel";

import {
  CambiarContrasenaPage,
  Usuario,
} from "./pages/Usuario";

const AgendaPage = lazy(() =>
  import("./pages/AgendaPage").then((m) => ({ default: m.AgendaPage }))
);
const ClientesPage = lazy(() =>
  import("./pages/ClientesPage").then((m) => ({ default: m.ClientesPage }))
);
const FacturacionPanel = lazy(() => import("./components/FacturacionPanel"));
const MiAgendaTecnicoPage = lazy(() =>
  import("./pages/MiAgendaTecnicoPage").then((m) => ({ default: m.MiAgendaTecnicoPage }))
);
const MiOrdenTecnicoDetallePage = lazy(() =>
  import("./pages/MiOrdenTecnicoDetallePage").then((m) => ({ default: m.MiOrdenTecnicoDetallePage }))
);
const OrdenImprimirPage = lazy(() => import("./pages/OrdenImprimirPage"));
const OrdenesPage = lazy(() =>
  import("./pages/OrdenesPage").then((m) => ({ default: m.OrdenesPage }))
);
const ReportesPage = lazy(() =>
  import("./pages/ReportesPage").then((m) => ({ default: m.ReportesPage }))
);
const ServiciosPage = lazy(() =>
  import("./pages/ServiciosPage").then((m) => ({ default: m.ServiciosPage }))
);

function conCarga(vista: ReactNode) {
  return <Suspense fallback={<AppLoading />}>{vista}</Suspense>;
}

import type {
  SystemStatusResult,
} from "./types/systemStatus";


async function requireSession() {
  const session = await getSession();

  if (!session) {
    throw redirect("/iniciar-sesion");
  }

  return session;
}


async function requireAdmin() {
  const session = await requireSession();

  if (session.role !== "Administrador") {
    throw redirect("/");
  }

  return session;
}


async function requireClientAccess() {
  const session = await requireSession();

  if (
    !["Administrador", "Operaciones"].includes(
      session.role
    )
  ) {
    throw redirect("/");
  }

  return session;
}


async function requireServiceAccess() {
  const session = await requireSession();

  if (
    !["Administrador", "Operaciones"].includes(
      session.role
    )
  ) {
    throw redirect("/");
  }

  return session;
}


async function requireOrderAccess() {
  const session = await requireSession();
  const role = normalizarRol(session.role);

  if (!["administrador", "operaciones", "tecnico"].includes(role)) {
    throw redirect("/");
  }

  return session;
}

async function requireTechnicianAccess() {
  const session = await requireSession();

  if (normalizarRol(session.role) !== "tecnico") {
    throw redirect("/");
  }

  return session;
}

async function requireBillingAccess() {
  const session = await requireSession();

  if (!puedeFacturar(session.role)) {
    throw redirect("/");
  }

  return session;
}

async function requireOperationsAccess() {
  const session = await requireSession();

  if (!["Administrador", "Operaciones"].includes(session.role)) {
    throw redirect("/");
  }

  return session;
}

// FUNCIÓN NUEVA PARA REPORTES
async function requireReportsAccess() {
  const session = await requireSession();
  const role = normalizarRol(session.role);

  if (!["administrador", "gerente"].includes(role)) {
    throw redirect("/");
  }

  return session;
}


export async function systemStatusLoader({
  request,
}: LoaderFunctionArgs): Promise<SystemStatusResult> {
  await requireAdmin();

  try {
    return {
      state: "loaded",
      value: await getSystemStatus(
        request.signal
      ),
    };
  } catch (error) {
    if (
      error instanceof DOMException &&
      error.name === "AbortError"
    ) {
      throw error;
    }

    return {
      state: "error",
    };
  }
}


export const routes: RouteObject[] = [
  {
    path: "/iniciar-sesion",
    element: <LoginPage />,
  },

  {
    path: "/activar-cuenta",
    element: <ActivatePage />,
  },

  {
    path: "/olvide-contrasena",
    element: <ForgotPasswordPage />,
  },

  {
    path: "/restablecer-contrasena",
    element: <ResetPasswordPage />,
  },

  // Vista de impresión sin sidebar ni topbar.
  {
    path: "/ordenes/:id/imprimir",
    loader: requireAdmin,
    element: conCarga(<OrdenImprimirPage />),
    errorElement: <ErrorPage />,
  },

  {
    id: "app",
    loader: requireSession,
    element: <AppLayout />,
    errorElement: <ErrorPage />,
    HydrateFallback: AppLoading,

    children: [
      {
        index: true,
        element: <DashboardPage />,
      },

      {
        path: "usuarios",
        loader: async () => {
          await requireAdmin();
          return listUsers();
        },
        element: <UsersPage />,
      },

      {
        path: "mi-cuenta",
        element: <Usuario />,
      },

      {
        path: "usuarios/cambiar-contraseña",
        element: <CambiarContrasenaPage />,
      },

      {
        path: "clientes",
        loader: requireClientAccess,
        element: conCarga(<ClientesPage />),
      },

      {
        path: "empleados",
        loader: requireOperationsAccess,
        element: <EmpleadosPanel />,
      },

      {
        path: "servicios",
        loader: requireServiceAccess,
        element: conCarga(<ServiciosPage />),
      },

      {
        path: "ordenes",
        loader: requireOrderAccess,
        element: conCarga(<OrdenesPage />),
      },

      {
        path: "facturacion",
        loader: requireBillingAccess,
        element: conCarga(<FacturacionPanel />),
      },

      {
        path: "reportes",
        loader: requireReportsAccess,
        element: conCarga(<ReportesPage />),
      },

      {
        path: "agenda",
        loader: requireOperationsAccess,
        element: conCarga(<AgendaPage />),
      },

      {
        path: "mi-agenda",
        loader: requireTechnicianAccess,
        element: conCarga(<MiAgendaTecnicoPage />),
      },

      {
        path: "mi-agenda/:id",
        loader: requireTechnicianAccess,
        element: conCarga(<MiOrdenTecnicoDetallePage />),
      },

      {
        path: "estado",
        loader: systemStatusLoader,
        element: <SystemStatusPage />,
      },

      // Rutas heredadas redirigidas a los módulos reales (sin pantallas «próximamente»).
      {
        path: "tecnicos",
        loader: () => redirect("/empleados"),
      },
      {
        path: "cuentas-por-cobrar",
        loader: () => redirect("/facturacion"),
      },
      {
        path: "administracion",
        loader: () => redirect("/estado"),
      },
      {
        path: "*",
        loader: () => redirect("/"),
      },
    ],
  },
];
