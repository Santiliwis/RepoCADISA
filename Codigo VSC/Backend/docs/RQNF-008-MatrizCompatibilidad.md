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
| Clientes (registrar, buscar, actualizar) | `/clientes` | ✅ | ✅ | ⚠️ (1) | ⏳ | ⏳ | ⏳ |
| Servicios (registrar) | `/servicios` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Mi cuenta | `/mi-cuenta` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |
| Cambiar contraseña | `/usuarios/cambiar-contraseña` | ✅ | ⏳ | ✅ | ⏳ | ⏳ | ⏳ |
| Estado del sistema | `/estado` | ✅ | ✅ | ✅ | ⏳ | ⏳ | ⏳ |

Las órdenes de servicio (RM-04-xx) y la agenda (RM-05-xx) se agregan a la matriz cuando existan.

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

1. Los resultados de búsqueda de clientes usan una tabla de 850 px de ancho mínimo. En 375 px se desplaza dentro de su propio contenedor sin romper la página, pero obliga a deslizar de lado. Una vista en tarjetas para móvil mejoraría el uso; queda a decisión de Roberto, autor del componente.
2. Resuelta con el rediseño: el menú móvil ahora es un cajón lateral.
3. Los enlaces de texto («¿Olvidó su contraseña?», «Volver a iniciar sesión») miden 15 a 19 px de alto. Son enlaces dentro de texto y quedan exentos del tamaño mínimo táctil, pero conviene vigilarlos.

## Pendiente para cerrar RQNF-008

- Edge de escritorio: repetir el recorrido de la matriz.
- Chrome Android real: `npm.cmd run dev -- --host` en una red de confianza y abrir `http://IP-de-la-computadora:5173` en el teléfono. En Development las cookies `cadisa-session` y `cadisa-csrf` no exigen `Secure`, así que la sesión funciona por HTTP en la red local. En producción sí lo exigen; esa configuración no se cambia. El teléfono solo habla con Vite, y Vite reenvía `/api` a la API local.
- Safari iOS real: requiere un iPhone del equipo; si no hay, queda declarado como pendiente.
