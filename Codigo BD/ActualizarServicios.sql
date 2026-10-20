USE CADISADB;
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

UPDATE orden
SET
    PrecioUnitarioAplicado =
        servicio.PrecioUnitarioEstimado,

    ImpuestoAplicado =
        servicio.Impuesto
FROM dbo.OrdenUnitaria AS orden
INNER JOIN dbo.Servicio AS servicio
    ON servicio.ServicoID = orden.ServicioID
WHERE
    orden.ServicioID IS NOT NULL
    AND orden.PrecioUnitarioAplicado IS NULL;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name =
        'CK_OrdenUnitaria_PrecioUnitarioAplicado'
)
BEGIN
    ALTER TABLE dbo.OrdenUnitaria
    ADD CONSTRAINT
        CK_OrdenUnitaria_PrecioUnitarioAplicado
    CHECK
    (
        PrecioUnitarioAplicado IS NULL
        OR PrecioUnitarioAplicado >= 0
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE name =
        'CK_OrdenUnitaria_ImpuestoAplicado'
)
BEGIN
    ALTER TABLE dbo.OrdenUnitaria
    ADD CONSTRAINT
        CK_OrdenUnitaria_ImpuestoAplicado
    CHECK
    (
        ImpuestoAplicado IS NULL
        OR ImpuestoAplicado IN (0, 1, 2, 4, 13)
    );
END;
GO


CREATE OR ALTER TRIGGER
    dbo.TR_OrdenUnitaria_PreservarPrecioServicio
ON dbo.OrdenUnitaria
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE orden
    SET
        PrecioUnitarioAplicado =
            COALESCE(
                orden.PrecioUnitarioAplicado,
                servicio.PrecioUnitarioEstimado
            ),

        ImpuestoAplicado =
            COALESCE(
                orden.ImpuestoAplicado,
                servicio.Impuesto
            )
    FROM dbo.OrdenUnitaria AS orden
    INNER JOIN inserted AS nuevo
        ON nuevo.OrdenUnitariaID =
            orden.OrdenUnitariaID
    INNER JOIN dbo.Servicio AS servicio
        ON servicio.ServicoID =
            orden.ServicioID
    WHERE orden.ServicioID IS NOT NULL;
END;
GO