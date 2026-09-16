import { BrowserRouter, Route, Routes } from "react-router-dom";
import { AppLayout } from "./components/AppLayout";
import { modules } from "./modules";
import { DashboardPage } from "./pages/DashboardPage";
import { ModulePage } from "./pages/ModulePage";

export function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<AppLayout />}>
          <Route index element={<DashboardPage />} />
          {modules.map((module) => (
            <Route key={module.path} path={module.path} element={<ModulePage module={module} />} />
          ))}
        </Route>
      </Routes>
    </BrowserRouter>
  );
}
