/*
  RM-06-02: un solo nombre para el trabajo en ejecución.

  06_EstadosOrdenes.sql crea «En Proceso», que es el estado que usan el técnico
  (Iniciar trabajo) y «Modificar orden». Las bases creadas antes de ese cambio, y los
  datos demo anteriores, tienen «En progreso». Con los dos estados, una orden en
  «En progreso» no aparece en «Mi agenda» y el técnico no puede finalizarla.

  Este script pasa todo lo que apunta a «En progreso» (órdenes, historial y cualquier
  otra tabla con clave foránea a Estado) a «En Proceso» y después borra «En progreso».

  Se puede ejecutar varias veces. Ejecutar sobre CADISADB con respaldo previo:
    sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i "Codigo BD\2-Actualizaciones\18_UnificarEstadoEnProceso.sql"
*/
USE CADISADB;
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @CategoriaOrdenes INT = (
    SELECT CategoriaEstadoID FROM dbo.CategoriaEstado WHERE Nombre = N'Ordenes'
);

DECLARE @EnProgreso INT = (
    SELECT EstadoID FROM dbo.Estado
    WHERE CategoriaEstadoID = @CategoriaOrdenes AND NombreEstado = N'En progreso'
      COLLATE Latin1_General_CS_AS
);

IF @EnProgreso IS NOT NULL
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM dbo.Estado
        WHERE CategoriaEstadoID = @CategoriaOrdenes
          AND NombreEstado = N'En Proceso' COLLATE Latin1_General_CS_AS
    )
        INSERT INTO dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
        VALUES (@CategoriaOrdenes, N'En Proceso', N'Trabajo en ejecución');

    DECLARE @EnProceso INT = (
        SELECT EstadoID FROM dbo.Estado
        WHERE CategoriaEstadoID = @CategoriaOrdenes
          AND NombreEstado = N'En Proceso' COLLATE Latin1_General_CS_AS
    );

    -- Todas las columnas con clave foránea a Estado.EstadoID.
    DECLARE @sql NVARCHAR(MAX) = N'';
    SELECT @sql += N'UPDATE ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) + N'.' + QUOTENAME(t.name)
        + N' SET ' + QUOTENAME(c.name) + N' = @nuevo WHERE ' + QUOTENAME(c.name) + N' = @viejo;'
        + NCHAR(10)
    FROM sys.foreign_keys f
    JOIN sys.foreign_key_columns fc ON fc.constraint_object_id = f.object_id
    JOIN sys.tables t ON t.object_id = fc.parent_object_id
    JOIN sys.columns c ON c.object_id = fc.parent_object_id AND c.column_id = fc.parent_column_id
    WHERE f.referenced_object_id = OBJECT_ID(N'dbo.Estado');

    EXEC sys.sp_executesql @sql, N'@nuevo INT, @viejo INT', @nuevo = @EnProceso, @viejo = @EnProgreso;

    DELETE FROM dbo.Estado WHERE EstadoID = @EnProgreso;
END;

COMMIT TRANSACTION;
