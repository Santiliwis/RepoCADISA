# RQNF-008 — Matriz de compatibilidad

Requisito: la aplicación debe funcionar en las versiones vigentes de Chrome y Edge y en navegadores móviles modernos de Android e iOS.
Criterio: matriz de pruebas de las vistas críticas en escritorio y móvil.

Leyenda: ✅ aprobado · ⚠️ aprobado con observación · ❌ falla · ⏳ pendiente.

## Matriz

| Vista crítica | Ruta | Chromium escritorio 1366 px | Chromium 768 px | Chromium 375 px | Edge escritorio | Chrome Android | Safari iOS |
|---|---|:-:|:-:|:-:|:-:|:-:|:-:|
| Iniciar sesión | `/iniciar-sesion` | ⏳ | ⏳ | ✅ | ⏳ | ⏳ | ⏳ |
| Olvidé contraseña | `/olvide-contrasena` | ⏳ | ⏳ | ✅ | ⏳ | ⏳ | ⏳ |
| Restablecer contraseña | `/restablecer-contrasena` | ⏳ | ⏳ | ✅ | ⏳ | ⏳ | ⏳ |
| Activar cuenta | `/activar-cuenta` | ⏳ | ⏳ | ✅ | ⏳ | ⏳ | ⏳ |
| Inicio | `/` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Usuarios (crear, rol) | `/usuarios` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Clientes (registrar, buscar, actualizar) | `/clientes` | ✅ | ✅ | ✅ (1) | ⏳ | ⏳ | ⏳ |
| Servicios (listado, registrar, actualizar) | `/servicios` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Mi cuenta | `/mi-cuenta` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Cambiar contraseña | `/usuarios/cambiar-contraseña` | ✅ | ⏳ | ✅ | ⏳ | ⏳ | ⏳ |
| Estado del sistema | `/estado` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Órdenes: listado y filtros | `/ordenes` | ✅ | ✅ | ✅ (4) | ⏳ | ⏳ | ⏳ |
| Órdenes: detalle, imprimir y exportar | `/ordenes` (Ver detalle) | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Órdenes: asignar o reasignar técnico | `/ordenes` (Asignar técnico) | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Órdenes: crear | `/ordenes` (Crear orden) | ✅ | ✅ | ✅ (5) | ⏳ | ⏳ | ⏳ |
| Órdenes: modificar o reprogramar | `/ordenes` (Modificar) | ✅ | ✅ | ✅ (5) | ⏳ | ⏳ | ⏳ |
| Vista de impresión | `/ordenes/{id}/imprimir` | ✅ | ✅ | ✅ (6) | ⏳ | ⏳ | ⏳ |
| Agenda: disponibilidad y especialidades | `/agenda` | ✅ | ✅ | ⚠️ (7) | ⏳ | ⏳ | ⏳ |
| Agenda: calendario semanal de técnicos | `/agenda` | ✅ | ✅ | ✅ (8) | ⏳ | ⏳ | ⏳ |
| Facturación: facturas y estado de cuenta | `/facturacion` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Empleados | `/empleados` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |

Los números entre paréntesis remiten a una falla corregida (tablas de fallas) o a una observación abierta (sección «Observaciones abiertas»). Cada número se usa una sola vez.

## Método

- Navegador: Chromium 152 (navegador integrado de desarrollo) con emulación de viewport 1366×768, 768×1024 y 375×812, sesión de Administrador sobre `CADISADB` local.
- Por vista se midió: desbordamiento horizontal de la página (`scrollWidth` contra ancho visible), elementos fuera de pantalla que no estén dentro de un contenedor con desplazamiento propio, altura de botones y campos, y tamaño de letra de los campos.
- La emulación de Chromium no sustituye a Safari iOS ni a un teléfono Android real; esas columnas siguen pendientes.

## Fallas encontradas y corregidas (4 de octubre de 2026)

| # | Falla | Vistas | Corrección en `styles.css` |
|---|---|---|---|
| 1 | Relleno doble: las páginas repiten `.content` dentro del layout. A 375 px la tabla de clientes quedaba en 263 px útiles. | Clientes, Servicios, Mi cuenta, Cambiar contraseña | `.content .content { padding: 0; }`. Ahora quedan 339 px útiles. |
| 2 | Campos con letra de 14 px. Safari iOS amplía la página al enfocarlos. | Usuarios, Clientes, Servicios, Cambiar contraseña | Debajo de 620 px, los campos dentro de `.app-shell` y `.auth-page` usan 16 px. El escritorio conserva 14 px. |
| 3 | Botón «Salir» de 23 px de alto, por debajo del mínimo táctil. | Todas las vistas autenticadas | Debajo de 620 px, `min-height: 44px`. |

Después de corregir: 0 vistas con desbordamiento horizontal a 375, 768 y 1366 px. Lint sin problemas, 19/19 pruebas de frontend y build correcto.

## Órdenes, impresión y agenda (21 de octubre de 2026)

Mismo método. Sesión de Administrador sobre la base desechable `CADISADB_RQNF005`, con 6 000 órdenes y 40 técnicos ficticios (ver RQNF-005), para revisar el diseño con volumen real.

| # | Falla | Vista | Corrección |
|---|---|---|---|
| 4 | Los botones de cada fila (Ver detalle, Asignar, Modificar) y la paginación medían 36 y 37 px. | Órdenes: listado | `styles.css`: en pantallas táctiles o de 900 px o menos miden 44 px. |
| 5 | La página se desbordaba a 375 px: la columna del formulario usaba `1fr` y crecía hasta 412 px por su contenido más ancho. | Órdenes: crear y modificar | `styles.css`: `.client-form` y `.password-layout` usan `minmax(0, 1fr)` en móvil. Se comprobó que Clientes, Servicios, Mi cuenta y Cambiar contraseña siguen sin desbordarse. |
| 6 | La tabla de servicios medía 486 px a 375 px y desbordaba la página; los botones Imprimir y Cerrar medían 37 px. | Vista de impresión | `orden-impresion.css`: solo en pantalla, a 620 px o menos, la tabla se desplaza dentro de su propio espacio y los botones miden 44 px. La impresión en papel no cambia. |

Después de corregir: 0 vistas con desbordamiento horizontal a 375, 768 y 1366 px. Los demás controles miden 43 px, igual que en el resto del sistema, y los campos usan 16 px a 375 px.

## Listados estandarizados, calendario y facturación (28 de octubre de 2026)

Mismo método, con 1440×900 además de 1366×768. Sesión de Administrador sobre la base desechable `CADISADB_UI_PRUEBA`, copia de `CADISADB`.

Cambios revisados, pedidos por la profesora en la demostración:

- Órdenes, Servicios y Facturación usan la misma barra de filtros (`BarraFiltros.tsx`): una sola fila en escritorio, una columna en celular, Enter para buscar y el mismo orden de botones (Limpiar, Buscar).
- Servicios tiene una pestaña «Listado» con la misma tabla y las mismas tarjetas móviles que Órdenes.
- La Agenda muestra la consulta de disponibilidad y el calendario semanal en dos columnas. Debajo de 1240 px quedan una debajo de la otra.

Resultados:

- 0 vistas con desbordamiento horizontal de la página a 375, 768, 1366 y 1440 px en Órdenes, Servicios, Agenda y Facturación.
- A 375 px los botones de la barra de filtros y de las filas miden 44 px, y los campos usan letra de 16 px.

| # | Falla | Vista | Corrección |
|---|---|---|---|
| 8 | A 1440 px la semana del calendario medía más que su columna, y la etiqueta de estado «Reprogramada» se salía de la tarjeta. | Agenda: calendario | `agenda.css`: la columna del calendario ocupa el doble que la de consulta, los días tienen 84 px como mínimo y la etiqueta se recorta con puntos suspensivos. A 620 px o menos, cada día ocupa una fila. |

## Secciones estandarizadas (28 de octubre de 2026, segunda revisión)

Clientes, Usuarios, Facturación, Empleados, Agenda, Estado del sistema y la búsqueda de Modificar orden se alinearon con Órdenes y Servicios. Todas usan:

- el encabezado común (`PageHeading`);
- la barra de filtros (`BarraFiltros`);
- la misma tabla (`data-list-table`), que en celular pasa a tarjetas;
- la misma paginación (`Paginacion`) y los mismos colores de estado (`claseEstado`).

Usuarios y Facturación quedaron con pestañas, como Clientes y Servicios.

Medición en Chromium a 375 y 1440 px: ninguna sección se desborda. Barra, tabla y título empiezan en el mismo borde (18 px a 375 px). Se quitó un relleno extra de 20 px que tenían los listados en celular.

## Pruebas en dispositivos reales (4 de octubre de 2026)

- iPhone 16 con Chrome para iOS, que usa el motor WebKit, como Safari. La app abrió por la red local e inició sesión; lo declaró Sebastián. El video entregado solo grabó el Centro de control de iOS, así que no sirve como evidencia por vista.
- Edge de escritorio: Sebastián declaró que funciona. Falta registrar el detalle por vista.
- Estas pruebas se hicieron **antes** del rediseño de interfaz del mismo día.
- **Después del rediseño**, Sebastián repitió el recorrido en el iPhone 16 (Chrome para iOS) y en Edge de escritorio, y declaró que todo funciona, incluidos el menú tipo cajón y la barra lateral contraíble.
- Safari para iOS no se probó por separado; Chrome para iOS usa el mismo motor WebKit.

## Rediseño de interfaz (4 de octubre de 2026)

- Barra lateral contraíble en escritorio. Queda como franja de iconos de 76 px y la preferencia se guarda en el navegador.
- Por debajo de 900 px la barra lateral es un cajón con fondo oscurecido. Se cierra con ✕, con Escape, al tocar fuera o al elegir una opción. Esto reemplaza al menú horizontal que cortaba «Mi cuenta», así que la observación 2 quedó resuelta.
- Barra superior con botón de menú, título de la página, iniciales, nombre y rol del usuario, y botón «Salir» con icono. En móvil se reduce al icono, de 44 px.
- Logo con fondo transparente, sin cambio de tono sobre el fondo de la interfaz, e isotipo de la hoja para la barra contraída.
- Botón para mostrar u ocultar la contraseña en iniciar sesión, activar cuenta, restablecer y cambiar contraseña.
- Medición en Chromium: 0 vistas con desbordamiento horizontal a 375, 768 y 1440 px.

## Observaciones abiertas

1. Resuelta el 28 de octubre: los resultados de búsqueda de clientes usan ahora el listado común y, en celular, se muestran como tarjetas. Ya no hay que deslizar de lado.
2. Resuelta con el rediseño: el menú móvil ahora es un cajón lateral.
3. Los enlaces de texto («¿Olvidó su contraseña?», «Volver a iniciar sesión») miden 15 a 19 px de alto. Son enlaces dentro de texto y quedan exentos del tamaño mínimo táctil, pero conviene vigilarlos.
4. Resuelta (21 de octubre): a 620 px o menos, cada orden se muestra como tarjeta (número y estado arriba, datos con etiqueta y acciones de 44 px abajo). Ya no hay que deslizar de lado.
7. La tabla de disponibilidad de la agenda mide 372 px y se desplaza dentro de su contenedor (339 px) a 375 px. Es una diferencia pequeña y no rompe la página.

## Pendiente para cerrar RQNF-008

- Edge de escritorio: repetir el recorrido de la matriz.
- Chrome Android real: `npm.cmd run dev -- --host` en una red de confianza y abrir `http://IP-de-la-computadora:5173` en el teléfono. En Development las cookies `cadisa-session` y `cadisa-csrf` no exigen `Secure`, así que la sesión funciona por HTTP en la red local. En producción sí lo exigen; esa configuración no se cambia. El teléfono solo habla con Vite, y Vite reenvía `/api` a la API local.
- Safari iOS real: requiere un iPhone del equipo; si no hay, queda declarado como pendiente.
