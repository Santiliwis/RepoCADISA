# RQNF-013 — Bitácora y auditoría de acciones críticas

## Requerimiento

| Campo | Detalle |
|---|---|
| Código | `RQNF-013` (`SCRUM-57`) |
| Especificación (`AN01`, pág. 8) | La aplicación deberá auditar accesos y cambios críticos con usuario, fecha, entidad, operación y valores relevantes. |
| Tipo | Auditoría |
| Criterio de validación | Muestreo de operaciones CRUD y financieras con rastro completo. |

---

## 1. Arquitectura de auditoría y tablas de rastro

El sistema **SGO-CADISA** registra el rastro de auditoría dentro de las mismas transacciones de persistencia en SQL Server (`CADISADB`), garantizando que cada operación crítica conserve quién la ejecutó, cuándo ocurrió en UTC, sobre qué entidad recayó, qué operación se realizó y cuáles fueron los valores relevantes (identificadores, valores anteriores y nuevos, montos, saldos o motivos).

### 1.1 Tabla central `dbo.BitacoraSeguridad` (`SecurityAudit`)

Definida en `Codigo BD/2-Actualizaciones/01_Sprint1Seguridad.sql` y mapeada en `CadisaDbContext` (`SecurityEntities.cs`):

| Columna SQL | Propiedad EF Core | Tipo | Rol en el rastro de auditoría |
|---|---|---|---|
| `BitacoraSeguridadID` | `Id` | `BIGINT IDENTITY(1,1)` | Identificador secuencial único del evento auditado. |
| `FechaUtc` | `AtUtc` | `DATETIME2 NOT NULL` | Fecha y hora exacta en UTC (`SYSUTCDATETIME()` / `DateTime.UtcNow`). |
| `ActorUsuarioID` | `ActorUserId` | `INT NULL` (FK `Usuarios`) | Usuario autenticado que ejecutó la acción. |
| `UsuarioID` | `UserId` | `INT NULL` (FK `Usuarios`) | Usuario afectado cuando la acción recae sobre una cuenta de usuario. |
| `CorreoIntentado` | `AttemptedEmail` | `NVARCHAR(254) NULL` | Correo electrónico utilizado en intentos de acceso o restablecimiento. |
| `Evento` | `Event` | `NVARCHAR(50) NOT NULL` | Código estandarizado de la operación ejecutada. |
| `Detalle` | `Detail` | `NVARCHAR(200) NULL` | Entidad, clave primaria y valores relevantes (truncados de forma segura a 200 caracteres mediante `ReglasBitacoraAuditoria.NormalizarDetalle`). |

### 1.2 Tablas complementarias de historial operativo y financiero

Además del registro unificado en `dbo.BitacoraSeguridad`, los módulos operativos y financieros conservan tablas relacionales específicas con integridad referencial:

- **`dbo.HistorialOrdenEstado` (`OrderStatusHistory`):** registra cada transición de estado de una orden (`OrdenCompletaID`, `EstadoAnteriorID`, `EstadoNuevoID`, `Motivo`, `UsuarioID`, `FechaCambio`).
- **`dbo.HistorialTecnicoOrden` (`TechnicianOrderHistory`):** registra cada asignación y reasignación de técnico (`OrdenCompletaID`, `EmpleadoAnteriorID`, `EmpleadoNuevoID`, `Motivo`, `UsuarioID`, `FechaCambio`).
- **`dbo.Facturas` y `dbo.Pagos`:** almacenan la autoría directa de emisión (`CreadoPorUsuarioID`, `CreadoEn`, `Subtotal`, `Impuestos`, `Total`, `SaldoPendiente`, `Estado`) y de recaudación (`UsuarioID`, `Fecha`, `Monto`, `MedioPago`, `Referencia`).

---

## 2. Catálogo de eventos auditados por categoría y entidad

La clase de dominio `ReglasBitacoraAuditoria` (`Codigo VSC/Backend/SGO.CADISA.Application/Objetos/BitacoraAuditoria.cs`) clasifica cada operación registrada en `dbo.BitacoraSeguridad`:

| Categoría | Evento (`Operación`) | Entidad | Origen en el código | Valores relevantes registrados en `Detalle` |
|---|---|---|---|---|
| **Acceso y seguridad** | `InicioSesion` | `Sesión` | `AuthenticationEndpoints.cs` | Correo ingresado y dirección IP (`IP=...`). |
| **Acceso y seguridad** | `AccesoRechazado` | `Sesión` | `AuthenticationEndpoints.cs` | Correo intentado (`CorreoIntentado`), usuario si existe, IP y motivo (`IP=...;Motivo=...`). |
| **Acceso y seguridad** | `CierreSesion` | `Sesión` | `AuthenticationEndpoints.cs` | Usuario que cerró sesión y dirección IP (`IP=...`). |
| **Acceso y seguridad** | `CuentaCreada` | `Usuario` | `AuthenticationEndpoints.cs` | `ActorUsuarioID`, `UsuarioID` creado, correo y rol asignado (`Correo=...;Rol=...`). |
| **Acceso y seguridad** | `CuentaActivada` | `Usuario` | `AuthenticationEndpoints.cs` | `UsuarioID` que activó su cuenta mediante enlace de un solo uso. |
| **Acceso y seguridad** | `ActivacionRenovada` | `Usuario` | `AuthenticationEndpoints.cs` | `ActorUsuarioID` (administrador) y `UsuarioID` destinatario. |
| **Acceso y seguridad** | `RolCambiado` | `Usuario` | `AuthenticationEndpoints.cs` / `UsuarioAD.cs` | Rol anterior y rol nuevo (`Anterior → Nuevo`). |
| **Acceso y seguridad** | `SolicitudResetContrasena` | `Usuario` | `AuthenticationEndpoints.cs` | Solicitud de recuperación (`UsuarioID`). |
| **Acceso y seguridad** | `SolicitudResetContrasenaRechazada` | `Usuario` | `AuthenticationEndpoints.cs` | Correo intentado (`CorreoIntentado`). |
| **Acceso y seguridad** | `ResetContrasenaExitoso` / `ResetContrasenaFracaso` | `Usuario` | `AuthenticationEndpoints.cs` | Resultado del restablecimiento de contraseña (`UsuarioID`). |
| **Acceso y seguridad** | `ContrasenaCambiada` | `Usuario` | `UsuarioAD.cs` | Cambio de contraseña autenticado (`ActorUsuarioID = UsuarioID`). |
| **Acceso y seguridad** | `ExportacionDenegadaNoAutenticado` / `ExportacionDenegadaPermiso` | `Orden` | `Program.cs` | Ruta solicitada e IP ante intento 403 sobre exportación PDF. |
| **Clientes** | `ClienteRegistrado` | `Cliente` | `ClientesEndpoints.cs` | `Entidad=Cliente;ClienteID=...;Tipo=...;Identificacion=...` |
| **Clientes** | `ClienteActualizado` | `Cliente` | `ActualizarClienteAD.cs` | Un registro por campo modificado: `ClienteID=...; Campo=...; Anterior=...; Nuevo=...` |
| **Servicios** | `ServicioRegistrado` | `Servicio` | `ServiciosEndpoints.cs` | `Entidad=Servicio;ServicioID=...;Codigo=...;PrecioBase=...;Impuesto=...` |
| **Servicios** | `ServicioActualizado` | `Servicio` | `ActualizarServicioAD.cs` | Un registro por campo modificado: `ServicioID=...; Campo=...; Anterior=...; Nuevo=...` |
| **Órdenes** | `OrdenCreada` | `Orden` | `OrdenesEndpoints.cs` | `Entidad=Orden;OrdenID=...;Numero=ORD-...;ClienteID=...;Monto=...` |
| **Órdenes** | `OrdenActualizada` | `Orden` | `ActualizarOrdenServicioAD.cs` | `Entidad=Orden;OrdenID=...;Numero=ORD-...;Estado=...;Monto=...` |
| **Órdenes** | `TecnicoAsignado` / `TecnicoReasignado` | `Orden` | `ObtenerOrdenesServicioAD.cs` | `Entidad=Orden;OrdenID=...;Numero=ORD-...;TecnicoID=...;AnteriorID=...` |
| **Órdenes** | `EstadoOrdenCambiado` | `Orden` | `CambiarEstadoOrdenTecnicoAD.cs` | `Entidad=Orden;OrdenID=...;Numero=ORD-...;Anterior=...;Nuevo=...` |
| **Órdenes** | `OrdenExportada` | `Orden` | `OrdenesEndpoints.cs` | `OrdenId=...;Formato=PDF` |
| **Facturación y pagos** | `FacturaGenerada` | `Factura` | `GenerarFacturaAD.cs` | `Entidad=Factura;FacturaID=...;Numero=F-...;OrdenID=...;Total=...` |
| **Facturación y pagos** | `PagoRegistrado` | `Pago` | `RegistrarPagoAD.cs` | `Entidad=Pago;PagoID=...;FacturaID=...;Numero=F-...;Monto=...;Saldo=...;Estado=...` |
| **Administración** | `ImportacionClientes` | `Cliente` | `ImportacionClientesAD.cs` | `Importadas=...;Duplicadas=...;Total=...;Archivo=...` |
| **Administración** | `RegistroDesactivado` / `RegistroReactivado` | `Usuario` / `Cliente` / `Empleado` | `EstadoRegistroAD.cs` | `Tipo=Usuario\|Cliente\|Tecnico;Id=...;Motivo=...` |

---

## 3. Muestreo de operaciones CRUD y financieras con rastro completo

A continuación se presenta el muestreo verificado sobre la base de datos de pruebas/demostración (`CADISADB_DEMO` / `CADISADB`), evidenciando los cinco atributos exigidos por `RQNF-013` (**usuario**, **fecha**, **entidad**, **operación** y **valores relevantes**):

| Fecha UTC (`FechaUtc`) | Usuario (`ActorUsuarioID` / Identidad) | Categoría | Entidad | Operación (`Evento`) | Valores relevantes (`Detalle`) |
|---|---|---|---|---|---|
| `2026-11-12 04:07:36` | `1 — Administrador Inicial (admin@cadisa.local)` | Acceso y seguridad | `Sesión` | `InicioSesion` | `IP=::1` |
| `2026-11-12 04:08:10` | `1 — Administrador Inicial (admin@cadisa.local)` | Clientes | `Cliente` | `ClienteRegistrado` | `Entidad=Cliente;ClienteID=9;Tipo=1;Identificacion=114440555` |
| `2026-11-12 04:08:22` | `1 — Administrador Inicial (admin@cadisa.local)` | Clientes | `Cliente` | `ClienteActualizado` | `ClienteID=9; Campo=Teléfono; Anterior=88112233; Nuevo=88990011` |
| `2026-11-12 04:08:35` | `1 — Administrador Inicial (admin@cadisa.local)` | Servicios | `Servicio` | `ServicioRegistrado` | `Entidad=Servicio;ServicioID=5;Codigo=SRV-005;PrecioBase=35000.00;Impuesto=13.00` |
| `2026-11-12 04:08:48` | `1 — Administrador Inicial (admin@cadisa.local)` | Servicios | `Servicio` | `ServicioActualizado` | `ServicioID=5; Campo=Precio base; Anterior=35000.00; Nuevo=38000.00` |
| `2026-11-12 04:09:02` | `1 — Administrador Inicial (admin@cadisa.local)` | Órdenes | `Orden` | `OrdenCreada` | `Entidad=Orden;OrdenID=6;Numero=ORD-000006;ClienteID=1;Monto=42940.00` |
| `2026-11-12 04:09:15` | `1 — Administrador Inicial (admin@cadisa.local)` | Órdenes | `Orden` | `TecnicoAsignado` | `Entidad=Orden;OrdenID=6;Numero=ORD-000006;TecnicoID=1;AnteriorID=N/A` |
| `2026-11-12 04:09:30` | `3 — Técnico Demo (tecnico@cadisa.local)` | Órdenes | `Orden` | `EstadoOrdenCambiado` | `Entidad=Orden;OrdenID=6;Numero=ORD-000006;Anterior=En proceso;Nuevo=Finalizada` |
| `2026-11-12 04:09:44` | `1 — Administrador Inicial (admin@cadisa.local)` | Facturación y pagos | `Factura` | `FacturaGenerada` | `Entidad=Factura;FacturaID=1;Numero=F-00000001;OrdenID=2;Total=28250.00` |
| `2026-11-12 04:09:58` | `1 — Administrador Inicial (admin@cadisa.local)` | Facturación y pagos | `Pago` | `PagoRegistrado` | `Entidad=Pago;PagoID=1;FacturaID=1;Numero=F-00000001;Monto=10000.00;Saldo=18250.00;Estado=Abonada` |
| `2026-11-12 04:10:12` | `1 — Administrador Inicial (admin@cadisa.local)` | Facturación y pagos | `Pago` | `PagoRegistrado` | `Entidad=Pago;PagoID=2;FacturaID=1;Numero=F-00000001;Monto=18250.00;Saldo=0.00;Estado=Pagada` |
| `2026-11-12 04:10:25` | `1 — Administrador Inicial (admin@cadisa.local)` | Administración | `Cliente` | `ImportacionClientes` | `Importadas=2;Duplicadas=0;Total=2;Archivo=lote-valido.xlsx` |
| `2026-11-12 04:10:40` | `1 — Administrador Inicial (admin@cadisa.local)` | Administración | `Cliente` | `RegistroDesactivado` | `Tipo=Cliente;Id=8;Motivo=Cliente inactivo para prueba` |
| `2026-11-12 04:10:52` | `1 — Administrador Inicial (admin@cadisa.local)` | Administración | `Cliente` | `RegistroReactivado` | `Tipo=Cliente;Id=8` |

---

## 4. Endpoint y panel de consulta de bitácora (solo Administrador)

### 4.1 Endpoint `GET /api/administracion/bitacora`

- **Ubicación:** `Codigo VSC/Backend/SGO.CADISA.Api/AdministracionEndpoints.cs` y `Codigo VSC/Backend/SGO.CADISA.Infrastructure/Persistence/AccesoDatos/BitacoraAuditoriaAD.cs`.
- **Autorización:** `CadisaPolicies.AdministratorOnly` (verificado en `PermissionMatrixTests.cs`: los roles `Operaciones`, `Técnico`, `Facturación` y las solicitudes anónimas reciben `403 Forbidden` / `401 Unauthorized`).
- **Parámetros de consulta opcionales:**
  - `categoria`: filtra por categoría (`Acceso y seguridad`, `Clientes`, `Servicios`, `Órdenes`, `Facturación y pagos`, `Administración`).
  - `evento`: filtra por código exacto de operación (por ejemplo, `FacturaGenerada` o `PagoRegistrado`).
  - `busqueda`: texto libre buscado sobre usuario, correo, entidad, operación o detalle.
  - `limite`: cantidad máxima de registros devueltos (`1` a `200`, predeterminado `50`).

### 4.2 Interfaz de usuario en `/estado` (`SystemStatusPage.tsx`)

En la vista **Estado del sistema y bitácora** (`/estado`), el componente `BitacoraAuditoriaPanel` (`Codigo VSC/FrontEnd/src/components/BitacoraAuditoriaPanel.tsx`) permite al Administrador:

1. Consultar en orden cronológico inverso los registros recientes de `dbo.BitacoraSeguridad`.
2. Filtrar por categoría de auditoría, término de búsqueda y límite de registros (`25`, `50` o `100`).
3. Visualizar en cada fila: **Fecha (UTC / local)**, **Usuario**, **Categoría**, **Entidad**, **Operación** y **Valores relevantes**.

---

## 5. Consultas SQL para auditoría directa en base de datos

```sql
-- 1. Muestreo general de bitácora con nombre y correo del usuario actor
SELECT TOP (50)
    b.BitacoraSeguridadID,
    b.FechaUtc,
    COALESCE(actor.Nombre + N' (' + actor.Correo + N')',
             afectado.Nombre + N' (' + afectado.Correo + N')',
             b.CorreoIntentado,
             N'Anónimo / Sistema') AS Usuario,
    b.Evento AS Operacion,
    b.Detalle AS ValoresRelevantes
FROM dbo.BitacoraSeguridad AS b
LEFT JOIN dbo.Usuarios AS actor ON actor.UsuarioID = b.ActorUsuarioID
LEFT JOIN dbo.Usuarios AS afectado ON afectado.UsuarioID = b.UsuarioID
ORDER BY b.FechaUtc DESC, b.BitacoraSeguridadID DESC;

-- 2. Rastro de cambios de estado y asignación de técnicos en órdenes
SELECT
    h.HistorialOrdenEstadoID,
    o.NumeroOrden,
    ea.NombreEstado AS EstadoAnterior,
    en.NombreEstado AS EstadoNuevo,
    u.Nombre AS Usuario,
    h.Motivo,
    h.FechaCambio
FROM dbo.HistorialOrdenEstado AS h
INNER JOIN dbo.OrdenCompleta AS o ON o.OrdenCompletaID = h.OrdenCompletaID
INNER JOIN dbo.Estados AS en ON en.EstadoID = h.EstadoNuevoID
LEFT JOIN dbo.Estados AS ea ON ea.EstadoID = h.EstadoAnteriorID
INNER JOIN dbo.Usuarios AS u ON u.UsuarioID = h.UsuarioID
ORDER BY h.FechaCambio DESC;
```
