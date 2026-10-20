
import { useEffect, useState } from "react";

interface Empleado {
  empleadoId: number;
  cedula: string;
  nombre: string;
  apellido1: string;
  apellido2: string;
  correo: string | null;
  estadoId: number;
  estadoNombre: string | null;
}

export default function EmpleadosPanel() {
  const [empleados, setEmpleados] = useState<Empleado[]>([]);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    const controller = new AbortController();

    async function cargarEmpleados() {
      try {
        const response = await fetch("/api/empleados", {
          credentials: "same-origin",
          signal: controller.signal,
        });

        if (!response.ok) {
          throw new Error("No se pudieron cargar los empleados.");
        }

        const datos: Empleado[] = await response.json();
        setEmpleados(datos);
      } catch (err) {
        if (controller.signal.aborted) return;

        setError(
          err instanceof Error
            ? err.message
            : "Error al consultar empleados."
        );
      } finally {
        if (!controller.signal.aborted) {
          setCargando(false);
        }
      }
    }

    cargarEmpleados();

    return () => controller.abort();
  }, []);

  return (
    <section>
      <h2>Gestión de empleados</h2>

      {cargando && <p>Cargando empleados...</p>}

      {error && <p role="alert">{error}</p>}

      {!cargando && !error && (
        <table>
          <thead>
            <tr>
              <th>Nombre</th>
              <th>Cédula</th>
              <th>Apellido1</th>
              <th>Apellido2</th>
              <th>Correo</th>
              <th>EstadoID</th>
            </tr>
          </thead>

          <tbody>
            {empleados.length === 0 ? (
              <tr>
                <td colSpan={6}>
                  No hay empleados registrados.
                </td>
              </tr>
            ) : (
              empleados.map((empleado) => (
                <tr key={empleado.empleadoId}>
                  <td>{empleado.nombre}</td>
                  <td>{empleado.cedula}</td>
                  <td>{empleado.apellido1}</td>
                  <td>{empleado.apellido2}</td>
                  <td>{empleado.correo ?? "—"}</td>
                  <td>{empleado.estadoId}</td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      )}
    </section>
  );
}
