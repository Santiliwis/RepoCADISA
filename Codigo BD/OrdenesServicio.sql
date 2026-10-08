USE CADISADB;
GO

/* =========================================================
   RM-04-01 - CREAR ÓRDENES DE SERVICIO

   Este script agrega los elementos necesarios para:
   - Número único de orden
   - Dirección del servicio
   - Prioridad
   - Monto estimado
   - Cantidad de cada servicio
   - Estado inicial Pendiente
   ========================================================= */


/* =========================================================
   1. NÚMERO ÚNICO DE ORDEN
   ========================================================= */

IF COL_LENGTH(
    'dbo.OrdenCompleta',
    'NumeroOrden'
) IS NULL
BEGIN
    ALTER TABLE dbo.OrdenCompleta
    ADD NumeroOrden NVARCHAR(20) NULL;
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UX_OrdenCompleta_NumeroOrden'
      AND object_id = OBJECT_ID('dbo.OrdenCompleta')
)
BEGIN
    CREATE UNIQUE INDEX UX_OrdenCompleta_NumeroOrden
    ON dbo.OrdenCompleta(NumeroOrden)
    WHERE NumeroOrden IS NOT NULL;
END;
GO


/* =========================================================
   2. DIRECCIÓN DE LA ORDEN
   ========================================================= */

IF COL_LENGTH(
    'dbo.OrdenCompleta',
    'DireccionID'
) IS NULL
BEGIN
    ALTER TABLE dbo.OrdenCompleta
    ADD DireccionID INT NULL;
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_OrdenCompleta_Direccion'
)
BEGIN
    ALTER TABLE dbo.OrdenCompleta
    ADD CONSTRAINT FK_OrdenCompleta_Direccion
        FOREIGN KEY (DireccionID)
        REFERENCES dbo.Direccion(DireccionID);
END;
GO


/* =========================================================
   3. PRIORIDAD
   ========================================================= */

IF COL_LENGTH(
    'dbo.OrdenCompleta',
    'Prioridad'
) IS NULL
BEGIN
    ALTER TABLE dbo.OrdenCompleta
    ADD Prioridad NVARCHAR(20) NULL;
END;
GO


/* =========================================================
   4. MONTO ESTIMADO
   ========================================================= */

IF COL_LENGTH(
    'dbo.OrdenCompleta',
    'MontoEstimado'
) IS NULL
BEGIN
    ALTER TABLE dbo.OrdenCompleta
    ADD MontoEstimado DECIMAL(18,2) NULL;
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_OrdenCompleta_MontoEstimado'
)
BEGIN
    ALTER TABLE dbo.OrdenCompleta
    ADD CONSTRAINT CK_OrdenCompleta_MontoEstimado
    CHECK
    (
        MontoEstimado IS NULL
        OR MontoEstimado >= 0
    );
END;
GO


/* =========================================================
   5. CANTIDAD DEL SERVICIO
   ========================================================= */

IF COL_LENGTH(
    'dbo.OrdenUnitaria',
    'Cantidad'
) IS NULL
BEGIN
    ALTER TABLE dbo.OrdenUnitaria
    ADD Cantidad DECIMAL(18,2) NULL;
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_OrdenUnitaria_Cantidad'
)
BEGIN
    ALTER TABLE dbo.OrdenUnitaria
    ADD CONSTRAINT CK_OrdenUnitaria_Cantidad
    CHECK
    (
        Cantidad IS NULL
        OR Cantidad > 0
    );
END;
GO


/* =========================================================
   6. CATEGORÍA DE ESTADOS PARA ÓRDENES
   ========================================================= */

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.CategoriaEstado
    WHERE Nombre = N'Ordenes'
)
BEGIN
    INSERT INTO dbo.CategoriaEstado
    (
        DescripcionCategoria,
        Nombre
    )
    VALUES
    (
        N'Estados aplicables a órdenes de servicio',
        N'Ordenes'
    );
END;
GO


/* =========================================================
   7. ESTADO INICIAL PENDIENTE
   ========================================================= */

DECLARE @CategoriaOrdenID INT;

SELECT @CategoriaOrdenID =
    CategoriaEstadoID
FROM dbo.CategoriaEstado
WHERE Nombre = N'Ordenes';


IF NOT EXISTS
(
    SELECT 1
    FROM dbo.Estado
    WHERE CategoriaEstadoID = @CategoriaOrdenID
      AND NombreEstado = N'Pendiente'
)
BEGIN
    INSERT INTO dbo.Estado
    (
        CategoriaEstadoID,
        NombreEstado,
        Descripcion
    )
    VALUES
    (
        @CategoriaOrdenID,
        N'Pendiente',
        N'Orden creada y pendiente de ejecución'
    );
END;
GO


/* =========================================================
   8. VERIFICACIÓN DE ORDEN COMPLETA
   ========================================================= */

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'OrdenCompleta'
ORDER BY ORDINAL_POSITION;
GO


/* =========================================================
   9. VERIFICACIÓN DE ORDEN UNITARIA
   ========================================================= */

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'OrdenUnitaria'
ORDER BY ORDINAL_POSITION;
GO


/* =========================================================
   10. VERIFICACIÓN DEL ESTADO PENDIENTE
   ========================================================= */

SELECT
    ce.CategoriaEstadoID,
    ce.Nombre AS Categoria,
    e.EstadoID,
    e.NombreEstado,
    e.Descripcion
FROM dbo.Estado e
INNER JOIN dbo.CategoriaEstado ce
    ON ce.CategoriaEstadoID =
       e.CategoriaEstadoID
WHERE ce.Nombre = N'Ordenes';
GO

GO

IF COL_LENGTH(
    'dbo.OrdenUnitaria',
    'PrecioUnitarioAplicado'
) IS NULL
BEGIN
    ALTER TABLE dbo.OrdenUnitaria
    ADD PrecioUnitarioAplicado DECIMAL(18,2) NULL;
END;
GO

IF COL_LENGTH(
    'dbo.OrdenUnitaria',
    'ImpuestoAplicado'
) IS NULL
BEGIN
    ALTER TABLE dbo.OrdenUnitaria
    ADD ImpuestoAplicado DECIMAL(5,2) NULL;
END;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'OrdenUnitaria'
ORDER BY ORDINAL_POSITION;
GO