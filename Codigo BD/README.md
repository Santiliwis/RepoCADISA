# Base de datos CADISADB

Cómo crear y actualizar la base: sección 2 de [GUIA_INICIO.md](../GUIA_INICIO.md). En resumen, `1-Esquema/CrearBaseDatos.sql` se ejecuta una vez y después, con cada `git pull`, se ejecuta `Actualizar-BaseDatos.ps1`.

Para una base remota (Azure SQL), donde no se permiten `CREATE DATABASE` ni `USE`, se usa `Instalar-BaseDatosRemota.ps1`: aplica el esquema, las actualizaciones y, con `-ConDatosDemo`, los datos ficticios y una cuenta por rol. Ver [Despliegue-Azure.md](../Documentacion/Guias/Despliegue-Azure.md).

## Carpetas

| Carpeta | Para qué | ¿Se repite? |
|---|---|---|
| `1-Esquema` | `CrearBaseDatos.sql` crea `CADISADB` y sus tablas base. | No: solo en una base nueva. |
| `2-Actualizaciones` | Cambios y datos de catálogo de cada historia, numerados en el orden en que se deben ejecutar. | Sí: todos comprueban antes de crear o insertar. |
| `3-Opcionales` | Reparaciones que solo se usan si aparece el problema que corrigen. | Sí. |
| `4-Historico` | Scripts antiguos que no forman parte de la instalación. Se conservan como referencia. | No ejecutar. |
| `Pruebas` | Datos ficticios para demostración y para las mediciones de RQNF-005 y RQNF-006. | Solo en bases de desarrollo o desechables. |
| `Respaldos` | Respaldo diario automático, retención, revisión mensual y simulacro trimestral de restauración (RPO 24 h, RTO 4 h). Ver [RQNF-010-RespaldosBaseDatos.md](../Documentacion/Requisitos/RQNF-010-RespaldosBaseDatos.md) y [RQNF-011-RestauracionRpoRto.md](../Documentacion/Requisitos/RQNF-011-RestauracionRpoRto.md). | Respaldar: a diario por tarea programada. Revisar: cada mes. Simulacro: cada trimestre. |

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
| 16 | `RM-06-03_ObservacionesOrden.sql` | Observaciones y fotografías del técnico (RM-06-03) |
| 17 | `RM-07-RM-08_Facturacion.sql` | Facturas, líneas y pagos, con número único, una factura activa por orden y saldo nunca negativo (RM-07-01, RM-08) |
| 18 | `UnificarEstadoEnProceso.sql` | Pasa «En progreso» a «En Proceso», el estado que usan el técnico y «Modificar orden» (RM-06-02) |
| 19 | `RM-10-02_EstadoClientes.sql` | Corrige el estado de los clientes registrados con `EstadoID = 1` («Pendiente» de Acceso) a «Activo» de la categoría Cliente (RM-10-02) |

Se comprobó el 11 de noviembre de 2026 en dos bases desechables:

- una nueva, creada con `CrearBaseDatos.sql`, más los datos de `Pruebas/Demo_5Clientes_5Tecnicos_5Ordenes.sql`;
- una copia de `CADISADB` (respaldo `COPY_ONLY`), que tenía una orden en «En progreso».

En las dos se ejecutaron los 18 scripts dos veces seguidas, sin errores y sin datos duplicados. En la copia, la orden quedó en «En Proceso» y el estado viejo se eliminó. Sobre la base nueva se probaron por la API la facturación, los pagos y el flujo del técnico (ver `Documentacion/Pruebas/MatrizCasosPrueba.md`).

`17_RM-07-RM-08_Facturacion.sql` crea un índice filtrado. Por eso cualquier `INSERT`, `UPDATE` o `DELETE` manual sobre `Facturas` debe correr con `QUOTED_IDENTIFIER ON`: con `sqlcmd`, usar siempre `-I`, como en los ejemplos de este archivo.

### Agregar un script nuevo

1. Guardarlo en `2-Actualizaciones` con el siguiente número libre, por ejemplo `16_MiCambio.sql`.
2. Hacerlo repetible: `IF NOT EXISTS` / `IF COL_LENGTH(...) IS NULL` antes de crear tablas, columnas o filas.
3. Buscar las categorías por nombre y no por ID fijo, por ejemplo `CategoriaEstado.Nombre = N'Ordenes'`. Así funciona igual en una base nueva y en una existente.
4. Probarlo dos veces seguidas sobre una copia desechable:

   ```powershell
   .\Codigo BD\Actualizar-BaseDatos.ps1 -BaseDatos CADISADB_PRUEBA
   ```

   Con `-BaseDatos`, el script ignora el `USE CADISADB;` de cada archivo y trabaja sobre la base indicada.

## Estados de órdenes

El nombre del trabajo en ejecución es «En Proceso» (`06`, `07` y la constante `TransicionesEstadoTecnico.EnProceso`). `18` convierte las bases que tenían «En progreso». `07` y `08` ya buscan la categoría «Ordenes» por nombre.

Sigue abierto para el equipo: «Terminada» (de `07`) y «Finalizada» significan lo mismo. Las dos se pueden facturar (`EstadosOrden.Facturables`), pero conviene dejar solo «Finalizada».
