/*
    Datos ficticios del Sprint 3 para desarrollo local y demostraciones.
    Requiere Demo_5Clientes_5Tecnicos_5Ordenes.sql (clientes 999990001-5, técnicos
    999990006-10 y servicios DEMO-SERV-001 a 005).

    Agrega 11 órdenes con fechas relativas al día en que se ejecuta:
      - 6 Asignadas en los próximos días: llenan el calendario de la Agenda;
      - 5 Finalizadas recientes: para facturar (Cargar-DatosSprint3.ps1 genera
        facturas y pagos de tres de ellas por la API).

    No ejecutar en producción. Rechaza una segunda carga para no duplicar.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE Cedula = '999990001')
BEGIN
    ;THROW 51010, N'Primero ejecute Demo_5Clientes_5Tecnicos_5Ordenes.sql.', 1;
END;

IF EXISTS (SELECT 1 FROM dbo.OrdenCompleta WHERE Descripcion LIKE N'[[]Demo Sprint 3]%')
BEGIN
    ;THROW 51011, N'Los datos del Sprint 3 ya están cargados en esta base.', 1;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @Hoy DATE = CONVERT(DATE, GETDATE());

    DECLARE @Ordenes TABLE (
        Numero INT PRIMARY KEY,
        CedulaCliente VARCHAR(20) NOT NULL,
        CedulaTecnico VARCHAR(20) NOT NULL,
        CodigoServicio NVARCHAR(30) NOT NULL,
        Estado NVARCHAR(200) NOT NULL,
        Dias INT NOT NULL,
        Hora TIME(7) NOT NULL,
        Prioridad NVARCHAR(20) NOT NULL,
        Cantidad DECIMAL(18,2) NOT NULL,
        Observaciones NVARCHAR(500) NOT NULL
    );

    INSERT INTO @Ordenes VALUES
        -- Asignadas: calendario de la semana
        (1,  '999990003', '999990006', N'DEMO-SERV-001', N'Asignada',    1, '08:00', N'Normal',  1, N'[Demo Sprint 3] Limpieza semanal de apartamento.'),
        (2,  '999990004', '999990007', N'DEMO-SERV-004', N'Asignada',    1, '13:00', N'Alta',    1, N'[Demo Sprint 3] Limpieza de local comercial antes de apertura.'),
        (3,  '999990005', '999990008', N'DEMO-SERV-002', N'Asignada',    2, '09:00', N'Normal',  1, N'[Demo Sprint 3] Limpieza profunda de cocina y baños.'),
        (4,  '999990001', '999990009', N'DEMO-SERV-003', N'Asignada',    2, '14:00', N'Normal',  2, N'[Demo Sprint 3] Mantenimiento de dos oficinas.'),
        (5,  '999990002', '999990010', N'DEMO-SERV-005', N'Asignada',    3, '10:00', N'Baja',    1, N'[Demo Sprint 3] Inspección general posterior a remodelación.'),
        (6,  '999990003', '999990006', N'DEMO-SERV-002', N'Asignada',    4, '15:00', N'Urgente', 1, N'[Demo Sprint 3] Limpieza profunda por mudanza.'),
        -- Finalizadas: facturación y cobro
        (7,  '999990001', '999990007', N'DEMO-SERV-002', N'Finalizada', -2, '09:00', N'Normal',  1, N'[Demo Sprint 3] Limpieza profunda terminada y pagada.'),
        (8,  '999990002', '999990008', N'DEMO-SERV-004', N'Finalizada', -1, '10:00', N'Alta',    1, N'[Demo Sprint 3] Limpieza comercial con abono.'),
        (9,  '999990004', '999990009', N'DEMO-SERV-001', N'Finalizada', -1, '14:00', N'Normal',  2, N'[Demo Sprint 3] Limpieza residencial pendiente de cobro.'),
        (10, '999990005', '999990010', N'DEMO-SERV-003', N'Finalizada',  0, '08:00', N'Normal',  1, N'[Demo Sprint 3] Mantenimiento listo para facturar.'),
        (11, '999990003', '999990006', N'DEMO-SERV-005', N'Finalizada',  0, '13:00', N'Normal',  1, N'[Demo Sprint 3] Inspección lista para facturar.');

    DECLARE @i INT = 1;
    DECLARE @OrdenID INT, @OrdenUnitariaID INT, @EstadoID INT, @ClienteID INT, @DireccionID INT,
            @TecnicoID INT, @ServicioID INT, @Monto DECIMAL(18,2), @Fecha DATE, @Hora TIME(7),
            @Prioridad NVARCHAR(20), @Observaciones NVARCHAR(500), @Cantidad DECIMAL(18,2);

    WHILE @i <= 11
    BEGIN
        SELECT @EstadoID = NULL, @ClienteID = NULL, @DireccionID = NULL, @TecnicoID = NULL, @ServicioID = NULL;

        SELECT
            @EstadoID = e.EstadoID,
            @ClienteID = c.ClienteID,
            @DireccionID = c.DireccionID,
            @TecnicoID = emp.EmpleadoID,
            @ServicioID = s.ServicoID,
            @Fecha = DATEADD(DAY, od.Dias, @Hoy),
            @Hora = od.Hora,
            @Prioridad = od.Prioridad,
            @Observaciones = od.Observaciones,
            @Cantidad = od.Cantidad,
            @Monto = CONVERT(DECIMAL(18,2), ROUND(s.PrecioUnitarioEstimado * od.Cantidad * (1 + s.Impuesto / 100.0), 2))
        FROM @Ordenes od
        JOIN dbo.Cliente c ON c.Cedula = od.CedulaCliente
        JOIN dbo.Empleado emp ON emp.Cedula = od.CedulaTecnico
        JOIN dbo.Servicio s ON s.Codigo = od.CodigoServicio
        JOIN dbo.CategoriaEstado ce ON ce.Nombre = N'Ordenes'
        JOIN dbo.Estado e ON e.CategoriaEstadoID = ce.CategoriaEstadoID AND e.NombreEstado = od.Estado
        WHERE od.Numero = @i;

        IF @EstadoID IS NULL OR @ClienteID IS NULL OR @DireccionID IS NULL OR @TecnicoID IS NULL OR @ServicioID IS NULL
        BEGIN
            ;THROW 51012, N'Faltan datos relacionados para una de las órdenes del Sprint 3.', 1;
        END;

        INSERT dbo.OrdenCompleta (EstadoID, Fecha, HoraInicio, Descripcion, ClienteID, EmpresaID, DireccionID, Prioridad, MontoEstimado)
        VALUES (@EstadoID, @Fecha, @Hora, @Observaciones, @ClienteID, NULL, @DireccionID, @Prioridad, @Monto);

        SET @OrdenID = CONVERT(INT, SCOPE_IDENTITY());
        UPDATE dbo.OrdenCompleta
        SET NumeroOrden = CONCAT(N'ORD-', RIGHT(CONCAT(N'000000', @OrdenID), 6))
        WHERE OrdenCompletaID = @OrdenID;

        INSERT dbo.OrdenUnitaria (ServicioID, Fecha, Cantidad, PrecioUnitarioAplicado, ImpuestoAplicado)
        SELECT @ServicioID, @Fecha, @Cantidad, s.PrecioUnitarioEstimado, s.Impuesto
        FROM dbo.Servicio s WHERE s.ServicoID = @ServicioID;

        SET @OrdenUnitariaID = CONVERT(INT, SCOPE_IDENTITY());
        INSERT dbo.OrdenMedia (OrdenUnitariaID, OrdenCompletaID) VALUES (@OrdenUnitariaID, @OrdenID);
        INSERT dbo.TecnicoOrden (OrdenCompletaID, EmpleadoID) VALUES (@OrdenID, @TecnicoID);

        SET @i += 1;
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

SELECT o.NumeroOrden, o.Fecha, o.HoraInicio, e.NombreEstado AS Estado, o.MontoEstimado, o.Descripcion
FROM dbo.OrdenCompleta o
JOIN dbo.Estado e ON e.EstadoID = o.EstadoID
WHERE o.Descripcion LIKE N'[[]Demo Sprint 3]%'
ORDER BY o.Fecha, o.HoraInicio;
GO
