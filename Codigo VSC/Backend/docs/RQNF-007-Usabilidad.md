# RQNF-007 — Usabilidad para usuarios nuevos

Requisito: un usuario nuevo debe completar las tareas básicas de su rol después de una capacitación de máximo una hora.
Criterio: prueba guiada en la que **al menos 90 % de las tareas básicas** se completan sin ayuda adicional.

Estado al 4 de octubre de 2026: **prueba guiada ejecutada; Sebastián declaró resultado satisfactorio** (ver sección 5). Falta anotar el detalle por participante.

## 1. Tareas básicas por rol (alcance Sprint 2)

| Id | Rol | Tarea | Éxito cuando… |
|---|---|---|---|
| T1 | Todos | Activar la cuenta con el código recibido | Entra al sistema con su nueva contraseña |
| T2 | Todos | Cambiar la contraseña | Ve el mensaje de cambio exitoso |
| T3 | Todos | Cerrar sesión | Vuelve a la pantalla de inicio de sesión |
| O1 | Operaciones | Buscar un cliente por cédula | Ve el cliente con «Coincidencia exacta» |
| O2 | Operaciones | Buscar clientes por parte del nombre | Encuentra al cliente indicado en los resultados |
| O3 | Operaciones | Registrar un cliente persona física | Ve el mensaje de registro exitoso |
| O4 | Operaciones | Cambiar el teléfono de un cliente | El expediente muestra el teléfono nuevo |
| O5 | Operaciones | Registrar un servicio | Ve el mensaje de registro exitoso |
| A1 | Administrador | Crear una cuenta de Operaciones y copiar su código | El código queda copiado |
| A2 | Administrador | Cambiar el rol de una cuenta activa | Ve «Rol actualizado» |
| A3 | Administrador | Generar un código nuevo para una cuenta pendiente | Aparece un código nuevo |

- Fuera de alcance: los roles Técnico, Gerente y Facturación todavía no tienen módulos.
- «Olvidé mi contraseña» depende de que el servidor de correo esté configurado. Si en la prueba no lo está, la tarea no se evalúa y se declara así.

## 2. Revisión heurística (4 de octubre de 2026)

Se revisaron los textos, mensajes y flujos de las pantallas existentes con las heurísticas de Nielsen.

| # | Hallazgo | Heurística | Estado |
|---|---|---|---|
| 1 | Mi cuenta trataba al usuario de «tú»; el resto del sistema usa «usted» | Consistencia | **Corregido** en `Usuario.tsx` (solo textos) |
| 2 | Cambiar el rol se guardaba sin ningún aviso; el administrador no sabía si se aplicó | Visibilidad del estado | **Corregido**: mensaje «Rol actualizado: … ahora tiene el rol …» junto a la tabla |
| 3 | El código de activación se muestra una sola vez y había que seleccionarlo a mano | Prevención de errores | **Corregido**: botón **Copiar código**. Por HTTP en la red local el navegador puede bloquear el portapapeles; en ese caso aparece un mensaje para copiarlo a mano |
| 4 | Menú móvil cortado, campos pequeños, sin opción para ver la contraseña | Flexibilidad y control | **Corregido** antes, en el rediseño de RQNF-008 |
| 5 | Al registrar un cliente, el mensaje muestra «Cliente ID: n», un dato interno sin significado para el usuario | Lenguaje del usuario | Pendiente: propuesta a Roberto (RM-02-01) |
| 6 | Se puede buscar con una sola letra: miles de resultados y la consulta más lenta | Prevención de errores | Pendiente: propuesta a Roberto (RM-02-03), mínimo 3 caracteres para nombres |
| 7 | Los errores al cambiar el rol aparecen arriba, en «Nueva cuenta», lejos de la tabla | Visibilidad | Pendiente menor |
| 8 | Puntos suspensivos mezclados: «Registrando...» y «Ingresando…» | Consistencia (estética) | Pendiente menor |

Pruebas: `npm.cmd test -- --run` 22/22, incluida una prueba nueva del aviso de cambio de rol; `npm.cmd run lint` sin problemas; `npm.cmd run build` correcto.

## 3. Protocolo de la prueba guiada

**Participantes:** al menos 3 personas que no hayan usado SGO-CADISA, por ejemplo compañeros de otro curso o familiares. Se identifican como P1, P2, P3…; no se registran nombres ni datos personales.

**Preparación** (la hace un integrante del equipo antes de la sesión):
1. Usar una base desechable con datos ficticios, por ejemplo `CADISADB_RQNF005`, nunca la principal.
2. Crear por participante una cuenta de Operaciones y otra de Administrador, y anotar los códigos de activación.
3. Preparar una tarjeta por tarea con los datos ficticios necesarios: cédula a buscar, cliente a registrar, servicio a registrar.
4. Abrir el sistema en una computadora. Opcionalmente, repetir O1 y O3 en un celular para RQNF-008.

**Sesión** (por participante):
1. Capacitación con `RQNF-007-GuiaCapacitacion.md`: **60 minutos como máximo**, cronometrados.
2. Pausa breve. Después, el participante realiza las tareas de la sección 1 en orden y sin la guía.
3. El observador **no ayuda**. Si el participante se bloquea más de 3 minutos o pide ayuda, se le da una pista mínima y la tarea se marca «Con ayuda».
4. Por cada tarea se anota el resultado, el tiempo y lo que causó dudas.

**Escala por tarea:**
- **S**: completada sin ayuda.
- **A**: completada con ayuda.
- **N**: no completada.

**Cálculo:** % de éxito = tareas S ÷ tareas intentadas × 100. **Meta: ≥ 90 %** sumando todos los participantes.

## 4. Hoja de observación (copiar una por participante)

Participante: ___ Fecha: ___ Duración de la capacitación: ___ min Dispositivo y navegador: ___

| Tarea | Resultado (S/A/N) | Tiempo | Observaciones |
|---|---|---|---|
| T1 Activar cuenta | | | |
| T2 Cambiar contraseña | | | |
| T3 Cerrar sesión | | | |
| O1 Buscar por cédula | | | |
| O2 Buscar por nombre | | | |
| O3 Registrar cliente | | | |
| O4 Cambiar teléfono | | | |
| O5 Registrar servicio | | | |
| A1 Crear cuenta y copiar código | | | |
| A2 Cambiar rol | | | |
| A3 Código nuevo | | | |

## 5. Resultados

**4 de octubre de 2026:** Sebastián ejecutó la prueba guiada y declaró que los participantes pudieron completar las tareas básicas. Para que la evidencia quede completa, hay que llenar la tabla con las hojas de observación (S/A/N por tarea) y adjuntarlas fuera del repositorio.

| Participante | Tareas intentadas | S | A | N | % sin ayuda |
|---|---:|---:|---:|---:|---:|
| P1 | | | | | |
| P2 | | | | | |
| P3 | | | | | |
| **Total** | | | | | **≥ 90 % para cumplir** |

Problemas encontrados y corrección aplicada: _pendiente._
