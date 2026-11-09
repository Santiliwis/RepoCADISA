# Base de datos CADISADB

Cómo crear y actualizar la base: sección 2 de [GUIA_INICIO.md](../GUIA_INICIO.md). En resumen, `1-Esquema/CrearBaseDatos.sql` se ejecuta una vez y después, con cada `git pull`, se ejecuta `Actualizar-BaseDatos.ps1`.

## Carpetas

| Carpeta | Para qué | ¿Se repite? |
|---|---|---|
| `1-Esquema` | `CrearBaseDatos.sql` crea `CADISADB` y sus tablas base. | No: solo en una base nueva. |
| `2-Actualizaciones` | Cambios y datos de catálogo de cada historia, numerados en el orden en que se deben ejecutar. | Sí: todos comprueban antes de crear o insertar. |
| `3-Opcionales` | Reparaciones que solo se usan si aparece el problema que corrigen. | Sí. |
| `4-Historico` | Scripts antiguos que no forman parte de la instalación. Se conservan como referencia. | No ejecutar. |
| `Pruebas` | Datos ficticios para demostración y para las mediciones de RQNF-005 y RQNF-006. | Solo en bases de desarrollo o desechables. |
| `Respaldos` | Respaldo diario automático, retención, revisión mensual y simulacro trimestral de restauración (RPO 24 h, RTO 4 h). Ver [HU-RespaldosBaseDatos.md](../Documentacion/Requisitos/HU-RespaldosBaseDatos.md) y [HU-RestauracionRpoRto.md](../Documentacion/Requisitos/HU-RestauracionRpoRto.md). | Respaldar: a diario por tarea programada. Revisar: cada mes. Simulacro: cada trimestre. |

## 2-Actualizaciones

| # | Script | Historia o requisito |
|---|---|---|
| 01 | `Sprint1Seguridad.sql` | Usuarios, roles, activación y bitácora (RM-01) |
| 02 | `RM-02-01_Clientes.sql` | Columnas de clientes y catálogos de provincias, cantones, distritos y pago |
| 03 | `Sprint2RecuperacionContrasena.sql` | Recuperar contraseña (RM-01-04) |
| 04 | `RegistrarServicios.sql` | Código y datos de servicios (RM-03-01) |
| 05 | `OrdenesServicio.sql` | Órdenes de servicio (RM-04-01) |
| 06 | `EstadosOrdenes.sql` | Estados de las órdenes |
| 07 | `EstadosOrdenServicio.sql` | Estados que usa «Modificar orden» (En Proceso, Terminada, Cancelada) |
| 08 | `EstadoReprogramada.sql` | Estado «Reprogramada» (antes `reprogramarCita.sql`) |
| 09 | `ActualizarServicios.sql` | Tiempo estimado y detalle de servicios en órdenes |
| 10 | `RM-04-02_HistorialOrdenEstado.sql` | Historial de cambios de estado (RM-04-02) |
| 11 | `HistorialTecnicoOrden.sql` | Historial de asignación de técnicos (RM-05-01) |
| 12 | `RM-04-03_EspecialidadesTecnicos.sql` | Especialidades de técnicos para la agenda |
| 13 | `EstadosEmpleados.sql` | Estados de empleados |
| 14 | `RQNF005_IndicesBusquedaClientes.sql` | Índices de búsqueda de clientes (RQNF-005) |
| 15 | `RQNF005_IndicesOrdenes.sql` | Índices de órdenes y agenda (RQNF-005) |

Se comprobó el 28 de octubre de 2026 en dos bases desechables:

- una nueva, creada con `CrearBaseDatos.sql`;
- una copia de `CADISADB`.

En las dos se ejecutaron los 15 scripts dos veces seguidas, sin errores y sin datos duplicados.

### Agregar un script nuevo

1. Guardarlo en `2-Actualizaciones` con el siguiente número libre, por ejemplo `16_MiCambio.sql`.
2. Hacerlo repetible: `IF NOT EXISTS` / `IF COL_LENGTH(...) IS NULL` antes de crear tablas, columnas o filas.
3. Buscar las categorías por nombre y no por ID fijo, por ejemplo `CategoriaEstado.Nombre = N'Ordenes'`. Así funciona igual en una base nueva y en una existente.
4. Probarlo dos veces seguidas sobre una copia desechable:

   ```powershell
   .\Codigo BD\Actualizar-BaseDatos.ps1 -BaseDatos CADISADB_PRUEBA
   ```

   Con `-BaseDatos`, el script ignora el `USE CADISADB;` de cada archivo y trabaja sobre la base indicada.

## Pendiente de revisar con Roberto

`07_EstadosOrdenServicio.sql` agrega «En Proceso» y «Terminada», y `06_EstadosOrdenes.sql` ya tenía «En progreso» y «Finalizada». Representan lo mismo y conviene dejar un solo nombre para cada estado. Además, `07` y `08` usan `CategoriaEstadoID = 4` fijo. Hoy funciona porque «Ordenes» queda con el ID 4, pero conviene buscar la categoría por nombre.
