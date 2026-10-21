# Consulta y modificación de órdenes de servicio

Esta guía describe los contratos y la implementación disponible para dos historias de usuario:

1. **Consultar órdenes**: listado paginado, detalle y acceso limitado por rol.
2. **RM-04-02 — Modificar orden de servicio**: editar órdenes abiertas y registrar reprogramaciones.

El backend expone estos flujos por capas. No se debe confiar en las validaciones del navegador para proteger los datos: el API repite las reglas y verifica los permisos.

## 0. Punto de partida del repositorio

Al comenzar, revisa estos archivos:

- `Codigo VSC/Backend/SGO.CADISA.Api/OrdenesEndpoints.cs`: contiene los endpoints de listado, detalle, búsqueda, creación y actualización.
- `Codigo VSC/Backend/SGO.CADISA.Api/Program.cs`: registra los servicios de lógica de negocio y mapea los endpoints.
- `Codigo VSC/Backend/SGO.CADISA.Api/Authorization/CadisaPolicies.cs`: define las políticas de lectura y gestión de órdenes.
- `Codigo VSC/Backend/Logicas/Soporte/Objetos/OrdenesServicioTodo/OrdenCompleta.cs` y `CrearOrdenServicio.cs`: modelos actuales del dominio/contratos.
- `Codigo VSC/Backend/SGO.CADISA.Infrastructure/Persistence/CadisaDbContext.cs`: mapeo EF Core.
- `Codigo VSC/Backend/SGO.CADISA.Infrastructure/Persistence/AccesoDatos/OrdenServicioTodoAD/CrearOrdenServicioAD.cs`: acceso a datos para crear una orden.
- `Codigo VSC/FrontEnd/src/api/ordenesApi.ts`: contratos y llamadas HTTP que consume la interfaz.
- `Codigo VSC/FrontEnd/src/components/ListadoOrdenesPanel.tsx`: listado, filtro, paginación y detalle.
- `Codigo VSC/FrontEnd/src/components/ModificarOrdenPanel.tsx`: formulario de edición y reprogramación.
- `Codigo VSC/FrontEnd/src/pages/OrdenesPage.tsx` y `src/routes.tsx`: integración y acceso de roles en el frontend.

El listado está paginado y permite filtrar por número de orden, cliente, fecha y estado. El detalle y el formulario de edición están conectados a sus endpoints correspondientes.

## 1. Preparar y verificar la base de datos

### Secuencia para una base nueva

Ejecuta en SSMS, en este orden. Si usas `sqlcmd`, agrega siempre `-f 65001` (ver la sección 2 de `GUIA_INICIO.md`); sin esa opción las tildes se guardan mal.

1. `Codigo BD/Tablas`
2. `Codigo BD/RM-02-01_Clientes.sql`
3. `Codigo BD/Sprint1Seguridad.sql`
4. `Codigo BD/Sprint2RecuperacionContrasena.sql`
5. `Codigo BD/RegistrarServicios.sql`
6. `Codigo BD/OrdenesServicio.sql`
7. `Codigo BD/ActualizarServicios.sql`
8. `Codigo BD/RM-04-02_HistorialOrdenEstado.sql`
9. `Codigo BD/HistorialTecnicoOrden.sql`
10. `Codigo BD/RM-04-03_EspecialidadesTecnicos.sql`
11. `Codigo BD/EstadosEmpleados.sql`
12. `Codigo BD/RQNF005_IndicesBusquedaClientes.sql`, opcional, para optimizar búsquedas de clientes.
13. `Codigo BD/Pruebas/Demo_5Clientes_5Tecnicos_5Ordenes.sql`, si necesitas datos ficticios locales.

`Codigo BD/RepararTildes.sql` es opcional y solo se usa si distritos o estados muestran textos como `EscazÃº`. `Codigo BD/CorregirNombresRoles.sql` es opcional y solo se usa si los nombres de roles quedaron mal codificados. `Codigo BD/RM-04-01_OrdenesServicio.sql` está vacío; para el esquema de órdenes se usa `OrdenesServicio.sql`.

### Para la base local que ya estás usando

Ya se comprobó que contiene cinco clientes, cinco empleados/técnicos, cinco servicios y cinco órdenes de demostración. **No vuelvas a ejecutar `Tablas` ni el script de demostración** en esa base. Tampoco vuelvas a ejecutar scripts de datos a ciegas: primero inspecciona sus condiciones y el mensaje completo de SSMS.

La preparación de esquema debe tratarse como migración versionada, no como parte del seed de datos. En particular, revisa qué objetos agregó `Demo_5Clientes_5Tecnicos_5Ordenes.sql`; a futuro, traslada esos cambios de esquema a una migración dedicada que todos los desarrolladores puedan aplicar y mantener.

Verifica la base activa antes de probar:

```sql
SELECT DB_NAME() AS BaseActual;

SELECT
    (SELECT COUNT(*) FROM dbo.Cliente) AS Clientes,
    (SELECT COUNT(*) FROM dbo.Empleado) AS Empleados,
    (SELECT COUNT(*) FROM dbo.Servicio) AS Servicios,
    (SELECT COUNT(*) FROM dbo.OrdenCompleta) AS Ordenes;
```

Confirma también las columnas y relaciones que el API utiliza: `Cliente.DireccionID`, `OrdenCompleta.NumeroOrden`, `DireccionID`, `Prioridad`, `MontoEstimado`, y `OrdenUnitaria.Cantidad`, `PrecioUnitarioAplicado`, `ImpuestoAplicado`. Asegúrate de que el estado `Pendiente` pertenece a la categoría `Ordenes`, y que existen servicios activos.

### Aclaración importante sobre el alcance de los datos

La carga de demostración crea empleados y filas de asignación en `TecnicoOrden`, no cuentas de inicio de sesión para cada técnico. Para probar la autorización de un técnico se necesita además un usuario autenticable cuyo `EmpleadoID` corresponda a uno de esos empleados, o un usuario de prueba creado mediante el flujo de usuarios.

El historial de cambios se persiste en `OrderStatusHistory`, creado por `RM-04-02_HistorialOrdenEstado.sql`; aplica el script antes de usar detalle o actualización. La base todavía no tiene persistencia de documentos, por lo que el detalle devuelve una lista vacía, no datos simulados. La tabla `TecnicoOrden` tampoco guarda fecha de asignación; por ello, ese dato se devuelve nulo.

## 2. Acordar los contratos HTTP

El frontend espera estos endpoints bajo `/api/ordenes`. Mantén una sola forma de serialización (las propiedades JSON salen en camelCase).

### Listado paginado

```http
GET /api/ordenes?pagina=1&tamanoPagina=10&estado=Asignada
```

`estado` es opcional. La respuesta esperada es:

```json
{
  "ordenes": [
    {
      "ordenCompletaID": 1,
      "numeroOrden": "ORD-000001",
      "clienteNombre": "Ana Prueba Cliente Uno",
      "fechaServicio": "2026-10-10T00:00:00",
      "tecnicoNombre": "Carlos Técnico Uno",
      "montoEstimado": 28250,
      "estado": "Pendiente"
    }
  ],
  "pagina": 1,
  "tamanoPagina": 10,
  "totalRegistros": 1,
  "totalPaginas": 1
}
```

Aplica el filtro de estado, el filtro de acceso por rol, el conteo y la paginación en SQL/EF Core **antes** de materializar los resultados. Define qué ocurre si `pagina` o `tamanoPagina` no son válidos y limita el tamaño máximo de página.

### Detalle de una orden

```http
GET /api/ordenes/{id}/detalle
```

El objeto de detalle debe tener, como mínimo, lo que consume `DetalleSeguimientoOrdenServicio` en `src/api/ordenesApi.ts`: datos principales, servicios y cantidades, dirección, monto, asignaciones, historial de estados, observaciones y documentos. Si algún bloque aún no tiene persistencia, acuerda una respuesta vacía explícita y no inventes datos.

### Buscar una orden para editar

```http
GET /api/ordenes/buscar?numeroOrden=ORD-000001
```

Devuelve la orden y los datos de sus direcciones y servicios que requiere el formulario de edición. Decide y prueba el comportamiento cuando el número no existe.

### Actualizar una orden

```http
PUT /api/ordenes/{id}
```

El formulario envía los datos operativos y servicios; cuando la fecha cambia, incluye `motivoReprogramacion`. Respuesta consumida por la UI:

```json
{
  "mensaje": "La orden fue actualizada.",
  "estado": "Reprogramada",
  "cambios": [
    {
      "campo": "fechaServicio",
      "valorAnterior": "2026-10-10",
      "valorNuevo": "2026-10-12"
    }
  ]
}
```

Los errores de validación deben usar el formato que ya maneja `OrdenValidationError`: mensaje y un diccionario `errores` por campo.

## 3. Implementar el API por capas

Haz una historia y un endpoint a la vez. Para cada operación crea o amplía los contratos, lógica, acceso a datos y pruebas siguiendo las convenciones existentes para clientes y servicios.

### A. Consulta

1. Define DTOs de listado, detalle, asignación, cambio de estado y documento. No expongas directamente entidades de EF.
2. En la capa de acceso a datos, construye consultas `AsNoTracking()` con las relaciones necesarias.
3. Para el listado, selecciona solo columnas necesarias, aplica los filtros, calcula total y luego aplica orden determinista (por ejemplo, fecha y `OrdenCompletaID`) y paginación.
4. Para el detalle, carga la orden por ID y sus relaciones. Devuelve `404` si no existe.
5. Registra la lógica en `Program.cs` e incorpora los endpoints en `OrdenesEndpoints.cs`.
6. Comprueba que el resultado sea compatible con los contratos y nombres que espera `ordenesApi.ts`.

### B. Modificación

1. Busca la orden dentro de la base y valida que exista.
2. Acepta cambios solo si el estado actual es `Pendiente`, `Asignada` o `Reprogramada`. La validación debe estar en el API, aunque el formulario oculte el botón.
3. Valida que la dirección pertenezca al cliente de la orden, que los servicios existan y estén activos, que las cantidades sean mayores que cero y que la fecha/disponibilidad sean válidas.
4. Si cambia la fecha, exige un motivo no vacío, actualiza el estado a `Reprogramada`, guarda el motivo en el historial y libera/reconcilia asignaciones incompatibles dentro de la misma operación.
5. Si la fecha no cambia, no cambies automáticamente el estado a `Reprogramada`.
6. Calcula de nuevo el monto usando precios/impuestos actuales según la regla acordada; guarda en cada línea el precio e impuesto aplicados para preservar el valor histórico.
7. Guarda cabecera, detalle, historial y asignaciones en una transacción. Si cualquier paso falla, revierte la operación y devuelve un error claro.
8. Bloquea en servidor la edición operativa de `Finalizada` y `Facturada`. Responde con `409 Conflict` (o el estándar HTTP adoptado) y un mensaje indicando el procedimiento autorizado; no aceptes el cambio aunque se invoque el endpoint directamente.

No uses un `catch` que convierta errores de base de datos en una respuesta exitosa. Sigue el middleware de errores existente y devuelve errores de validación de forma legible.

## 4. Acceso por rol y filtro del técnico

El árbol de rutas del frontend permite actualmente Administrador, Operaciones y Técnico en `/ordenes`; eso solo controla la navegación, no protege los datos.

En el servidor:

- exige sesión autenticada para todas las rutas;
- permite consultar listado/detalle a los roles acordados, incluido Técnico;
- permite crear/modificar solo a Administrador y Operaciones;
- para un Técnico, obtén su `EmpleadoID` desde la sesión autenticada y filtra la consulta por una asignación en `TecnicoOrden`;
- nunca aceptes un `EmpleadoID` enviado por el navegador como autoridad para decidir qué órdenes puede consultar;
- devuelve `403` para roles sin permiso.

Prueba el aislamiento con dos técnicos distintos: el técnico A no debe ver órdenes asignadas solo al técnico B, ni en el listado, ni en el detalle, ni en la búsqueda para edición.

## 5. Conectar y probar el front-end

El frontend ya contiene la pantalla inicial de seguimiento y hace las solicitudes anteriores. Cuando el API esté listo:

1. Ejecuta API y frontend con `iniciar-desarrollo.cmd`.
2. Inicia sesión con Operaciones o Administrador y abre Órdenes.
3. Confirma que hay paginación real, filtro por estado y que cada fila muestra número, cliente, fecha, técnico, monto y estado.
4. Abre el detalle y comprueba servicios, dirección, asignaciones, historial, observaciones y documentos.
5. Usa **Modificar** en una orden editable, cambia cada campo, guarda y vuelve al listado para confirmar que los datos persistieron.
6. Cambia la fecha sin motivo: el front debe señalar el campo y el API también debe rechazar una solicitud manual sin motivo.
7. Reprograma con motivo y verifica estado, historial y asignación tras guardar.
8. Intenta actualizar una orden Finalizada o Facturada llamando el API directamente: debe bloquearse.
9. Inicia sesión como Técnico y confirma que solo aparecen sus órdenes; intenta también modificar y confirma `403`.
10. Revisa la pestaña Network del navegador y los logs del API para identificar errores HTTP reales, sin asumir que un mensaje visual equivale a persistencia.

## 6. Pruebas que debes escribir

### Pruebas unitarias de lógica

- permite cambiar órdenes en Pendiente, Asignada y Reprogramada;
- rechaza Finalizada y Facturada;
- fecha nueva requiere motivo;
- fecha igual no activa reprogramación;
- rechaza fecha pasada, servicio inválido/inactivo, dirección ajena y cantidades no positivas;
- recalcula total con cantidad e impuesto.

### Pruebas de integración del API

- paginación y filtro de estado;
- resultado vacío y total de páginas;
- detalle existente y `404`;
- actualización exitosa persiste cabecera/detalles;
- fallo durante persistencia revierte toda la transacción;
- el historial refleja los campos modificados y el motivo;
- Técnico A no accede a la orden del Técnico B;
- roles no autorizados reciben `403`;
- endpoints protegidos sin sesión reciben `401`.

### Pruebas de interfaz

- loading, error y lista vacía;
- paginación y filtro;
- muestra/oculta **Modificar** por rol;
- muestra validaciones por campo y resultado de actualización;
- el detalle muestra cada sección aunque no tenga registros asociados.

## 7. Comandos de validación

Desde `Codigo VSC/FrontEnd`:

```powershell
npm test
npm run lint
npm run build
```

Desde la raíz del repositorio, valida el backend con el SDK fijado en `global.json`:

```powershell
dotnet test "SGO-CADISA.slnx"
```

Ejecútalo desde la raíz del repositorio. También prueba el contrato HTTP con los endpoints de desarrollo/OpenAPI si está habilitado, y finalmente valida el flujo desde el navegador con una sesión real.

## Definición de terminado

- [ ] El listado pagina y filtra con datos persistidos.
- [ ] El detalle muestra datos reales de sus relaciones.
- [ ] El servidor impone el aislamiento de órdenes por técnico.
- [ ] Las órdenes no editables se bloquean desde el API.
- [ ] Reprogramación requiere motivo, registra historial y gestiona asignación.
- [ ] Cambios y pruebas están en las capas adecuadas.
- [ ] Las migraciones de esquema son explícitas, revisables y no se mezclan con seeds.
- [ ] Build, lint, pruebas y verificación manual pasan.
