# HU — Protección de datos personales

## Requerimiento

El tratamiento de datos personales debe ajustarse a la Ley costarricense
N.° 8968 y limitarse a la gestión de clientes, órdenes y agenda, comunicación
del servicio y facturación. No se deben reutilizar los datos para mercadeo,
perfilamiento u otros fines incompatibles.

## Criterios de aceptación y evidencia

| Criterio | Evidencia verificable | Estado |
|---|---|---|
| Lista de verificación legal y operativa disponible | Lista de esta HU y fuentes oficiales al final | Documentado; requiere validación del responsable antes de producción |
| Acceso a datos de clientes limitado por rol | Crear/actualizar: Administrador. Buscar/consultar: Administrador y Operaciones. Los demás roles y usuarios anónimos deben ser rechazados | Implementado; `PermissionMatrixTests` |
| Procedimiento para solicitudes del titular definido | Procedimiento de recepción, verificación, trámite, respuesta y registro en esta HU | Documentado; la persona responsable debe designarse |
| Uso limitado a los propósitos autorizados | El personal debe usar la información solo para la gestión del servicio y obligaciones relacionadas | Control operativo documentado; no se afirma que la aplicación impida por sí sola todo uso secundario |

## Lista de verificación

La persona responsable debe revisar y conservar evidencia de cada punto. Un
control documentado no equivale por sí mismo a una verificación de la operación
real de la organización.

| Control | Verificación requerida | Estado |
|---|---|---|
| Finalidad determinada y explícita | Confirmar que cada dato solicitado sea necesario para registrar al cliente, coordinar/prestar el servicio, comunicarse sobre este o facturar | Alcance definido en esta HU; revisar formularios y reportes antes de producción |
| Adecuación y calidad | Confirmar que los datos sean pertinentes, exactos y actualizables, y corregir los que estén incompletos o desactualizados | Procedimiento de rectificación definido abajo; falta revisión operativa periódica |
| Información al titular | Informar identidad y contacto del responsable, finalidad, destinatarios, obligatoriedad o carácter facultativo de cada dato y consecuencias de proporcionarlo o no, antes de recopilarlo | Pendiente: verificar que el aviso se presente en los formularios y registrar su versión |
| Consentimiento o fundamento aplicable | Documentar el consentimiento informado cuando sea requerido o la excepción/base legal aplicable. No asumir que una aceptación genérica cubre cualquier uso | Pendiente de validación jurídica y evidencia en el proceso de registro |
| Acceso por rol y confidencialidad | Revisar cuentas, roles y necesidad de acceso; retirar permisos al cambiar funciones. No compartir credenciales ni exportaciones con personas no autorizadas | Implementado parcialmente: políticas de endpoints y matriz automatizada; revisar cuentas reales y capacitación |
| Seguridad | Mantener controles de autenticación, protección de sesión y manejo de errores; reportar accesos o divulgaciones no autorizados según el procedimiento interno | Revisar configuración de producción y evidencias operativas antes del despliegue |
| Conservación y eliminación | Definir plazos por categoría y fundamento, aplicar eliminación o anonimización cuando corresponda y conservar bloqueados los datos que deban mantenerse por obligación legal | Pendiente: requiere aprobación de plazos y tratamiento de registros contables/órdenes |
| Encargados y transferencias | Inventariar proveedores que reciban datos, verificar contratos, medidas de seguridad y transferencias internacionales aplicables | Pendiente. Verificar especialmente que el buzón indicado para solicitudes sea institucional, esté bajo control de CADISA y sea adecuado para recibir datos personales |
| Atención de derechos | Recibir, registrar, verificar identidad, tramitar y responder solicitudes dentro del plazo aplicable, sin revelar datos de terceros | Procedimiento definido abajo; requiere asignación nominal del responsable y prueba de operación |

## Acceso a datos de clientes por rol

La matriz de autorización implementada es:

| Operación | Administrador | Operaciones | Técnico | Gerente | Facturación | Anónimo |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| Registrar cliente | Sí | No | No | No | No | No |
| Modificar cliente | Sí | No | No | No | No | No |
| Buscar o consultar expediente | Sí | Sí | No | No | No | No |

La autorización debe aplicarse en el servidor; ocultar opciones en la interfaz
no sustituye la política del endpoint. La evidencia automatizada está en
[`PermissionMatrixTests.cs`](../../Codigo%20VSC/Backend/SGO.CADISA.Api.Tests/PermissionMatrixTests.cs);
las políticas de consulta y modificación están en
[`ClientesEndpoints.cs`](../../Codigo%20VSC/Backend/SGO.CADISA.Api/ClientesEndpoints.cs).

## Procedimiento para solicitudes del titular

### Canal publicado

El titular puede enviar su solicitud a **admin.cadisa@gmail.com**. La atiende
el rol **Administrador**, que debe asignar internamente a una persona
responsable y suplente. Antes de publicar el canal, CADISA debe verificar que
el buzón esté bajo control institucional, que tenga acceso restringido y
autenticación multifactor, y que su uso y almacenamiento sean aceptables para
los datos recibidos. No se deben solicitar ni enviar copias de documentos de
identidad por correo ordinario salvo que exista un mecanismo seguro aprobado y
sean estrictamente necesarias para verificar identidad.

### Pasos

1. **Recibir y acusar recibo.** Registrar fecha y hora de recepción y enviar
   acuse con la fecha. Abrir un registro interno con identificador de caso,
   tipo de derecho, estado, fechas, responsable y acciones; guardar allí solo
   los datos necesarios y limitar su acceso al Administrador asignado.
2. **Verificar identidad y representación.** Usar información ya disponible y
   un medio proporcional. Si no basta, solicitar una sola vez la información
   indispensable por un canal seguro; no revelar datos del expediente durante
   la verificación.
3. **Clasificar el derecho.** Determinar si solicita acceso/informe,
   rectificación, actualización, eliminación/supresión o retiro del
   consentimiento cuando corresponda. Aclarar el alcance solo si es necesario.
4. **Buscar y evaluar.** Localizar los datos del solicitante en los sistemas
   pertinentes. Revisar exactitud, finalidad y restricciones de conservación.
   No incluir información de terceros. Si una obligación legal exige conservar
   ciertos datos, documentar el fundamento y explicar al titular el alcance de
   lo que sí puede corregirse, suprimirse o bloquearse; escalar dudas al asesor
   jurídico.
5. **Resolver y responder.** Ejecutar la acción autorizada o explicar de forma
   clara y motivada cualquier limitación. Responder dentro de **cinco días
   hábiles**, contados desde el día siguiente a la recepción, conforme al
   artículo 18 del Reglamento a la Ley N.° 8968. Si falta información, requerir
   la información necesaria una sola vez dentro de los cinco días hábiles
   siguientes a la recepción; el plazo se interrumpe en los términos del
   artículo 19 del Reglamento.
6. **Cerrar y conservar evidencia.** Registrar fechas, verificación realizada,
   sistemas consultados, decisión, cambios efectuados, motivo de cualquier
   rechazo o limitación y fecha/medio de respuesta. Conservar el registro de
   forma restringida según el plazo que apruebe CADISA; no copiar documentos
   de identidad ni el expediente completo al registro.
7. **Escalar.** Si no se puede resolver dentro del plazo, existe una posible
   divulgación no autorizada o hay duda sobre una excepción, informar de
   inmediato al responsable designado y al asesor jurídico. Informar al titular
   sobre las vías de reclamación disponibles ante la PRODHAB cuando proceda.

### Registro mínimo del caso

Identificador; fecha de recepción y acuse; derecho solicitado; método y
resultado de verificación (sin guardar documentos innecesarios); fecha límite;
responsable; sistemas revisados; decisión y fundamento; fecha y canal de
respuesta; fecha de cierre.

## Validación de salida a producción

No declarar cumplimiento legal total ni habilitar el canal como definitivo
hasta que CADISA:

1. Designe una persona responsable y suplente para el rol Administrador.
2. Verifique que el buzón de recepción sea institucional y tenga los controles
   de acceso y seguridad descritos.
3. Apruebe el aviso de privacidad, la base jurídica por finalidad y los plazos
   de conservación/eliminación con asesoría competente.
4. Compruebe en los formularios qué datos son obligatorios y que el aviso se
   presente antes de recopilarlos.
5. Ejecute un caso de prueba de solicitud de titular y archive evidencia del
   acuse, cómputo del plazo, resolución y respuesta.

## Fuentes normativas

- [Ley N.° 8968 — texto publicado por el Tribunal Supremo de Elecciones](https://tse.go.cr/infoconsuladostse/Normativa/Ley%208968%20Ley%20de%20protecci%C3%B3n%20de%20la%20persona%20frente%20al%20tratamiento%20de%20sus%20datos%20personales..pdf), en particular artículos 5, 6, 7, 10, 11 y 14.
- [Decreto Ejecutivo N.° 37554-JP — Reglamento a la Ley N.° 8968](https://formatos.inamu.go.cr/SIDOC/DOCS/decreto_37554jp.pdf), en particular artículos 18 y 19 sobre el trámite de solicitudes.

Este documento define controles de ingeniería y un procedimiento interno; no
sustituye la revisión de un profesional del derecho ni acredita por sí solo el
cumplimiento de las prácticas reales de CADISA.
