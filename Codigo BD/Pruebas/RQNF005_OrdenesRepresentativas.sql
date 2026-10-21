/*
  RQNF-005: órdenes de servicio ficticias para medir el tiempo de respuesta de
  órdenes (RM-04-03, RM-04-05) y agenda (RM-05-01, RM-05-02).

  SOLO para una base desechable que ya tenga los datos de
  RQNF005_DatosRepresentativos.sql. El script se niega a ejecutarse sobre CADISADB.

  Uso:
    sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\Pruebas\RQNF005_OrdenesRepresentativas.sql"

  Volumen por defecto: 40 técnicos y 6 000 órdenes repartidas entre 120 días antes y
  60 días después de hoy, de 07:00 a 16:00. Un servicio por orden y técnico asignado
  en 9 de cada 10. Las cédulas de los técnicos empiezan con 09 (no válidas en Costa Rica).
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() = N'CADISADB'
BEGIN
    RAISERROR(N'RQNF005: este script no se ejecuta sobre CADISADB. Use una base desechable.', 16, 1);
    RETURN;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Correo WHERE Correo LIKE N'%@rqnf005.test')
BEGIN
    RAISERROR(N'RQNF005: primero ejecute RQNF005_DatosRepresentativos.sql.', 16, 1);
    RETURN;
END;

IF EXISTS (SELECT 1 FROM dbo.OrdenCompleta WHERE Descripcion LIKE N'RQNF005 orden %')
BEGIN
    RAISERROR(N'RQNF005: la base ya tiene las órdenes de prueba.', 16, 1);
    RETURN;
END;

DECLARE @Tecnicos INT = 40;
DECLARE @Ordenes INT = 6000;

DECLARE @EstadoEmpleado INT = (
    SELECT TOP 1 e.EstadoID FROM dbo.Estado e
    JOIN dbo.CategoriaEstado c ON c.CategoriaEstadoID = e.CategoriaEstadoID
    WHERE c.Nombre = N'Empleados' AND e.NombreEstado = N'Activo');

IF @EstadoEmpleado IS NULL
BEGIN
    RAISERROR(N'RQNF005: falta el estado Activo de Empleados. Ejecute EstadosEmpleados.sql.', 16, 1);
    RETURN;
END;

DECLARE @EstadosOrden TABLE (i INT IDENTITY(0, 1) PRIMARY KEY, EstadoID INT NOT NULL);
INSERT INTO @EstadosOrden (EstadoID)
SELECT e.EstadoID FROM dbo.Estado e
JOIN dbo.CategoriaEstado c ON c.CategoriaEstadoID = e.CategoriaEstadoID
WHERE c.Nombre = N'Ordenes'
ORDER BY e.EstadoID;
DECLARE @CantidadEstados INT = (SELECT COUNT(*) FROM @EstadosOrden);

IF @CantidadEstados = 0
BEGIN
    RAISERROR(N'RQNF005: faltan los estados de órdenes. Ejecute OrdenesServicio.sql.', 16, 1);
    RETURN;
END;

BEGIN TRANSACTION;

-- Números auxiliares 1..@Ordenes
CREATE TABLE #N (n INT PRIMARY KEY);
INSERT INTO #N (n)
SELECT TOP (@Ordenes) ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
FROM sys.all_objects a CROSS JOIN sys.all_objects b;

-- Técnicos: persona + empleado
INSERT INTO dbo.Persona (Cedula, Nombre, Apellido1, Apellido2, EstadoID)
SELECT CONCAT('09', RIGHT(CONCAT('0000000', n), 7)), N'Técnico', N'Prueba', CONCAT(N'RQNF ', n), NULL
FROM #N WHERE n <= @Tecnicos;

INSERT INTO dbo.Empleado (Cedula, EstadoID, Salario)
SELECT CONCAT('09', RIGHT(CONCAT('0000000', n), 7)), @EstadoEmpleado, 0
FROM #N WHERE n <= @Tecnicos;

CREATE TABLE #Tecnico (i INT IDENTITY(0, 1) PRIMARY KEY, EmpleadoID INT NOT NULL);
INSERT INTO #Tecnico (EmpleadoID)
SELECT EmpleadoID FROM dbo.Empleado WHERE Cedula LIKE '09%' ORDER BY EmpleadoID;

-- Especialidades: cada técnico atiende todas las categorías existentes
INSERT INTO dbo.TecnicoEspecialidad (EmpleadoID, CategoriaServicioID)
SELECT t.EmpleadoID, c.CategoriaServicioID
FROM #Tecnico t CROSS JOIN dbo.CategoriaServicio c;

-- Clientes y servicios de los datos representativos
CREATE TABLE #Cliente (i INT IDENTITY(0, 1) PRIMARY KEY, ClienteID INT NOT NULL, DireccionID INT NULL);
INSERT INTO #Cliente (ClienteID, DireccionID)
SELECT ClienteID, DireccionID FROM dbo.Cliente WHERE DireccionID IS NOT NULL ORDER BY ClienteID;
DECLARE @CantidadClientes INT = (SELECT COUNT(*) FROM #Cliente);

CREATE TABLE #Servicio (i INT IDENTITY(0, 1) PRIMARY KEY, ServicioID INT NOT NULL, Precio DECIMAL(18, 2) NOT NULL, Impuesto DECIMAL(5, 2) NOT NULL);
INSERT INTO #Servicio (ServicioID, Precio, Impuesto)
SELECT ServicoID, ISNULL(PrecioUnitarioEstimado, 0), Impuesto FROM dbo.Servicio ORDER BY ServicoID;
DECLARE @CantidadServicios INT = (SELECT COUNT(*) FROM #Servicio);

-- Plan de cada orden
CREATE TABLE #Plan (
    n INT PRIMARY KEY,
    ClienteID INT NOT NULL,
    DireccionID INT NULL,
    EstadoID INT NOT NULL,
    Fecha DATE NOT NULL,
    Hora TIME(7) NOT NULL,
    Prioridad NVARCHAR(20) NOT NULL,
    ServicioID INT NOT NULL,
    Cantidad DECIMAL(18, 2) NOT NULL,
    Monto DECIMAL(18, 2) NOT NULL,
    EmpleadoID INT NULL,
    OrdenID INT NULL,
    OrdenUnitariaID INT NULL);

INSERT INTO #Plan (n, ClienteID, DireccionID, EstadoID, Fecha, Hora, Prioridad, ServicioID, Cantidad, Monto, EmpleadoID)
SELECT
    x.n,
    c.ClienteID,
    c.DireccionID,
    e.EstadoID,
    DATEADD(DAY, (x.n * 7) % 181 - 120, CONVERT(DATE, GETDATE())),
    TIMEFROMPARTS(7 + x.n % 10, (x.n % 2) * 30, 0, 0, 7),
    CASE x.n % 10 WHEN 0 THEN N'Urgente' WHEN 1 THEN N'Alta' WHEN 2 THEN N'Alta' ELSE N'Normal' END,
    s.ServicioID,
    1 + x.n % 3,
    ROUND(s.Precio * (1 + x.n % 3) * (1 + s.Impuesto / 100.0), 2),
    CASE WHEN x.n % 10 = 9 THEN NULL ELSE t.EmpleadoID END
FROM #N x
JOIN #Cliente c ON c.i = (x.n * 37) % @CantidadClientes
JOIN #Servicio s ON s.i = (x.n * 13) % @CantidadServicios
JOIN @EstadosOrden e ON e.i = x.n % @CantidadEstados
JOIN #Tecnico t ON t.i = x.n % @Tecnicos;

-- Órdenes, con el número de plan en la descripción para enlazarlas
INSERT INTO dbo.OrdenCompleta (EstadoID, Fecha, HoraInicio, Descripcion, ClienteID, EmpresaID, DireccionID, Prioridad, MontoEstimado)
SELECT EstadoID, Fecha, Hora, CONCAT(N'RQNF005 orden ', n), ClienteID, NULL, DireccionID, Prioridad, Monto
FROM #Plan ORDER BY n;

UPDATE p SET OrdenID = o.OrdenCompletaID
FROM #Plan p
JOIN dbo.OrdenCompleta o ON o.Descripcion = CONCAT(N'RQNF005 orden ', p.n);

UPDATE o SET NumeroOrden = CONCAT(N'ORD-', RIGHT(CONCAT(N'000000', o.OrdenCompletaID), 6))
FROM dbo.OrdenCompleta o
JOIN #Plan p ON p.OrdenID = o.OrdenCompletaID;

-- Una línea de servicio por orden. MERGE permite guardar qué identidad le tocó a cada plan.
CREATE TABLE #Linea (n INT PRIMARY KEY, OrdenUnitariaID INT NOT NULL);
MERGE dbo.OrdenUnitaria AS destino
USING #Plan AS origen ON 1 = 0
WHEN NOT MATCHED THEN
    INSERT (ServicioID, Fecha, Cantidad, PrecioUnitarioAplicado, ImpuestoAplicado)
    VALUES (origen.ServicioID, origen.Fecha, origen.Cantidad, NULL, NULL)
OUTPUT origen.n, inserted.OrdenUnitariaID INTO #Linea (n, OrdenUnitariaID);

INSERT INTO dbo.OrdenMedia (OrdenUnitariaID, OrdenCompletaID)
SELECT l.OrdenUnitariaID, p.OrdenID
FROM #Linea l JOIN #Plan p ON p.n = l.n;

INSERT INTO dbo.TecnicoOrden (OrdenCompletaID, EmpleadoID)
SELECT OrdenID, EmpleadoID FROM #Plan WHERE EmpleadoID IS NOT NULL;

COMMIT TRANSACTION;

SELECT
    (SELECT COUNT(*) FROM dbo.OrdenCompleta WHERE Descripcion LIKE N'RQNF005 orden %') AS OrdenesCreadas,
    (SELECT COUNT(*) FROM #Tecnico) AS Tecnicos,
    (SELECT COUNT(*) FROM #Plan WHERE EmpleadoID IS NOT NULL) AS Asignadas;
