USE CADISADB;
GO

INSERT INTO dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
SELECT 4, v.NombreEstado, v.Descripcion
FROM (VALUES
    ('Asignada', 'Orden asignada a un técnico'),
    ('En Proceso', 'Orden en ejecución'),
    ('Terminada', 'Trabajo terminado'),
    ('Cancelada', 'Orden cancelada'),
    ('Finalizada', 'Orden finalizada')
) AS v(NombreEstado, Descripcion)
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Estado e
    WHERE e.CategoriaEstadoID = 4
      AND e.NombreEstado = v.NombreEstado
);
GO

SELECT EstadoID, NombreEstado, Descripcion
FROM dbo.Estado
WHERE CategoriaEstadoID = 4
ORDER BY EstadoID;