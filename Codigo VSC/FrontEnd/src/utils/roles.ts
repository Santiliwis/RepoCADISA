// "Técnico" -> "tecnico": compara roles sin depender de tildes ni mayúsculas.
export function normalizarRol(rol: string): string {
  return rol
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .toLocaleLowerCase("es");
}
