export interface ModuleDefinition {
  path: string;
  shortLabel: string;
  title: string;
  description: string;
}

export const modules: ModuleDefinition[] = [
  { path: "/usuarios", shortLabel: "US", title: "Usuarios y seguridad", description: "Autenticación, cuentas, roles y permisos." },
  { path: "/clientes", shortLabel: "CL", title: "Clientes", description: "Expedientes, contactos y direcciones de servicio." },
  { path: "/servicios", shortLabel: "SV", title: "Servicios", description: "Catálogo, categorías, tarifas y estados." },
  { path: "/ordenes", shortLabel: "OS", title: "Órdenes de servicio", description: "Registro, seguimiento y trazabilidad operativa." },
  { path: "/agenda", shortLabel: "AG", title: "Agenda y asignación", description: "Disponibilidad y asignación de personal técnico." },
  { path: "/tecnicos", shortLabel: "TC", title: "Técnicos en campo", description: "Trabajos asignados, avances y observaciones." },
  { path: "/facturacion", shortLabel: "FA", title: "Facturación interna", description: "Documentos internos generados desde órdenes finalizadas." },
  { path: "/cuentas-por-cobrar", shortLabel: "CC", title: "Cuentas por cobrar", description: "Pagos, abonos, saldos y vencimientos." },
  { path: "/reportes", shortLabel: "RP", title: "Reportes", description: "Indicadores operativos y financieros autorizados." },
  { path: "/administracion", shortLabel: "AD", title: "Administración de datos", description: "Importaciones y mantenimiento de registros." },
];
