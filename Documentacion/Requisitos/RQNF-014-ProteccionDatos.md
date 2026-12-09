# RQNF-014 — Protección de datos personales (Ley N.º 8968)

Requisito: el tratamiento de datos personales deberá ajustarse a la Ley costarricense N.º 8968 y limitar la información al propósito operativo autorizado.
Tipo: legal y privacidad.
Criterio: lista de verificación legal, accesos por rol y procedimiento de atención de solicitudes del titular.

> Este documento es la evidencia técnica del equipo. No sustituye la revisión de un profesional en Derecho. CADISA, como responsable de la base de datos, debe aprobar el aviso de privacidad, los plazos de conservación y el responsable de atender solicitudes antes de usar el sistema con datos reales.

## 1. Qué datos personales guarda el sistema y para qué

Solo se piden los datos necesarios para dar el servicio de limpieza, cobrarlo y controlar el acceso al sistema.

| Titular | Datos | Tabla | Para qué se usan |
|---|---|---|---|
| Cliente persona física | Cédula, nombre, apellidos, teléfono, correo, dirección exacta | `Persona`, `Cliente`, `Correo`, `Telefono`, `Direccion` | Identificar al cliente, coordinar la visita y facturar. |
| Cliente empresa | Cédula jurídica, razón social, teléfono, correo, dirección | `Empresa`, `Cliente` | Igual que el anterior. Los datos de la persona de contacto son los de la empresa. |
| Cliente (servicio) | Órdenes, observaciones y fotografías del lugar, facturas y pagos | `OrdenCompleta`, `ObservacionOrden`, `FotoObservacionOrden`, `Facturas`, `Pagos` | Documentar el trabajo realizado y el cobro. |
| Empleado | Cédula, nombre, apellidos, teléfono, correo, especialidades y salario | `Persona`, `Empleado`, `TecnicoEspecialidad` | Asignar órdenes y administrar al personal. El salario no se muestra en ninguna pantalla ni lo devuelve la API. |
| Usuario del sistema | Nombre, correo, rol y contraseña cifrada con PBKDF2 (nunca en texto) | `Usuario` | Iniciar sesión y aplicar permisos. |
| Usuario del sistema | Inicios de sesión, cambios de rol y exportaciones, con fecha y, en exportaciones denegadas, la IP | `BitacoraSeguridad` | Seguridad y auditoría (RQNF-013). |

No se guardan datos sensibles en el sentido del artículo 9 de la ley (origen racial, salud, religión, orientación sexual, etc.). Las observaciones del técnico son texto libre: la guía de uso indica no anotar datos de salud ni información personal ajena al servicio, y las fotografías deben mostrar el trabajo, no a personas.

## 2. Lista de verificación legal

Estado: **Cumple** (hay evidencia en el sistema), **Procedimiento** (se cumple con este documento y la operación de CADISA) o **Pendiente** (falta una decisión o un cambio).

| # | Obligación (Ley 8968) | Cómo se atiende en SGO-CADISA | Evidencia | Estado |
|---|---|---|---|---|
| 1 | Consentimiento informado del titular (art. 5) | El sistema no registra todavía la aceptación. Se propone leer o entregar el aviso de la sección 6 al registrar al cliente y guardar la fecha de aceptación. | Sección 6 | **Pendiente**: decisión de CADISA y campo en el registro de clientes |
| 2 | Informar finalidad, destinatarios, responsable y derechos (art. 5) | Aviso de privacidad de la sección 6. | Sección 6 | Procedimiento |
| 3 | Calidad: datos exactos, actualizados y adecuados al fin (art. 6) | Validaciones en interfaz y servidor (RQNF-015); actualización del expediente (RM-02-02); solo se piden los campos de la sección 1. | `RQNF-015-ValidacionDatos.md` | Cumple |
| 4 | No conservar datos más de lo necesario (art. 6) | Plazos de la sección 5; los respaldos se borran a los 30 días (diarios) y a los 12 meses (mensuales). | Sección 5, `RQNF-010-RespaldosBaseDatos.md` | Procedimiento |
| 5 | Derechos de acceso y rectificación (art. 7) | Procedimiento de la sección 4. Rectificación desde Clientes → Actualizar. | Sección 4 | Procedimiento |
| 6 | Derecho de supresión cuando el dato ya no es necesario (arts. 6 y 7) | Se inactiva el cliente y, si no hay obligación legal de conservar (por ejemplo, facturas), se anonimiza a mano según la sección 4. | Sección 4 | Procedimiento. **Pendiente**: función de anonimización en el sistema |
| 7 | Seguridad de los datos (art. 10) | Contraseñas con PBKDF2; sesión con cookie protegida y token CSRF; permisos por rol en la API; errores sin detalles internos (RQNF-016); fotografías guardadas en la base y entregadas solo por la API con los permisos de la orden; respaldos verificados. | `RQNF-003-MatrizPermisos.md`, `RQNF-016-ManejoErrores.md`, `PermissionMatrixTests.cs` | Cumple |
| 8 | Confidencialidad de quien trata los datos (art. 11) | Cada rol ve solo lo que necesita (sección 3). Los datos de demostración y pruebas son ficticios. | Sección 3, `Codigo BD/Pruebas` | Cumple. CADISA debe incluir la cláusula de confidencialidad en los contratos del personal |
| 9 | Transferencia a terceros solo con consentimiento (art. 14) | El sistema no envía datos a terceros. El correo SMTP solo se usa para activar cuentas y recuperar contraseñas de usuarios internos. | `SmtpEmailService.cs` | Cumple |
| 10 | Inscripción de la base de datos ante la PRODHAB (art. 21) | La base es de uso interno; no se distribuye ni se comercializa. | — | **Pendiente**: CADISA confirma con su asesor que no requiere inscripción |
| 11 | Datos de prueba | Las pruebas usan bases desechables con datos ficticios; nunca la base real. | `GOBERNANZA`, scripts de `Codigo BD/Pruebas` | Cumple |

## 3. Accesos por rol

Se aplican en la API (políticas de `CadisaPolicies.cs`), no solo ocultando opciones en la pantalla. La matriz automática `PermissionMatrixTests.cs` comprueba que cada ruta rechaza a los roles sin permiso.

| Información | Administrador | Operaciones | Técnico | Facturación | Gerente |
|---|:-:|:-:|:-:|:-:|:-:|
| Clientes: expediente y contacto | Ver y editar | Ver | Solo el contacto de sus órdenes | — | — |
| Órdenes | Todas | Todas | Solo las asignadas a él | — | — |
| Observaciones y fotografías | — | — | Solo de sus órdenes | — | — |
| Facturas, pagos y estados de cuenta | Todo | — | — | Todo | — |
| Empleados | Ver | Ver | — | — | — |
| Usuarios y roles | Todo | — | — | — | — |
| Bitácora y estado del sistema | Ver | — | — | — | — |

El rol Gerente accede exclusivamente al módulo de **Reportes** (`/reportes`, política `ReportsManagement`), donde consulta indicadores agregados y desgloses operativos/financieros con el nombre del cliente, sin acceso a expedientes completos, contacto personal, teléfonos, correos ni administración de usuarios.

Hoy las observaciones y fotografías solo las consulta el técnico de la orden (rutas con la política `TechnicianOnly`). Si Operaciones necesita revisarlas, debe agregarse una ruta de lectura con su política; queda como pendiente.

## 4. Atención de solicitudes del titular

Aplica a clientes, empleados y usuarios que pidan **acceder** a sus datos, **rectificarlos**, **suprimirlos** o **retirar su consentimiento**.

| Paso | Qué hacer | Quién |
|---|---|---|
| 1. Recibir | Por el correo oficial de CADISA o en persona. Anotar la fecha de recibido. | Cualquier colaborador |
| 2. Verificar identidad | Pedir la cédula del titular o, si es una empresa, la de su representante. No entregar datos por teléfono. | Administrador |
| 3. Registrar | Anotar la solicitud en el registro de la sección 4.1. | Administrador |
| 4. Resolver | **Acceso**: entregar el expediente del cliente (o el PDF de sus órdenes) y sus facturas. **Rectificación**: Clientes → Actualizar (RM-02-02). **Supresión**: ver 4.2. **Retiro del consentimiento**: inactivar al cliente; no se le vuelven a asignar órdenes. | Administrador |
| 5. Responder | Por escrito, dentro del plazo legal. La ley fija **cinco días hábiles** desde que se recibe la solicitud; si falta información, pedirla de inmediato. | Administrador |

### 4.1 Registro de solicitudes

Se lleva fuera del sistema (hoja controlada por el Administrador) con: fecha de recibido, titular, tipo de solicitud, cómo se verificó la identidad, acción realizada, fecha de respuesta y responsable. Es la evidencia de cumplimiento ante la PRODHAB.

### 4.2 Supresión

1. Si el cliente tiene facturas, esos datos se conservan mientras dure la obligación legal de guardarlos (contable y tributaria). Se informa al titular.
2. Se inactiva al cliente (Clientes → estado Inactivo): deja de aparecer para nuevas órdenes.
3. Cuando ya no exista obligación de conservar, el Administrador anonimiza sus datos personales en la base (nombre, apellidos, teléfono, correo y dirección exacta) con un respaldo previo y lo anota en el registro.

Pendiente: una función de anonimización en el sistema que haga el paso 3 sin SQL manual.

## 5. Conservación

| Datos | Plazo propuesto | Motivo |
|---|---|---|
| Clientes activos | Mientras exista la relación comercial | Prestar el servicio |
| Clientes inactivos sin facturas | 12 meses después de la última orden, luego anonimizar | Ya no son necesarios |
| Órdenes, observaciones y fotografías | 5 años | Respaldo del trabajo ante reclamos |
| Facturas y pagos | El plazo de la normativa contable y tributaria vigente | Obligación legal |
| Bitácora de seguridad | 12 meses | Auditoría |
| Respaldos | 30 días (diarios) y 12 meses (mensuales) | `RQNF-010-RespaldosBaseDatos.md` |

La ley no permite conservar datos que puedan afectar al titular más de diez años después de terminado el propósito del tratamiento. Los plazos de esta tabla son una propuesta del equipo y CADISA debe aprobarlos.

## 6. Aviso de privacidad (propuesta)

> **Aviso de privacidad de CADISA.** CADISA guarda su nombre, identificación, teléfono, correo y dirección para coordinar y documentar los servicios de limpieza que usted contrata, y para facturarlos. Solo el personal autorizado de CADISA tiene acceso a esta información y no se comparte con terceros. Usted puede consultar, corregir o pedir la eliminación de sus datos escribiendo a [correo oficial de CADISA]; responderemos en un máximo de cinco días hábiles. Los datos de facturación se conservan el tiempo que exige la ley. Responsable: CADISA, [dirección].

Se propone leerlo o entregarlo al registrar a un cliente y, cuando el sistema tenga el campo, marcar la casilla de aceptación con la fecha.

## 7. Pendientes para CADISA y el equipo

1. Aprobar el aviso de privacidad y los plazos de conservación.
2. Agregar al registro de clientes la aceptación del aviso con su fecha (punto 1 de la lista).
3. Función de anonimización de clientes (punto 6).
4. Confirmar con un asesor que la base no requiere inscripción ante la PRODHAB (punto 10).
5. Cláusula de confidencialidad en los contratos del personal (punto 8).
6. Decidir si Operaciones y el Administrador deben ver las observaciones y fotografías de las órdenes.
