USE CADISADB;
GO

-- La categoría se busca por nombre: su ID puede cambiar entre bases.
DECLARE @CategoriaOrdenes INT = (
    SELECT CategoriaEstadoID FROM dbo.CategoriaEstado WHERE Nombre = N'Ordenes'
);

IF NOT EXISTS (
    SELECT 1
    FROM dbo.Estado
    WHERE NombreEstado = N'Reprogramada'
      AND CategoriaEstadoID = @CategoriaOrdenes
)
BEGIN
    INSERT INTO dbo.Estado
        (NombreEstado, CategoriaEstadoID)
    VALUES
        (N'Reprogramada', @CategoriaOrdenes);
END;

SELECT *
FROM dbo.Estado
WHERE CategoriaEstadoID = @CategoriaOrdenes;
GO
