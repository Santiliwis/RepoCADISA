# Matriz de casos de prueba

Inventario inicial del 28 de octubre de 2026 (rama `main`, después del PR #47). Actualizado el 11 de noviembre de 2026 con el cierre del Sprint 3 (RM-06, RM-07 y RM-08). Cada HU nueva agrega sus casos aquí.

**Estado**:

- **Auto ✔**: prueba automática que pasa en el reporte más reciente.
- **Manual ✔ (fecha)**: ejecutado a mano, con su evidencia.
- **Pendiente**: definido, todavía sin ejecutar.
- **Defecto**: falla conocida, con su ID en la tabla de defectos.

Reporte automático vigente: [Reportes/Reporte-2026-11-11.md](Reportes/Reporte-2026-11-11.md) (410 de 410 correctas).

## 1. Pruebas automáticas existentes

| Grupo | Cubre | Cantidad | Archivo |
|---|---|---:|---|
| Matriz de permisos | RQNF-003: cada ruta de la API rechaza a los roles sin permiso (401/403) y deja pasar a los autorizados; servicios registrados en la inyección; ninguna ruta de facturación dentro de `/api/ordenes` (RM-08-02). | 140 | `Backend/SGO.CADISA.Api.Tests/PermissionMatrixTests.cs` |
| Arquitectura y contratos | RQNF-012: aislamiento entre capas (`Application` sin dependencias de `Infrastructure`, `Api` ni proveedores SQL; `Infrastructure` sin referencia a `Api`), registro de los 23 contratos `I*AD` y los 18 servicios de negocio en el contenedor, y exigencia de autorización en todos los endpoints salvo la lista pública explícita. | 45 | `RQNF012_ArquitecturaTests.cs` |
| Bitácora y auditoría | RQNF-013: clasificación de los 29 eventos críticos (más el caso no catalogado) por categoría y entidad, resolución de entidad específica en cambios de estado, truncamiento seguro a 200 caracteres, resolución de actor, validación de filtros y endpoint `/api/administracion/bitacora`. | 49 | `RQNF013_BitacoraAuditoriaTests.cs` |
| Validación de clientes | RQNF-015 / RM-02-01: cédulas, teléfonos, correos, longitudes, campos obligatorios y casos negativos. | 46 | `RQNF015_ValidacionesClienteTests.cs` |
| Validación de usuarios | RQNF-015 / RM-01-02: correo, contraseña segura, nombre y cédula. | 39 | `RQNF015_ValidacionesUsuarioTests.cs` |
| Registro de clientes (integración) | RQNF-015: la API devuelve 400 con el campo que falla. | 11 | `RQNF015_RegistroIntegracionTests.cs` |
| Manejo de errores | RQNF-016: `ProblemDetails` con `trackingId`, sin detalles internos y con registro en el log. | 13 | `RQNF016_*.cs` |
| Disponibilidad de técnicos | RM-05-01/02: duración estimada, superposición de intervalos, servicios sin duración y choque al asignar o reprogramar (DEF-01/02). | 17 | `DisponibilidadTecnicosCalculatorTests.cs` |
| Estados de orden | RM-04: estados cerrados y no editables. | 21 | `EstadosOrdenTests.cs` |
| Técnico en campo | RM-06-02: transiciones válidas e inválidas, mensaje con la transición siguiente y motivo al reprogramar. RM-06-03: formato, tamaño y firma real de las fotografías. | 24 | `TecnicoEnCampoTests.cs` |
| Facturación y cobros | RM-07-01: numeración, totales con impuesto, vencimiento, orden sin detalle y solo órdenes Finalizadas. RM-08-01: abono, pago total, montos inválidos o excedentes, medio, referencia y fecha (no futura ni anterior a la emisión), y fechas en hora de Costa Rica. | 33 | `ReglasFacturacionTests.cs` |
| PDF y correo | RM-04-04 y RM-01-04: plantilla HTML del PDF, PDF de respaldo y correo con texto escapado. | 4 | `HtmlOrdenPdfGeneratorTests.cs`, `QuestPdfOrdenGeneratorTests.cs`, `PlantillaCorreoTests.cs` |
| Administración (EP-10) | RM-10-01: plantilla Excel autorizada, prevalidación de filas válidas, duplicadas y con error, rechazo de columnas ausentes o archivos no válidos y reporte descargable por fila y campo. RM-10-02: validación de tipo, motivo obligatorio al desactivar, protección de cuenta propia y formato de bitácora. | 16 | `ImportacionClientesTests.cs`, `EstadoRegistroTests.cs` |
| Estado del sistema | Salud de la API y de la base. | 2 | `Pruebas/SGO.CADISA.Application.Tests` |
| Rutas y pantallas | Navegación por rol (incluido Facturación), redirección sin sesión, listados, filtros, formularios, buscador de clientes en órdenes, registro rápido de servicio, importación Excel (RM-10-01), activación/desactivación de registros (RM-10-02) y consulta/filtrado de bitácora (RQNF-013). | 50 | `FrontEnd/src/routes.test.tsx` |
| Mi agenda del técnico | RM-06-01: solo sus órdenes, detalle, llamar al cliente y sin acciones de gestión. | 14 | `FrontEnd/src/pages/MiAgendaTecnicoPage.test.tsx`, `MiOrdenTecnicoDetallePage.test.tsx` |
| Agenda | Consulta de disponibilidad y calendario por técnico. | 2 | `FrontEnd/src/pages/AgendaPage.test.tsx` |
| Utilidades | Formatos en colones y fechas (incluidas las de facturas en hora de Costa Rica), estados y saludo. | 18 | `FrontEnd/src/utils/*.test.ts` |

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
| CP-RSP-01 | RQNF-010 | Respaldo completo verificado, con retención y copia mensual | Script | Archivo `.bak` verificado, fila `Correcto`, archivos vencidos eliminados. | Manual ✔ (2026-11-04, desarrollo) |
| CP-RSP-02 | RQNF-010 | Respaldo con base inexistente (negativo) | Script | Fila `Fallo`, código de salida 1, sin archivo parcial. | Manual ✔ (2026-11-04, desarrollo) |
| CP-RSP-03 | RQNF-010 | Revisión mensual y prueba de restauración en producción | Manual | `CUMPLE` cada mes; restauración trimestral exitosa. | Pendiente de servidor de producción |
| CP-RST-01 | RQNF-011 | Simulacro de restauración con RPO ≤ 24 h y RTO ≤ 4 h | Script | Base restaurada, `CHECKDB` limpio, tablas iguales, tiempos en `simulacros.csv`, `CUMPLE`. | Manual ✔ (2026-11-04, desarrollo: total 1,5 s) |
| CP-RST-02 | RQNF-011 | Respaldo de más de 24 h o RTO excedido (negativo) | Script | `NO CUMPLE` con el motivo. | Manual ✔ (2026-11-04, desarrollo) |
| CP-RST-03 | RQNF-011 | Simulacro trimestral con respaldo real de producción | Manual | `Revisar-Simulacros.ps1` con `CUMPLE` por trimestre. | Pendiente de servidor de producción |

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

### Técnicos en campo (RM-06)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-TEC-01 | RM-06-01 | El técnico ve en su agenda solo sus órdenes, con fecha, dirección, contacto, servicios y estado | Auto | Listado y detalle de sus órdenes. | Auto ✔ · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-TEC-02 | RM-06-01 | Abrir por URL o API una orden de otro técnico (negativo) | Manual | La API la rechaza. | Manual ✔ (2026-11-11, API sobre base desechable): propia 200, ajena 404 |
| CP-TEC-03 | RM-06-02 | Asignada → En proceso → Finalizada | Auto + Manual | Se guarda el estado con fecha y usuario; la orden pasa a «Órdenes por facturar». Para finalizar, la API exige una observación con fotografía. | Auto ✔ (reglas) · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-TEC-04 | RM-06-02 | Transición no permitida (negativo) | Auto | Rechazada, con la transición válida siguiente. | Auto ✔ · Manual ✔ (2026-11-11, API sobre base desechable): 409 |
| CP-TEC-05 | RM-06-02 | Reprogramar sin motivo (negativo) y con motivo | Auto + Manual | Sin motivo se rechaza; con motivo queda en el historial. | Auto ✔ (regla) · pantalla pendiente |
| CP-TEC-06 | RM-06-03 | Observación con fotografías JPG, PNG o WEBP | Manual | Se guarda con autor y aparece en el historial. | Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-TEC-07 | RM-06-03 | Fotografía de más de 5 MB, otro formato o archivo renombrado (negativo) | Auto | Rechazada, con los formatos y el tamaño aceptados. | Auto ✔ · Manual ✔ (2026-11-11, API sobre base desechable): PDF renombrado, 400 |
| CP-TEC-08 | RM-06-03 | Guardar sin conexión (negativo) | Manual | Los datos siguen en pantalla y se puede reintentar. | Pendiente |

### Facturación (RM-07)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-FAC-01 | RM-08-02 | Listado de facturas con filtro por estado | Auto | Montos en colones; estado con color. | Auto ✔ |
| CP-FAC-02 | RM-08-02 | Estado de cuenta desde la fila | Auto | Movimientos y saldo del cliente. | Auto ✔ |
| CP-FAC-03 | RM-07-01 | Generar la factura de una orden no finalizada (negativo) | Auto + Manual | Rechazada: debe estar Finalizada. | Auto ✔ (regla) · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-FAC-04 | RM-07-01 | La factura muestra el nombre real del cliente | Manual | Nombre del cliente, no «Cliente N». | Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-FAC-05 | RM-07-01 | Generar desde «Órdenes por facturar» | Auto + Manual | Número `F-NNNNNNNN`, líneas, subtotal, impuestos, total, vencimiento y estado Pendiente. | Auto ✔ (pantalla y reglas) · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-FAC-06 | RM-07-01 | Facturar dos veces la misma orden (negativo) | Manual | 409 con la factura existente, que se abre. | Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-FAC-07 | RM-07-01 | Orden sin servicios valorizados (negativo) | Auto | Rechazada. | Auto ✔ |

### Cuentas por cobrar (RM-08)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-CXC-01 | RM-08-01 | Abono parcial | Auto + Manual | Saldo reducido y estado Abonada. | Auto ✔ (regla) · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-CXC-02 | RM-08-01 | Pago del saldo completo | Auto + Manual | Saldo cero y estado Pagada. | Auto ✔ (regla) · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-CXC-03 | RM-08-01 | Monto cero, negativo, mayor al saldo o con más de dos decimales; fecha futura o anterior a la emisión (negativo) | Auto + Manual | Rechazado; el saldo no cambia. | Auto ✔ (regla) · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-CXC-04 | RM-08-02 | Estado de cuenta en orden cronológico con saldo acumulado | Auto + Manual | Facturas y pagos ordenados; el saldo final coincide con lo pendiente. | Auto ✔ (pantalla) · Manual ✔ (2026-11-11, API sobre base desechable) |
| CP-CXC-05 | RM-08-02 | Técnico u Operaciones consultan datos financieros (negativo) | Auto | 403 en la API y sin acceso en la interfaz. | Auto ✔ |
| CP-CXC-06 | RM-08-01 | Dos abonos simultáneos a la misma factura (negativo) | Manual | El segundo valida contra el saldo actualizado; nunca queda negativo. | Manual ✔ (2026-11-11, API: dos pagos del saldo completo a la vez → 200 y 400; saldo final 0) |

### Administración y mantenimiento de datos (RM-10)

| ID | HU | Caso | Tipo | Esperado | Estado |
|---|---|---|---|---|---|
| CP-ADM-01 | RM-10-01 | Prevalidar un archivo Excel con la plantilla autorizada | Auto + Manual | Muestra filas válidas, duplicadas y con error sin modificar la base de datos. | Auto ✔ · Manual ✔ (2026-11-11, API sobre `CADISADB_DEMO`) |
| CP-ADM-02 | RM-10-01 | Importar un lote válido sin errores críticos | Auto + Manual | Inserta las filas válidas en una sola transacción, omite duplicadas, registra en `BitacoraSeguridad` y devuelve resumen con usuario, fecha y cantidades. | Auto ✔ · Manual ✔ (2026-11-11, API sobre `CADISADB_DEMO`) |
| CP-ADM-03 | RM-10-01 | Intentar importar un archivo con columnas obligatorias ausentes o formatos inválidos (negativo) | Auto + Manual | Rechaza el lote (422) sin aplicar ninguna fila y genera el reporte Excel descargable por fila y campo. | Auto ✔ · Manual ✔ (2026-11-11, API sobre `CADISADB_DEMO`) |
| CP-ADM-04 | RM-10-02 | Desactivar un usuario, cliente o técnico activo indicando el motivo | Auto + Manual | Pide motivo obligatorio, pasa a Inactivo, impide nuevas operaciones, conserva órdenes, facturas, pagos y bitácora, y registra `RegistroDesactivado`. | Auto ✔ · Manual ✔ (2026-11-11, API sobre `CADISADB_DEMO`) |
| CP-ADM-05 | RM-10-02 | Reactivar un registro inactivo y bloquear si existe restricción vigente (técnico inactivo) | Auto + Manual | Si el técnico está inactivo, rechaza reactivar su cuenta de usuario (409); al reactivar primero al técnico, habilita la cuenta y registra `RegistroReactivado`. | Auto ✔ · Manual ✔ (2026-11-11, API sobre `CADISADB_DEMO`) |
| CP-ADM-06 | RM-10-02 | El administrador intenta desactivar su propia cuenta durante la sesión (negativo) | Auto + Manual | Botón deshabilitado en pantalla y bloqueo 400 en la API. | Auto ✔ · Manual ✔ (2026-11-11, API sobre `CADISADB_DEMO`) |

### No funcionales

| ID | RQNF | Caso | Evidencia | Estado |
|---|---|---|---|---|
| CP-RNF-01 | RQNF-005 | p95 ≤ 3 s en las consultas interactivas | `Documentacion/Requisitos/RQNF-005-Rendimiento.md` | Manual ✔ (2026-10-21) |
| CP-RNF-02 | RQNF-006 | 30 usuarios concurrentes | `RQNF-006-UsuariosConcurrentes.md` | Manual ✔ (2026-10-28) |
| CP-RNF-03 | RQNF-008 | Vistas críticas en escritorio y celular | `RQNF-008-MatrizCompatibilidad.md` | Parcial: faltan Edge, Android real e iOS |
| CP-RNF-04 | RQNF-009 | 99,5 % de disponibilidad mensual | `RQNF-009-Disponibilidad.md` | Pendiente de producción |
| CP-RNF-05 | RQNF-012 | Organización en capas, control de versiones, revisión arquitectónica automatizada y ejecución en integración continua | `Documentacion/Requisitos/RQNF-012-ArquitecturaControlVersiones.md`, `.github/workflows/pruebas.yml`, `RQNF012_ArquitecturaTests.cs` | Auto ✔ (45 pruebas arquitectónicas + suite en CI) |
| CP-RNF-06 | RQNF-013 | Bitácora y auditoría de accesos, operaciones CRUD y financieras con usuario, fecha, entidad, operación y valores relevantes | `Documentacion/Requisitos/RQNF-013-BitacoraAuditoria.md`, `RQNF013_BitacoraAuditoriaTests.cs`, `BitacoraAuditoriaPanel.tsx` | Auto ✔ · Manual ✔ (2026-11-11, muestreo CRUD y financiero) |

## 3. Próximas pruebas para automatizar

Son los casos negativos que hoy se prueban a mano y conviene llevar a xUnit o Vitest, para que corran en cada reporte: CP-ACC-02, CP-ACC-03, CP-USR-02, CP-CLI-03, CP-ORD-02, CP-ORD-03, CP-SRV-02 y la bitácora de CP-USR-03, CP-ORD-08 y CP-ORD-09. DEF-01 y DEF-02 se corrigieron el 29 de octubre: la regla está en `DisponibilidadTecnicosCalculator.BuscarChoque`, con 5 pruebas automáticas, y la consulta de ocupaciones en `OcupacionTecnicoAD`.

## 4. Defectos conocidos

| ID | Caso | Descripción | Severidad | Dónde | Estado |
|---|---|---|---|---|---|
| DEF-01 | CP-AGE-04 | Al asignar un técnico, el choque de horario solo se detecta si la otra orden empieza **a la misma hora exacta**. Dos órdenes que se superponen (08:00–10:00 y 09:00–11:00) se aceptan. La Agenda sí calcula la superposición con `DisponibilidadTecnicosCalculator`. | Alta | `ObtenerOrdenesServicioAD.AsignarTecnicoAsync` («Validar CHOQUE DE HORARIO») | Corregido (2026-10-29) |
| DEF-02 | CP-AGE-05 | Al modificar o reprogramar una orden no se valida la disponibilidad del técnico asignado, aunque la pantalla dice «La disponibilidad se confirma al guardar». | Alta | `ActualizarOrdenServicioAD` | Corregido (2026-10-29) |
| DEF-03 | CP-FAC-04 | Las facturas muestran «Cliente N» en lugar del nombre del cliente. | Media | `ConsultarFacturacionAD.ObtenerPorEstadoAsync` | Corregido (2026-11-11) |
| DEF-04 | CP-CXC-05 | Un Técnico o un usuario de Operaciones podía leer una factura en `GET /api/ordenes/facturas/{id}`, y el rol Facturación no podía usar la facturación. | Alta | `OrdenesEndpoints` | Corregido (2026-11-11): rutas en `/api/facturacion` con la política `BillingManagement` |
| DEF-05 | CP-FAC-05 | No existía el script SQL de `Facturas`, `FacturaDetalles` y `Pagos`; en una base nueva, facturación fallaba. | Alta | `Codigo BD` | Corregido (2026-11-11): `17_RM-07-RM-08_Facturacion.sql` |
| DEF-06 | CP-CXC-04 | Se aceptaba un pago con fecha anterior a la emisión; el estado de cuenta quedaba con saldo acumulado negativo. | Media | `ReglasFacturacion.ValidarPago` | Corregido (2026-11-11) |
| DEF-07 | CP-TEC-01 | `06_EstadosOrdenes.sql` pasó a «En Proceso», pero las bases existentes y el demo tenían «En progreso»: esas órdenes no aparecían en «Mi agenda» y el técnico no podía finalizarlas. «Mi agenda» además usaba la categoría con ID fijo 4. | Alta | Scripts de estados y `ObtenerOrdenesServicioAD.ObtenerMiAgendaAsync` | Corregido (2026-11-11): `18_UnificarEstadoEnProceso.sql`, demo y filtro por nombre de categoría |
| DEF-08 | CP-ADM-04 | El registro de clientes guardaba `EstadoID = 1` («Pendiente» de la categoría Acceso) en lugar de «Activo» de la categoría Cliente, por lo que aparecían como «Pendiente» y no podían activarse ni desactivarse. | Media | `RegistroClienteLogica`, `RegistroClienteAD` y datos previos | Corregido (2026-11-11): `ObtenerEstadoActivoClienteAsync` y `19_RM-10-02_EstadoClientes.sql` |
