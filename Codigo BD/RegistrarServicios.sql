USE CADISADB;
GO

/* Agregar código del servicio */
IF COL_LENGTH('dbo.Servicio', 'Codigo') IS NULL
BEGIN
    ALTER TABLE dbo.Servicio
    ADD Codigo NVARCHAR(30) NULL;
END;
GO


/* Asignar código a servicios existentes */
UPDATE dbo.Servicio
SET Codigo = 'SERV-' + CAST(ServicoID AS VARCHAR(20))
WHERE Codigo IS NULL
   OR LTRIM(RTRIM(Codigo)) = '';
GO


/* Código obligatorio (solo la primera vez: después lo usa UX_Servicio_Codigo) */
IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Servicio')
      AND name = 'Codigo'
      AND is_nullable = 1
)
BEGIN
    ALTER TABLE dbo.Servicio
    ALTER COLUMN Codigo NVARCHAR(30) NOT NULL;
END;
GO


/* Agregar unidad de cobro */
IF COL_LENGTH('dbo.Servicio', 'UnidadCobro') IS NULL
BEGIN
    ALTER TABLE dbo.Servicio
    ADD UnidadCobro NVARCHAR(50) NULL;
END;
GO


/* Valor para registros existentes */
UPDATE dbo.Servicio
SET UnidadCobro = 'Servicio'
WHERE UnidadCobro IS NULL
   OR LTRIM(RTRIM(UnidadCobro)) = '';
GO


IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Servicio')
      AND name = 'UnidadCobro'
      AND is_nullable = 1
)
BEGIN
    ALTER TABLE dbo.Servicio
    ALTER COLUMN UnidadCobro NVARCHAR(50) NOT NULL;
END;
GO


/* Agregar impuesto */
IF COL_LENGTH('dbo.Servicio', 'Impuesto') IS NULL
BEGIN
    ALTER TABLE dbo.Servicio
    ADD Impuesto DECIMAL(5,2) NOT NULL
        CONSTRAINT DF_Servicio_Impuesto DEFAULT 0;
END;
GO


/* Evitar códigos duplicados */
IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UX_Servicio_Codigo'
      AND object_id = OBJECT_ID('dbo.Servicio')
)
BEGIN
    CREATE UNIQUE INDEX UX_Servicio_Codigo
    ON dbo.Servicio(Codigo);
END;
GO


/* Evitar precios negativos */
IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_Servicio_PrecioBase'
)
BEGIN
    ALTER TABLE dbo.Servicio
    ADD CONSTRAINT CK_Servicio_PrecioBase
    CHECK (PrecioUnitarioEstimado >= 0);
END;
GO


/* Validar impuestos permitidos */
IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_Servicio_Impuesto'
)
BEGIN
    ALTER TABLE dbo.Servicio
    ADD CONSTRAINT CK_Servicio_Impuesto
    CHECK (Impuesto IN (0, 1, 2, 4, 13));
END;
GO

/* =========================================================
   Catálogos para Servicios
   ========================================================= */

/* Crear categoría de estado Servicios */
IF NOT EXISTS
(
    SELECT 1
    FROM dbo.CategoriaEstado
    WHERE Nombre = 'Servicios'
)
BEGIN
    INSERT INTO dbo.CategoriaEstado (Nombre)
    VALUES ('Servicios');
END;
GO


/* Crear estado Activo para Servicios */
IF NOT EXISTS
(
    SELECT 1
    FROM dbo.Estado e
    INNER JOIN dbo.CategoriaEstado ce
        ON e.CategoriaEstadoID = ce.CategoriaEstadoID
    WHERE ce.Nombre = 'Servicios'
      AND e.NombreEstado = 'Activo'
)
BEGIN
    INSERT INTO dbo.Estado
    (
        NombreEstado,
        CategoriaEstadoID
    )
    SELECT
        'Activo',
        CategoriaEstadoID
    FROM dbo.CategoriaEstado
    WHERE Nombre = 'Servicios';
END;
GO


/* Crear estado Inactivo para Servicios */
IF NOT EXISTS
(
    SELECT 1
    FROM dbo.Estado e
    INNER JOIN dbo.CategoriaEstado ce
        ON e.CategoriaEstadoID = ce.CategoriaEstadoID
    WHERE ce.Nombre = 'Servicios'
      AND e.NombreEstado = 'Inactivo'
)
BEGIN
    INSERT INTO dbo.Estado
    (
        NombreEstado,
        CategoriaEstadoID
    )
    SELECT
        'Inactivo',
        CategoriaEstadoID
    FROM dbo.CategoriaEstado
    WHERE Nombre = 'Servicios';
END;
GO


/* Categoría inicial para servicios de limpieza */
IF NOT EXISTS
(
    SELECT 1
    FROM dbo.CategoriaServicio
    WHERE DescripcionCategoriaServicio = 'Limpieza'
)
BEGIN
    INSERT INTO dbo.CategoriaServicio
    (
        DescripcionCategoriaServicio
    )
    VALUES
    (
        'Limpieza'
    );
END;
GO