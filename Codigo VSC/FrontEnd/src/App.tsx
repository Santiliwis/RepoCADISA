import { BrowserRouter, Route, Routes } from "react-router-dom";
import { AppLayout } from "./components/AppLayout";
import { modules } from "./modules";
import { ClientesPage } from "./pages/ClientesPage";
import { DashboardPage } from "./pages/DashboardPage";
import { ModulePage } from "./pages/ModulePage";
import { CambiarContraseña, Usuario } from "./pages/Usuario";

export function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<AppLayout />}>
          <Route index element={<DashboardPage />} />
          <Route
            path="/usuarios/cambiar-contraseña"
            element={<CambiarContraseña usuarioId={1} />}
          />

          {modules.map((module) => (
            <Route
              key={module.path}
              path={module.path}
              element={
                module.path === "/usuarios" ? (
                  <Usuario />
                ) : module.path === "/clientes" ? (
                  <ClientesPage />
                ) : (
                  <ModulePage module={module} />
                )
              }
            />
          ))}
        </Route>
      </Routes>
    </BrowserRouter>
  );
}
