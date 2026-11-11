// "Técnico" -> "tecnico": compara roles sin depender de tildes ni mayúsculas.
export function normalizarRol(rol: string): string {
  return rol
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .toLocaleLowerCase("es");
}

// Mismos roles que la política BillingManagement de la API (RM-07 y RM-08).
export const ROLES_FACTURACION = ["Administrador", "Facturación"];

export function puedeFacturar(rol: string | null | undefined): boolean {
  return ROLES_FACTURACION.some((permitido) => normalizarRol(permitido) === normalizarRol(rol ?? ""));
}
