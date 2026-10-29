USE CADISADB;
GO

IF NOT EXISTS (
    SELECT 1
    FROM dbo.Estado
    WHERE NombreEstado = 'Reprogramada'
      AND CategoriaEstadoID = 4
)
BEGIN
    INSERT INTO dbo.Estado
        (NombreEstado, CategoriaEstadoID)
    VALUES
        ('Reprogramada', 4);
END;
GO

SELECT *
FROM dbo.Estado
WHERE CategoriaEstadoID = 4;