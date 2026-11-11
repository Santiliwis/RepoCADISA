USE CADISADB;
GO

-- La categoría se busca por nombre: su ID puede cambiar entre bases.
DECLARE @CategoriaOrdenes INT = (
    SELECT CategoriaEstadoID FROM dbo.CategoriaEstado WHERE Nombre = N'Ordenes'
);

INSERT INTO dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
SELECT @CategoriaOrdenes, v.NombreEstado, v.Descripcion
FROM (VALUES
    (N'Asignada', N'Orden asignada a un técnico'),
    (N'En Proceso', N'Orden en ejecución'),
    (N'Terminada', N'Trabajo terminado'),
    (N'Cancelada', N'Orden cancelada'),
    (N'Finalizada', N'Orden finalizada')
) AS v(NombreEstado, Descripcion)
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Estado e
    WHERE e.CategoriaEstadoID = @CategoriaOrdenes
      AND e.NombreEstado = v.NombreEstado
);

SELECT EstadoID, NombreEstado, Descripcion
FROM dbo.Estado
WHERE CategoriaEstadoID = @CategoriaOrdenes
ORDER BY EstadoID;
GO
