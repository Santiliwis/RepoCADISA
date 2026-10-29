
USE CADISADB;
GO

SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @CategoriaID INT;

    SELECT @CategoriaID = CategoriaEstadoID
    FROM dbo.CategoriaEstado WITH (UPDLOCK, HOLDLOCK)
    WHERE Nombre = 'Empleados';

    IF @CategoriaID IS NULL
    BEGIN
        INSERT INTO dbo.CategoriaEstado
            (Nombre, DescripcionCategoria)
        VALUES
            ('Empleados', 'Estados aplicables a empleados');

        SET @CategoriaID = CONVERT(INT, SCOPE_IDENTITY());
    END;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Estado WITH (UPDLOCK, HOLDLOCK)
        WHERE CategoriaEstadoID = @CategoriaID
          AND NombreEstado = 'Activo'
    )
    BEGIN
        INSERT INTO dbo.Estado
            (NombreEstado, CategoriaEstadoID)
        VALUES ('Activo', @CategoriaID);
    END;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Estado WITH (UPDLOCK, HOLDLOCK)
        WHERE CategoriaEstadoID = @CategoriaID
          AND NombreEstado = 'Inactivo'
    )
    BEGIN
        INSERT INTO dbo.Estado
            (NombreEstado, CategoriaEstadoID)
        VALUES ('Inactivo', @CategoriaID);
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

SELECT
    e.EstadoID,
    e.NombreEstado,
    c.Nombre AS Categoria
FROM dbo.Estado AS e
INNER JOIN dbo.CategoriaEstado AS c
    ON e.CategoriaEstadoID = c.CategoriaEstadoID
WHERE c.Nombre = 'Empleados';
GO
