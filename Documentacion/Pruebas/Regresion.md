# Regresión — flujos completos

Se recorre antes de cada PR a `main` y antes de cada demo, con los datos demo y una cuenta por rol. Toma unos 20 minutos. Si algo falla, se registra como defecto en el plan del sprint y no se fusiona el PR.

Anotar al final: fecha, quién lo hizo, commit, navegador y resultado.

| # | Flujo | Rol | Pasos | Resultado esperado |
|---|---|---|---|---|
| R-01 | Acceso | Todos | Iniciar sesión, cerrar sesión, entrar con contraseña incorrecta. | Entra con los datos correctos; con los incorrectos muestra un mensaje genérico. El menú muestra solo las secciones del rol. |
| R-02 | Recuperar contraseña | Usuario activo | «¿Olvidó su contraseña?», abrir el correo y crear una contraseña nueva. | Llega el correo con la marca; el enlace funciona una sola vez y vence a los 30 min. Nunca se envía la contraseña en el correo. |
| R-03 | Usuarios | Administrador | Registrar un usuario y cambiarle el rol. | Aparece en el listado; el correo de activación llega; el cambio de rol queda en la bitácora. |
| R-04 | Clientes | Administrador | Ver el listado, filtrar por tipo y estado, registrar un cliente con una cédula ya existente y después uno válido, y abrir su expediente. | La cédula duplicada se rechaza; el cliente válido aparece en el listado. |
| R-05 | Servicios | Administrador | Registrar un servicio con un código duplicado y después uno válido, y editarlo desde la fila. | El duplicado se rechaza; Código y Nombre se ven deshabilitados al editar. |
| R-06 | Crear orden | Operaciones | Crear una orden con una fecha pasada y después una válida. | La fecha pasada se rechaza; la vista sube al mensaje; la orden aparece en el listado como «Pendiente». |
| R-07 | Asignar técnico | Operaciones | Asignar un técnico a la orden; intentar asignar otro técnico ocupado en ese horario. | El técnico ocupado se rechaza; la asignación aparece en el calendario de la Agenda. |
| R-08 | Modificar y reprogramar | Operaciones | Cambiar la fecha y la hora de la orden. | Se valida la disponibilidad; el historial registra el cambio. |
| R-09 | Técnico | Técnico | Entrar y ver las órdenes. | Ve solo sus órdenes, sin acciones de gestión; la API responde 403 si intenta otras rutas. |
| R-10 | PDF e impresión | Administrador | Exportar el PDF e imprimir la orden. | El PDF tiene el logo y los colores de la marca, sin cortes; la impresión coincide con el PDF. |
| R-11 | Facturación | Administrador | Generar la factura de una orden finalizada, filtrar por estado y abrir el estado de cuenta desde la fila. | Montos en colones; saldo correcto. |
| R-12 | Celular | Cualquiera | Repetir R-04, R-06 y la Agenda a 375 px (modo dispositivo de DevTools o teléfono). | Sin desplazamiento lateral de la página; las tablas se ven como tarjetas; botones de al menos 44 px. |
| R-13 | Rendimiento rápido | Cualquiera | Con DevTools → Network, abrir Órdenes, Clientes y Agenda. | Ninguna solicitud tarda más de 3 s y no hay respuestas 4xx ni 5xx inesperadas. |

## Registro

| Fecha | Persona | Commit | Navegador | Resultado | Defectos |
|---|---|---|---|---|---|
| | | | | | |
