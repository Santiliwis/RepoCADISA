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

import FacturacionPanel from "./components/FacturacionPanel";

import { modules } from "./modules";

import { ActivatePage } from "./pages/ActivatePage";
import { AgendaPage } from "./pages/AgendaPage";
import { MiAgendaTecnicoPage } from "./pages/MiAgendaTecnicoPage";
import { MiOrdenTecnicoDetallePage } from "./pages/MiOrdenTecnicoDetallePage";
import { ClientesPage } from "./pages/ClientesPage";
import { DashboardPage } from "./pages/DashboardPage";
import { ForgotPasswordPage } from "./pages/ForgotPasswordPage";
import { LoginPage } from "./pages/LoginPage";
import { ModulePage } from "./pages/ModulePage";
import { OrdenesPage } from "./pages/OrdenesPage";
import OrdenImprimirPage from "./pages/OrdenImprimirPage";
import { ResetPasswordPage } from "./pages/ResetPasswordPage";
import { ServiciosPage } from "./pages/ServiciosPage";
import { SystemStatusPage } from "./pages/SystemStatusPage";
import { UsersPage } from "./pages/UsersPage";
import { ReportesPage } from "./pages/ReportesPage"; // <-- IMPORT NUEVO

import EmpleadosPanel from "./components/EmpleadosPanel";

import {
  CambiarContrasenaPage,
  Usuario,
} from "./pages/Usuario";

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
    element: <OrdenImprimirPage />,
  },

  {
    id: "app",
    loader: requireSession,
    element: <AppLayout />,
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
        element: <ClientesPage />,
      },

      {
        path: "empleados",
        loader: requireOperationsAccess,
        element: <EmpleadosPanel />,
      },

      {
        path: "servicios",
        loader: requireServiceAccess,
        element: <ServiciosPage />,
      },

      {
        path: "ordenes",
        loader: requireOrderAccess,
        element: <OrdenesPage />,
      },

      {
        path: "facturacion",
        loader: requireBillingAccess,
        element: <FacturacionPanel />,
      },

      // RUTA NUEVA PARA REPORTES
      {
        path: "reportes",
        loader: requireReportsAccess,
        element: <ReportesPage />,
      },

      {
        path: "agenda",
        loader: requireOperationsAccess,
        element: <AgendaPage />,
      },

      // SPRINT 3: Agenda exclusiva del técnico.
      {
        path: "mi-agenda",
        loader: requireTechnicianAccess,
        element: <MiAgendaTecnicoPage />,
      },

      // SPRINT 3: Detalle móvil de una orden.
      {
        path: "mi-agenda/:id",
        loader: requireTechnicianAccess,
        element: <MiOrdenTecnicoDetallePage />,
      },

      {
        path: "estado",
        loader: systemStatusLoader,
        element: <SystemStatusPage />,
      },

      ...modules
        .filter(
          (module) =>
            ![
              "/usuarios",
              "/clientes",
              "/empleados",
              "/servicios",
              "/ordenes",
              "/agenda",
              "/reportes",
            ].includes(module.path)
        )
        .map((module) => ({
          path: module.path.slice(1),
          element: (
            <ModulePage module={module} />
          ),
        })),
    ],
  },
];
