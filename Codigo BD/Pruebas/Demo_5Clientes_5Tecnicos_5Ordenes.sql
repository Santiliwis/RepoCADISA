USE CADISADB;
GO

/*
    Datos ficticios para desarrollo local:
    - 5 clientes persona física
    - 5 técnicos (Persona + Empleado)
    - 5 servicios activos
    - 5 órdenes, una asignada a cada técnico

    No ejecutar en producción. El script agrega las columnas RM-04-01
    que falten y rechaza una segunda carga para evitar duplicados.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'CADISADB'
BEGIN
    ;THROW 51000, N'Este script solo está permitido para CADISADB local.', 1;
END;
GO

/* =========================================================
   1. Completar el esquema que usan los modelos del API
   ========================================================= */

IF COL_LENGTH(N'dbo.Cliente', N'DireccionID') IS NULL
    ALTER TABLE dbo.Cliente ADD DireccionID INT NULL;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.foreign_keys
    WHERE name = N'FK_Cliente_Direccion'
      AND parent_object_id = OBJECT_ID(N'dbo.Cliente')
)
    ALTER TABLE dbo.Cliente
    ADD CONSTRAINT FK_Cliente_Direccion
        FOREIGN KEY (DireccionID) REFERENCES dbo.Direccion(DireccionID);
GO

IF COL_LENGTH(N'dbo.Persona', N'NumeroTelefono') IS NULL
    ALTER TABLE dbo.Persona ADD NumeroTelefono VARCHAR(20) NULL;
GO

IF COL_LENGTH(N'dbo.Persona', N'CorreoID') IS NULL
    ALTER TABLE dbo.Persona ADD CorreoID INT NULL;
GO

IF COL_LENGTH(N'dbo.Persona', N'EstadoID') IS NULL
    ALTER TABLE dbo.Persona ADD EstadoID INT NULL;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.foreign_keys
    WHERE name = N'FK_Persona_Telefono_Demo'
      AND parent_object_id = OBJECT_ID(N'dbo.Persona')
)
    ALTER TABLE dbo.Persona
    ADD CONSTRAINT FK_Persona_Telefono_Demo
        FOREIGN KEY (NumeroTelefono) REFERENCES dbo.Telefono(NumeroTelefono);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.foreign_keys
    WHERE name = N'FK_Persona_Correo_Demo'
      AND parent_object_id = OBJECT_ID(N'dbo.Persona')
)
    ALTER TABLE dbo.Persona
    ADD CONSTRAINT FK_Persona_Correo_Demo
        FOREIGN KEY (CorreoID) REFERENCES dbo.Correo(CorreoID);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.foreign_keys
    WHERE name = N'FK_Persona_Estado_Demo'
      AND parent_object_id = OBJECT_ID(N'dbo.Persona')
)
    ALTER TABLE dbo.Persona
    ADD CONSTRAINT FK_Persona_Estado_Demo
        FOREIGN KEY (EstadoID) REFERENCES dbo.Estado(EstadoID);
GO

IF COL_LENGTH(N'dbo.OrdenCompleta', N'NumeroOrden') IS NULL
    ALTER TABLE dbo.OrdenCompleta ADD NumeroOrden NVARCHAR(20) NULL;
GO

IF COL_LENGTH(N'dbo.OrdenCompleta', N'DireccionID') IS NULL
    ALTER TABLE dbo.OrdenCompleta ADD DireccionID INT NULL;
GO

IF COL_LENGTH(N'dbo.OrdenCompleta', N'Prioridad') IS NULL
    ALTER TABLE dbo.OrdenCompleta ADD Prioridad NVARCHAR(20) NULL;
GO

IF COL_LENGTH(N'dbo.OrdenCompleta', N'MontoEstimado') IS NULL
    ALTER TABLE dbo.OrdenCompleta ADD MontoEstimado DECIMAL(18,2) NULL;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.foreign_keys
    WHERE name = N'FK_OrdenCompleta_Direccion'
      AND parent_object_id = OBJECT_ID(N'dbo.OrdenCompleta')
)
    ALTER TABLE dbo.OrdenCompleta
    ADD CONSTRAINT FK_OrdenCompleta_Direccion
        FOREIGN KEY (DireccionID) REFERENCES dbo.Direccion(DireccionID);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'UX_OrdenCompleta_NumeroOrden'
      AND object_id = OBJECT_ID(N'dbo.OrdenCompleta')
)
    CREATE UNIQUE INDEX UX_OrdenCompleta_NumeroOrden
        ON dbo.OrdenCompleta(NumeroOrden)
        WHERE NumeroOrden IS NOT NULL;
GO

IF COL_LENGTH(N'dbo.OrdenUnitaria', N'Cantidad') IS NULL
    ALTER TABLE dbo.OrdenUnitaria ADD Cantidad DECIMAL(18,2) NULL;
GO

IF COL_LENGTH(N'dbo.OrdenUnitaria', N'PrecioUnitarioAplicado') IS NULL
    ALTER TABLE dbo.OrdenUnitaria ADD PrecioUnitarioAplicado DECIMAL(18,2) NULL;
GO

IF COL_LENGTH(N'dbo.OrdenUnitaria', N'ImpuestoAplicado') IS NULL
    ALTER TABLE dbo.OrdenUnitaria ADD ImpuestoAplicado DECIMAL(5,2) NULL;
GO

IF COL_LENGTH(N'dbo.Servicio', N'Codigo') IS NULL
    ALTER TABLE dbo.Servicio ADD Codigo NVARCHAR(30) NULL;
GO

IF COL_LENGTH(N'dbo.Servicio', N'UnidadCobro') IS NULL
    ALTER TABLE dbo.Servicio ADD UnidadCobro NVARCHAR(50) NULL;
GO

IF COL_LENGTH(N'dbo.Servicio', N'Impuesto') IS NULL
    ALTER TABLE dbo.Servicio
    ADD Impuesto DECIMAL(5,2) NOT NULL
        CONSTRAINT DF_Servicio_Impuesto_Demo DEFAULT (0);
GO

UPDATE dbo.Servicio
SET Codigo = CONCAT(N'SERV-', ServicoID)
WHERE Codigo IS NULL OR LTRIM(RTRIM(Codigo)) = N'';

UPDATE dbo.Servicio
SET UnidadCobro = N'Servicio'
WHERE UnidadCobro IS NULL OR LTRIM(RTRIM(UnidadCobro)) = N'';

UPDATE dbo.Servicio
SET Impuesto = 0
WHERE Impuesto IS NULL;
GO

IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID(N'dbo.Servicio')
      AND name = N'Codigo'
      AND is_nullable = 1
)
    ALTER TABLE dbo.Servicio ALTER COLUMN Codigo NVARCHAR(30) NOT NULL;
GO

IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID(N'dbo.Servicio')
      AND name = N'UnidadCobro'
      AND is_nullable = 1
)
    ALTER TABLE dbo.Servicio ALTER COLUMN UnidadCobro NVARCHAR(50) NOT NULL;
GO

IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID(N'dbo.Servicio')
      AND name = N'Impuesto'
      AND is_nullable = 1
)
    ALTER TABLE dbo.Servicio ALTER COLUMN Impuesto DECIMAL(5,2) NOT NULL;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'UX_Servicio_Codigo'
      AND object_id = OBJECT_ID(N'dbo.Servicio')
)
    CREATE UNIQUE INDEX UX_Servicio_Codigo ON dbo.Servicio(Codigo);
GO

/* =========================================================
   2. Datos ficticios
   ========================================================= */

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (
        SELECT 1 FROM dbo.Persona
        WHERE Cedula BETWEEN '999990001' AND '999990010'
    )
    BEGIN
        ;THROW 51001, N'Ya existen personas DEMO de este script. No se insertó nada; elimine los datos de prueba antes de volverlo a ejecutar.', 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Distrito)
    BEGIN
        ;THROW 51002, N'No hay distritos cargados. Ejecute primero el script de catálogos de clientes.', 1;
    END;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.TipoCliente
        WHERE Descripcion COLLATE Latin1_General_CI_AI = N'Persona física'
    )
    BEGIN
        ;THROW 51003, N'Falta el tipo de cliente Persona física. Ejecute RM-02-01_Clientes.sql.', 1;
    END;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.TipoPago
        WHERE Descripcion COLLATE Latin1_General_CI_AI = N'Contado'
    )
    BEGIN
        ;THROW 51004, N'Falta el tipo de pago Contado. Ejecute RM-02-01_Clientes.sql.', 1;
    END;

    DECLARE @CategoriaClienteID INT;
    DECLARE @EstadoClienteID INT;
    DECLARE @CategoriaServiciosID INT;
    DECLARE @EstadoServicioID INT;
    DECLARE @CategoriaOrdenesID INT;
    DECLARE @EstadoEmpleadoID INT;
    DECLARE @TipoClienteID INT;
    DECLARE @TipoPagoID INT;
    DECLARE @CategoriaServicioID INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.CategoriaEstado WHERE Nombre = N'Cliente')
        INSERT dbo.CategoriaEstado (DescripcionCategoria, Nombre)
        VALUES (N'Estados aplicables a clientes', N'Cliente');

    SELECT @CategoriaClienteID = CategoriaEstadoID
    FROM dbo.CategoriaEstado
    WHERE Nombre = N'Cliente';

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Estado
        WHERE CategoriaEstadoID = @CategoriaClienteID
          AND NombreEstado = N'Activo'
    )
        INSERT dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
        VALUES (@CategoriaClienteID, N'Activo', N'Cliente activo');

    SELECT @EstadoClienteID = EstadoID
    FROM dbo.Estado
    WHERE CategoriaEstadoID = @CategoriaClienteID
      AND NombreEstado = N'Activo';

    IF NOT EXISTS (SELECT 1 FROM dbo.CategoriaEstado WHERE Nombre = N'Empleados')
        INSERT dbo.CategoriaEstado (DescripcionCategoria, Nombre)
        VALUES (N'Estado de empleados y técnicos', N'Empleados');

    DECLARE @CategoriaEmpleadosID INT =
        (SELECT CategoriaEstadoID FROM dbo.CategoriaEstado WHERE Nombre = N'Empleados');

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Estado
        WHERE CategoriaEstadoID = @CategoriaEmpleadosID
          AND NombreEstado = N'Activo'
    )
        INSERT dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
        VALUES (@CategoriaEmpleadosID, N'Activo', N'Empleado activo');

    SELECT @EstadoEmpleadoID = EstadoID
    FROM dbo.Estado
    WHERE CategoriaEstadoID = @CategoriaEmpleadosID
      AND NombreEstado = N'Activo';

    IF NOT EXISTS (SELECT 1 FROM dbo.CategoriaEstado WHERE Nombre = N'Servicios')
        INSERT dbo.CategoriaEstado (DescripcionCategoria, Nombre)
        VALUES (N'Estados aplicables a servicios', N'Servicios');

    SELECT @CategoriaServiciosID = CategoriaEstadoID
    FROM dbo.CategoriaEstado
    WHERE Nombre = N'Servicios';

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Estado
        WHERE CategoriaEstadoID = @CategoriaServiciosID
          AND NombreEstado = N'Activo'
    )
        INSERT dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
        VALUES (@CategoriaServiciosID, N'Activo', N'Servicio disponible');

    SELECT @EstadoServicioID = EstadoID
    FROM dbo.Estado
    WHERE CategoriaEstadoID = @CategoriaServiciosID
      AND NombreEstado = N'Activo';

    IF NOT EXISTS (SELECT 1 FROM dbo.CategoriaEstado WHERE Nombre = N'Ordenes')
        INSERT dbo.CategoriaEstado (DescripcionCategoria, Nombre)
        VALUES (N'Estados aplicables a órdenes de servicio', N'Ordenes');

    SELECT @CategoriaOrdenesID = CategoriaEstadoID
    FROM dbo.CategoriaEstado
    WHERE Nombre = N'Ordenes';

    DECLARE @EstadosOrden TABLE (NombreEstado NVARCHAR(200), Descripcion NVARCHAR(400));
    INSERT INTO @EstadosOrden (NombreEstado, Descripcion)
    VALUES
        (N'Pendiente', N'Orden creada y pendiente de asignación'),
        (N'Asignada', N'Orden asignada a un técnico'),
        (N'En progreso', N'Trabajo en ejecución'),
        (N'Reprogramada', N'Fecha de trabajo reprogramada'),
        (N'Finalizada', N'Trabajo completado');

    INSERT dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
    SELECT @CategoriaOrdenesID, e.NombreEstado, e.Descripcion
    FROM @EstadosOrden e
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Estado actual
        WHERE actual.CategoriaEstadoID = @CategoriaOrdenesID
          AND actual.NombreEstado = e.NombreEstado
    );

    SELECT @TipoClienteID = TipoClienteID
    FROM dbo.TipoCliente
    WHERE Descripcion COLLATE Latin1_General_CI_AI = N'Persona física';

    SELECT @TipoPagoID = TipoPagoID
    FROM dbo.TipoPago
    WHERE Descripcion COLLATE Latin1_General_CI_AI = N'Contado';

    IF NOT EXISTS (
        SELECT 1 FROM dbo.CategoriaServicio
        WHERE DescripcionCategoriaServicio = 'Servicios de demostracion'
    )
        INSERT dbo.CategoriaServicio (DescripcionCategoriaServicio)
        VALUES ('Servicios de demostracion');

    SELECT @CategoriaServicioID = CategoriaServicioID
    FROM dbo.CategoriaServicio
    WHERE DescripcionCategoriaServicio = 'Servicios de demostracion';

    IF @EstadoClienteID IS NULL OR @EstadoEmpleadoID IS NULL
       OR @EstadoServicioID IS NULL OR @CategoriaServicioID IS NULL
       OR @TipoClienteID IS NULL OR @TipoPagoID IS NULL
    BEGIN
        ;THROW 51005, N'No fue posible resolver los catálogos requeridos.', 1;
    END;

    DECLARE @Personas TABLE (
        Numero INT PRIMARY KEY,
        Cedula VARCHAR(20) NOT NULL,
        Nombre NVARCHAR(100) NOT NULL,
        Apellido1 NVARCHAR(100) NOT NULL,
        Apellido2 NVARCHAR(100) NOT NULL,
        Correo NVARCHAR(300) NOT NULL,
        Telefono VARCHAR(20) NOT NULL,
        Direccion NVARCHAR(300) NOT NULL
    );

    INSERT INTO @Personas
        (Numero, Cedula, Nombre, Apellido1, Apellido2, Correo, Telefono, Direccion)
    VALUES
        (1, '999990001', N'Ana', N'Prueba', N'Cliente Uno', N'cliente01@example.test', '88880001', N'Dirección de prueba 1, San José'),
        (2, '999990002', N'Luis', N'Prueba', N'Cliente Dos', N'cliente02@example.test', '88880002', N'Dirección de prueba 2, San José'),
        (3, '999990003', N'María', N'Prueba', N'Cliente Tres', N'cliente03@example.test', '88880003', N'Dirección de prueba 3, San José'),
        (4, '999990004', N'José', N'Prueba', N'Cliente Cuatro', N'cliente04@example.test', '88880004', N'Dirección de prueba 4, San José'),
        (5, '999990005', N'Sofía', N'Prueba', N'Cliente Cinco', N'cliente05@example.test', '88880005', N'Dirección de prueba 5, San José'),
        (6, '999990006', N'Carlos', N'Técnico', N'Uno', N'tecnico01@example.test', '88880006', N''),
        (7, '999990007', N'Daniela', N'Técnico', N'Dos', N'tecnico02@example.test', '88880007', N''),
        (8, '999990008', N'Andrés', N'Técnico', N'Tres', N'tecnico03@example.test', '88880008', N''),
        (9, '999990009', N'Valeria', N'Técnico', N'Cuatro', N'tecnico04@example.test', '88880009', N''),
        (10, '999990010', N'Jorge', N'Técnico', N'Cinco', N'tecnico05@example.test', '88880010', N'');

    INSERT dbo.Persona (Cedula, Nombre, Apellido1, Apellido2, EstadoID)
    SELECT Cedula, Nombre, Apellido1, Apellido2,
           CASE WHEN Numero <= 5 THEN @EstadoClienteID ELSE @EstadoEmpleadoID END
    FROM @Personas;

    INSERT dbo.Correo (TipoCorreo, Correo)
    SELECT N'Principal', Correo
    FROM @Personas;

    INSERT dbo.Telefono (NumeroTelefono, TipoNumero)
    SELECT Telefono, N'Principal'
    FROM @Personas;

    UPDATE persona
    SET persona.CorreoID = correo.CorreoID,
        persona.NumeroTelefono = telefono.NumeroTelefono
    FROM dbo.Persona persona
    JOIN @Personas demo ON demo.Cedula = persona.Cedula
    JOIN dbo.Correo correo ON correo.Correo = demo.Correo
    JOIN dbo.Telefono telefono ON telefono.NumeroTelefono = demo.Telefono
    WHERE persona.Cedula BETWEEN '999990001' AND '999990010';

    DECLARE @DistritoIDs TABLE (
        Numero INT PRIMARY KEY,
        DistritoID INT NOT NULL
    );

    INSERT INTO @DistritoIDs (Numero, DistritoID)
    SELECT TOP (5)
        ROW_NUMBER() OVER (ORDER BY DistritoID),
        DistritoID
    FROM dbo.Distrito
    ORDER BY DistritoID;

    DECLARE @i INT = 1;
    DECLARE @Cedula VARCHAR(20);
    DECLARE @DireccionID INT;
    WHILE @i <= 5
    BEGIN
        SET @Cedula = NULL;
        SET @DireccionID = NULL;

        SELECT @Cedula = Cedula
        FROM @Personas
        WHERE Numero = @i;

        INSERT dbo.Direccion (DistritoID, DireccionExacta)
        SELECT d.DistritoID, p.Direccion
        FROM @DistritoIDs d
        JOIN @Personas p ON p.Numero = d.Numero
        WHERE d.Numero = @i;
        SET @DireccionID = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.Cliente (TipoClienteID, Cedula, DireccionID, EstadoID, EmpresaID, TipoPagoID)
        VALUES (@TipoClienteID, @Cedula, @DireccionID, @EstadoClienteID, NULL, @TipoPagoID);

        SET @i += 1;
    END;

    WHILE @i <= 10
    BEGIN
        SET @Cedula = NULL;

        SELECT @Cedula = Cedula
        FROM @Personas
        WHERE Numero = @i;

        INSERT dbo.Empleado (Cedula, EstadoID, Salario)
        VALUES (@Cedula, @EstadoEmpleadoID, 0);

        SET @i += 1;
    END;

    DECLARE @ServiciosDemo TABLE (
        Numero INT PRIMARY KEY,
        Codigo NVARCHAR(30) NOT NULL,
        Nombre NVARCHAR(40) NOT NULL,
        Descripcion NVARCHAR(500) NOT NULL,
        Precio DECIMAL(18,2) NOT NULL,
        Minutos NVARCHAR(70) NOT NULL
    );

    INSERT INTO @ServiciosDemo
        (Numero, Codigo, Nombre, Descripcion, Precio, Minutos)
    VALUES
        (1, N'DEMO-SERV-001', N'Limpieza residencial', N'Servicio ficticio para pruebas locales.', 25000, N'120 minutos'),
        (2, N'DEMO-SERV-002', N'Limpieza profunda', N'Servicio ficticio para pruebas locales.', 42000, N'180 minutos'),
        (3, N'DEMO-SERV-003', N'Mantenimiento básico', N'Servicio ficticio para pruebas locales.', 30000, N'90 minutos'),
        (4, N'DEMO-SERV-004', N'Limpieza comercial', N'Servicio ficticio para pruebas locales.', 55000, N'240 minutos'),
        (5, N'DEMO-SERV-005', N'Inspección general', N'Servicio ficticio para pruebas locales.', 18000, N'60 minutos');

    INSERT dbo.Servicio
        (CategoriaServicioID, EstadoID, NombreServicio, DescripcionServicio,
         PrecioUnitarioEstimado, TiempoEstimado, Codigo, UnidadCobro, Impuesto)
    SELECT @CategoriaServicioID, @EstadoServicioID, Nombre, Descripcion,
           Precio, Minutos, Codigo, N'Servicio', 13
    FROM @ServiciosDemo;

    DECLARE @OrdenesDemo TABLE (
        Numero INT PRIMARY KEY,
        CedulaCliente VARCHAR(20) NOT NULL,
        CedulaTecnico VARCHAR(20) NOT NULL,
        CodigoServicio NVARCHAR(30) NOT NULL,
        Estado NVARCHAR(200) NOT NULL,
        Fecha DATE NOT NULL,
        Hora TIME(7) NOT NULL,
        Prioridad NVARCHAR(20) NOT NULL,
        Cantidad DECIMAL(18,2) NOT NULL,
        Observaciones NVARCHAR(500) NOT NULL
    );

    INSERT INTO @OrdenesDemo
        (Numero, CedulaCliente, CedulaTecnico, CodigoServicio, Estado,
         Fecha, Hora, Prioridad, Cantidad, Observaciones)
    VALUES
        (1, '999990001', '999990006', N'DEMO-SERV-001', N'Pendiente', DATEADD(DAY, 2, CONVERT(DATE, GETDATE())), '08:00', N'Normal', 1, N'Orden ficticia pendiente para pruebas.'),
        (2, '999990002', '999990007', N'DEMO-SERV-002', N'Asignada', DATEADD(DAY, 3, CONVERT(DATE, GETDATE())), '09:00', N'Alta', 1, N'Orden ficticia asignada para pruebas.'),
        (3, '999990003', '999990008', N'DEMO-SERV-003', N'En progreso', DATEADD(DAY, 1, CONVERT(DATE, GETDATE())), '10:00', N'Normal', 1, N'Orden ficticia en progreso para pruebas.'),
        (4, '999990004', '999990009', N'DEMO-SERV-004', N'Reprogramada', DATEADD(DAY, 4, CONVERT(DATE, GETDATE())), '11:00', N'Urgente', 1, N'Orden ficticia reprogramada para pruebas.'),
        (5, '999990005', '999990010', N'DEMO-SERV-005', N'Finalizada', DATEADD(DAY, -2, CONVERT(DATE, GETDATE())), '13:00', N'Normal', 1, N'Orden ficticia finalizada para pruebas.');

    SET @i = 1;
    DECLARE @OrdenID INT;
    DECLARE @OrdenUnitariaID INT;
    DECLARE @EstadoOrdenID INT;
    DECLARE @ClienteID INT;
    DECLARE @TecnicoID INT;
    DECLARE @ServicioID INT;
    DECLARE @MontoEstimado DECIMAL(18,2);
    DECLARE @NumeroOrden NVARCHAR(20);
    DECLARE @FechaOrden DATE;
    DECLARE @HoraOrden TIME(7);
    DECLARE @PrioridadOrden NVARCHAR(20);
    DECLARE @ObservacionesOrden NVARCHAR(500);
    DECLARE @CantidadServicio DECIMAL(18,2);

    WHILE @i <= 5
    BEGIN
        SET @EstadoOrdenID = NULL;
        SET @ClienteID = NULL;
        SET @DireccionID = NULL;
        SET @TecnicoID = NULL;
        SET @ServicioID = NULL;
        SET @MontoEstimado = NULL;

        SELECT
            @EstadoOrdenID = e.EstadoID,
            @ClienteID = c.ClienteID,
            @DireccionID = c.DireccionID,
            @TecnicoID = emp.EmpleadoID,
            @ServicioID = s.ServicoID,
            @FechaOrden = od.Fecha,
            @HoraOrden = od.Hora,
            @PrioridadOrden = od.Prioridad,
            @ObservacionesOrden = od.Observaciones,
            @CantidadServicio = od.Cantidad,
            @MontoEstimado = CONVERT(DECIMAL(18,2),
                ROUND(s.PrecioUnitarioEstimado * od.Cantidad * (1 + s.Impuesto / 100.0), 2))
        FROM @OrdenesDemo od
        JOIN dbo.Cliente c ON c.Cedula = od.CedulaCliente
        JOIN dbo.Empleado emp ON emp.Cedula = od.CedulaTecnico
        JOIN dbo.Servicio s ON s.Codigo = od.CodigoServicio
        JOIN dbo.CategoriaEstado ce ON ce.Nombre = N'Ordenes'
        JOIN dbo.Estado e ON e.CategoriaEstadoID = ce.CategoriaEstadoID
                         AND e.NombreEstado = od.Estado
        WHERE od.Numero = @i;

        IF @EstadoOrdenID IS NULL OR @ClienteID IS NULL OR @DireccionID IS NULL
           OR @TecnicoID IS NULL OR @ServicioID IS NULL
        BEGIN
            ;THROW 51006, N'Faltan datos relacionados para crear una de las órdenes de demostración.', 1;
        END;

        INSERT dbo.OrdenCompleta
            (EstadoID, Fecha, HoraInicio, Descripcion, ClienteID, EmpresaID,
             DireccionID, Prioridad, MontoEstimado)
        VALUES
            (@EstadoOrdenID, @FechaOrden, @HoraOrden, @ObservacionesOrden,
             @ClienteID, NULL, @DireccionID, @PrioridadOrden, @MontoEstimado);

        SET @OrdenID = CONVERT(INT, SCOPE_IDENTITY());
        SET @NumeroOrden = CONCAT(N'ORD-', RIGHT(CONCAT(N'000000', @OrdenID), 6));

        UPDATE dbo.OrdenCompleta
        SET NumeroOrden = @NumeroOrden
        WHERE OrdenCompletaID = @OrdenID;

        INSERT dbo.OrdenUnitaria
            (ServicioID, Fecha, Cantidad, PrecioUnitarioAplicado, ImpuestoAplicado)
        SELECT @ServicioID, @FechaOrden, @CantidadServicio,
               s.PrecioUnitarioEstimado, s.Impuesto
        FROM dbo.Servicio s
        WHERE s.ServicoID = @ServicioID;

        SET @OrdenUnitariaID = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.OrdenMedia (OrdenUnitariaID, OrdenCompletaID)
        VALUES (@OrdenUnitariaID, @OrdenID);

        INSERT dbo.TecnicoOrden (OrdenCompletaID, EmpleadoID)
        VALUES (@OrdenID, @TecnicoID);

        SET @i += 1;
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* Resumen para confirmar la carga en SSMS */
SELECT
    o.NumeroOrden,
    CONCAT(p.Nombre, N' ', p.Apellido1, N' ', p.Apellido2) AS Cliente,
    CONCAT(pt.Nombre, N' ', pt.Apellido1, N' ', pt.Apellido2) AS Tecnico,
    o.Fecha,
    e.NombreEstado AS Estado,
    o.MontoEstimado,
    s.NombreServicio AS Servicio,
    ou.Cantidad
FROM dbo.OrdenCompleta o
JOIN dbo.Cliente c ON c.ClienteID = o.ClienteID
JOIN dbo.Persona p ON p.Cedula = c.Cedula
JOIN dbo.Estado e ON e.EstadoID = o.EstadoID
JOIN dbo.TecnicoOrden tor ON tor.OrdenCompletaID = o.OrdenCompletaID
JOIN dbo.Empleado emp ON emp.EmpleadoID = tor.EmpleadoID
JOIN dbo.Persona pt ON pt.Cedula = emp.Cedula
JOIN dbo.OrdenMedia om ON om.OrdenCompletaID = o.OrdenCompletaID
JOIN dbo.OrdenUnitaria ou ON ou.OrdenUnitariaID = om.OrdenUnitariaID
JOIN dbo.Servicio s ON s.ServicoID = ou.ServicioID
WHERE c.Cedula BETWEEN '999990001' AND '999990005'
ORDER BY o.OrdenCompletaID;
GO
