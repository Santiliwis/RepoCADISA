# Matriz de casos de prueba

Inventario inicial del 28 de octubre de 2026 (rama `main`, después del PR #47). Cada HU nueva agrega sus casos aquí.

**Estado**:

- **Auto ✔**: prueba automática que pasa en el reporte más reciente.
- **Manual ✔ (fecha)**: ejecutado a mano, con su evidencia.
- **Pendiente**: definido, todavía sin ejecutar.
- **Defecto**: falla conocida, con su ID en la tabla de defectos.

Reporte automático vigente: [Reportes/Reporte-2026-10-29.md](Reportes/Reporte-2026-10-29.md) (303 de 303 correctas).

## 1. Pruebas automáticas existentes

| Grupo | Cubre | Cantidad | Archivo |
|---|---|---:|---|
| Matriz de permisos | RQNF-003: cada ruta de la API rechaza a los roles sin permiso (401/403) y deja pasar a los autorizados; servicios registrados en la inyección. | 103 | `Backend/SGO.CADISA.Api.Tests/PermissionMatrixTests.cs` |
| Validación de clientes | RQNF-015 / RM-02-01: cédulas, teléfonos, correos, longitudes, campos obligatorios y casos negativos. | 46 | `RQNF015_ValidacionesClienteTests.cs` |
| Validación de usuarios | RQNF-015 / RM-01-02: correo, contraseña segura, nombre y cédula. | 39 | `RQNF015_ValidacionesUsuarioTests.cs` |
| Registro de clientes (integración) | RQNF-015: la API devuelve 400 con el campo que falla. | 11 | `RQNF015_RegistroIntegracionTests.cs` |
| Manejo de errores | RQNF-016: `ProblemDetails` con `trackingId`, sin detalles internos y con registro en el log. | 13 | `RQNF016_*.cs` |
| Disponibilidad de técnicos | RM-05-01/02: duración estimada, superposición de intervalos, servicios sin duración y choque al asignar o reprogramar (DEF-01/02). | 17 | `DisponibilidadTecnicosCalculatorTests.cs` |
| Estados de orden | RM-04: estados cerrados y no editables. | 10 | `EstadosOrdenTests.cs` |
| PDF y correo | RM-04-04 y RM-01-04: plantilla HTML del PDF, PDF de respaldo y correo con texto escapado. | 4 | `HtmlOrdenPdfGeneratorTests.cs`, `QuestPdfOrdenGeneratorTests.cs`, `PlantillaCorreoTests.cs` |
| Estado del sistema | Salud de la API y de la base. | 2 | `Pruebas/SGO.CADISA.Application.Tests` |
| Rutas y pantallas | Navegación por rol, redirección sin sesión, listados, filtros, formularios y flujo de modificar orden. | 39 | `FrontEnd/src/routes.test.tsx` |
| Agenda | Consulta de disponibilidad y calendario por técnico. | 2 | `FrontEnd/src/pages/AgendaPage.test.tsx` |
| Utilidades | Formatos en colones y fechas, estados y saludo. | 17 | `FrontEnd/src/utils/*.test.ts` |

## 2. Casos por módulo

### Acceso y usuarios (RM-01)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-ACC-01 | RM-01-01 | Iniciar sesión con datos correctos | Auto | Entra y ve el menú de su rol. | Auto ✔ |
| CP-ACC-02 | RM-01-01 | Contraseña incorrecta (negativo) | Manual (por automatizar) | 401 con un mensaje genérico. | Pendiente |
| CP-ACC-03 | RM-01-01 | Seis intentos fallidos en un minuto (negativo) | Manual | 429: «demasiados intentos». | Pendiente |
| CP-ACC-04 | RQNF-003 | Abrir una ruta sin sesión (negativo) | Auto | Redirige a iniciar sesión; la API responde 401. | Auto ✔ |
| CP-ACC-05 | RQNF-003 | Operaciones intenta usar la API de usuarios (negativo) | Auto | 403 en la API, no solo en la interfaz. | Auto ✔ |
| CP-USR-01 | RM-01-02 | Registrar un usuario válido | Manual | Aparece «Pendiente» y llega el correo de activación. | Pendiente |
| CP-USR-02 | RM-01-02 | Correo duplicado con mayúsculas o espacios (negativo) | Manual (por automatizar) | 409: el correo ya existe. | Pendiente |
| CP-USR-03 | RM-01-03 | Cambiar el rol | Auto + Manual | Mensaje de confirmación (automático); queda en la bitácora (manual). | Auto ✔ (mensaje) · bitácora pendiente |
| CP-USR-04 | RM-01-04 | Recuperar contraseña de una cuenta activa | Manual | Llega el correo con el enlace (nunca la contraseña); el enlace vence en 30 min y sirve una sola vez. | Pendiente |
| CP-USR-05 | RM-01-04 | Recuperar con un correo inexistente (negativo) | Manual | Mismo mensaje genérico; no revela si el correo existe. | Pendiente |

### Clientes (RM-02)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-CLI-01 | RM-02-03 | Listado completo al entrar, paginado | Auto | Muestra todos los clientes, 10 por página. | Auto ✔ |
| CP-CLI-02 | RM-02-03 | Buscar por cédula exacta, por nombre con tilde y filtrar por tipo y estado | Manual | Coincidencia exacta destacada; filtros combinables. | Pendiente |
| CP-CLI-03 | RM-02-01 | Registrar con una cédula ya existente (negativo) | Manual (por automatizar) | Rechazado, con un mensaje en el campo. | Pendiente |
| CP-CLI-04 | RM-02-01 | Cédula, teléfono o correo con formato inválido (negativo) | Auto | 400 con el campo que falla. | Auto ✔ |
| CP-CLI-05 | RM-02-02 | Actualizar el expediente; la identificación no se puede editar | Manual | Campo deshabilitado; los cambios se guardan. | Pendiente |
| CP-CLI-06 | RQNF-005 | Búsqueda con 10 001 clientes | Script | p95 ≤ 3 s. | Manual ✔ (2026-10-21, RQNF-005) |
| CP-RSP-01 | HU-RespaldosBaseDatos | Respaldo completo verificado, con retención y copia mensual | Script | Archivo `.bak` verificado, fila `Correcto`, archivos vencidos eliminados. | Manual ✔ (2026-11-04, desarrollo) |
| CP-RSP-02 | HU-RespaldosBaseDatos | Respaldo con base inexistente (negativo) | Script | Fila `Fallo`, código de salida 1, sin archivo parcial. | Manual ✔ (2026-11-04, desarrollo) |
| CP-RSP-03 | HU-RespaldosBaseDatos | Revisión mensual y prueba de restauración en producción | Manual | `CUMPLE` cada mes; restauración trimestral exitosa. | Pendiente de servidor de producción |
| CP-RST-01 | HU-RestauracionRpoRto | Simulacro de restauración con RPO ≤ 24 h y RTO ≤ 4 h | Script | Base restaurada, `CHECKDB` limpio, tablas iguales, tiempos en `simulacros.csv`, `CUMPLE`. | Manual ✔ (2026-11-04, desarrollo: total 1,5 s) |
| CP-RST-02 | HU-RestauracionRpoRto | Respaldo de más de 24 h o RTO excedido (negativo) | Script | `NO CUMPLE` con el motivo. | Manual ✔ (2026-11-04, desarrollo) |
| CP-RST-03 | HU-RestauracionRpoRto | Simulacro trimestral con respaldo real de producción | Manual | `Revisar-Simulacros.ps1` con `CUMPLE` por trimestre. | Pendiente de servidor de producción |

### Servicios (RM-03)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-SRV-01 | RM-03-01 | Registrar un servicio válido | Manual | Aparece en el listado como «Activo». | Pendiente |
| CP-SRV-02 | RM-03-01 | Código duplicado o precio negativo (negativo) | Manual | Rechazado, con un mensaje en el campo. | Pendiente |
| CP-SRV-03 | RM-03-02 | Editar desde el listado: Código y Nombre deshabilitados | Auto | Vista de edición con los campos deshabilitados. | Auto ✔ |
| CP-SRV-04 | RM-03-02 | Inactivar un servicio | Manual | No se ofrece al crear órdenes; sigue en el listado. | Pendiente |

### Órdenes de servicio (RM-04)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-ORD-01 | RM-04-01 | Crear una orden válida | Manual | Número `ORD-NNNNNN` generado por el sistema; estado «Pendiente»; la vista sube al mensaje. | Pendiente |
| CP-ORD-02 | RM-04-01 | Fecha u hora pasada (negativo) | Manual (por automatizar) | Rechazada antes de enviar. | Pendiente |
| CP-ORD-03 | RM-04-01 | Sin servicios o con cantidad 0 (negativo) | Manual | Rechazada, con un mensaje. | Pendiente |
| CP-ORD-04 | RM-04-02 | Modificar y reprogramar | Auto | El PUT envía el estado y la fecha nueva; queda en el historial. | Auto ✔ |
| CP-ORD-05 | RM-04-02 | Modificar una orden finalizada (negativo) | Auto + Manual | Edición bloqueada. | Auto ✔ (regla de estados cerrados) · pantalla pendiente |
| CP-ORD-06 | RM-04-03/05 | Listar y filtrar por número, cliente, fecha, técnico y estado | Auto | Filtros enviados a la API; contador en «Filtros». | Auto ✔ |
| CP-ORD-07 | RM-04-03 | El técnico ve solo sus órdenes | Auto + Manual | Sin acciones de gestión y con la política de lectura de la API (automático); el filtro por empleado con datos reales es manual. | Auto ✔ (pantalla y política) · filtro pendiente |
| CP-ORD-08 | RM-04-04 | Exportar el PDF (Administrador) | Auto + Manual | PDF con la marca generado desde la plantilla HTML (automático); queda en la bitácora (manual). | Auto ✔ (PDF) · bitácora pendiente |
| CP-ORD-09 | RM-04-04 | Exportar sin permiso (negativo) | Auto + Manual | 403 (automático); registrado en `SecurityAudit` (manual). | Auto ✔ (403) · bitácora pendiente |
| CP-ORD-10 | RQNF-006 | 30 usuarios creando y consultando órdenes a la vez | Script | 0 errores; p95 ≤ 3 s. | Manual ✔ (2026-10-28, RQNF-006) |

### Agenda y asignación (RM-05)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-AGE-01 | RM-05-02 | Consultar la disponibilidad por fecha, hora y especialidad | Auto | Técnicos disponibles y en conflicto. | Auto ✔ |
| CP-AGE-02 | RM-05-02 | Calendario semanal por técnico | Auto | Eventos con técnico, día y hora; filtro por técnico. | Auto ✔ |
| CP-AGE-03 | RM-05-01 | Asignar un técnico libre | Manual | Asignada; aparece en el calendario. | Pendiente |
| CP-AGE-04 | RM-05-01 | Asignar un técnico con otra orden **superpuesta** (negativo) | Auto + Manual | Rechazada, con el número de la orden que se cruza. | Auto ✔ (regla de choque) · Manual ✔ (2026-10-29, API: ORD-000007 a las 10:00 contra ORD-000006 de 09:00 a 11:00) |
| CP-AGE-05 | RM-04-02 | Reprogramar a un horario donde el técnico ya está ocupado (negativo) | Auto + Manual | 400 con el error en el campo `horaInicio`; un horario libre sí se guarda. | Auto ✔ (regla de choque) · Manual ✔ (2026-10-29, API) |
| CP-AGE-06 | RM-05-01 | Reasignar sin indicar el motivo (negativo) | Manual | Rechazada: «indique el motivo». | Pendiente |

### Facturación (RM-07)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-FAC-01 | RM-07-01 | Listado de facturas con filtro por estado | Auto | Montos en colones; estado con color. | Auto ✔ |
| CP-FAC-02 | RM-07-01 | Estado de cuenta desde la fila | Auto | Movimientos y saldo del cliente. | Auto ✔ |
| CP-FAC-03 | RM-07-01 | Generar la factura de una orden no finalizada (negativo) | Manual | Rechazada. | Pendiente |
| CP-FAC-04 | RM-07-01 | La factura muestra el nombre real del cliente | Manual | Nombre del cliente, no «Cliente N». | **Defecto DEF-03** |

### No funcionales

| ID | RQNF | Caso | Evidencia | Estado |
|---|---|---|---|---|
| CP-RNF-01 | RQNF-005 | p95 ≤ 3 s en las consultas interactivas | `Documentacion/Requisitos/RQNF-005-Rendimiento.md` | Manual ✔ (2026-10-21) |
| CP-RNF-02 | RQNF-006 | 30 usuarios concurrentes | `RQNF-006-UsuariosConcurrentes.md` | Manual ✔ (2026-10-28) |
| CP-RNF-03 | RQNF-008 | Vistas críticas en escritorio y celular | `RQNF-008-MatrizCompatibilidad.md` | Parcial: faltan Edge, Android real e iOS |
| CP-RNF-04 | RQNF-009 | 99,5 % de disponibilidad mensual | `RQNF-009-Disponibilidad.md` | Pendiente de producción |

## 3. Próximas pruebas para automatizar

Son los casos negativos que hoy se prueban a mano y conviene llevar a xUnit o Vitest, para que corran en cada reporte: CP-ACC-02, CP-ACC-03, CP-USR-02, CP-CLI-03, CP-ORD-02, CP-ORD-03, CP-SRV-02 y la bitácora de CP-USR-03, CP-ORD-08 y CP-ORD-09. DEF-01 y DEF-02 se corrigieron el 29 de octubre: la regla está en `DisponibilidadTecnicosCalculator.BuscarChoque`, con 5 pruebas automáticas, y la consulta de ocupaciones en `OcupacionTecnicoAD`.

## 4. Defectos conocidos

| ID | Caso | Descripción | Severidad | Dónde | Estado |
|---|---|---|---|---|---|
| DEF-01 | CP-AGE-04 | Al asignar un técnico, el choque de horario solo se detecta si la otra orden empieza **a la misma hora exacta**. Dos órdenes que se superponen (08:00–10:00 y 09:00–11:00) se aceptan. La Agenda sí calcula la superposición con `DisponibilidadTecnicosCalculator`. | Alta | `ObtenerOrdenesServicioAD.AsignarTecnicoAsync` («Validar CHOQUE DE HORARIO») | Corregido (2026-10-29) |
| DEF-02 | CP-AGE-05 | Al modificar o reprogramar una orden no se valida la disponibilidad del técnico asignado, aunque la pantalla dice «La disponibilidad se confirma al guardar». | Alta | `ActualizarOrdenServicioAD` | Corregido (2026-10-29) |
| DEF-03 | CP-FAC-04 | Las facturas muestran «Cliente N» en lugar del nombre del cliente. | Media | `ConsultarFacturacionAD.ObtenerPorEstadoAsync` | Abierto |
