/*
  Estados de las órdenes de servicio (RM-04-01 a RM-04-05, RM-05-01).

  OrdenesServicio.sql solo crea «Pendiente». El resto de estados que usa la API
  (asignar técnico, reprogramar, agenda) existía únicamente si se cargaba el script demo.
  Este script los deja definidos en cualquier base. Se puede ejecutar varias veces.

  Uso (después de OrdenesServicio.sql):
    sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i "Codigo BD\2-Actualizaciones\06_EstadosOrdenes.sql"
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

IF NOT EXISTS (SELECT 1 FROM dbo.CategoriaEstado WHERE Nombre = N'Ordenes')
    INSERT INTO dbo.CategoriaEstado (DescripcionCategoria, Nombre)
    VALUES (N'Estados aplicables a órdenes de servicio', N'Ordenes');

DECLARE @CategoriaOrdenes INT = (SELECT CategoriaEstadoID FROM dbo.CategoriaEstado WHERE Nombre = N'Ordenes');

DECLARE @Estados TABLE (NombreEstado NVARCHAR(200) NOT NULL, Descripcion NVARCHAR(400) NOT NULL);
INSERT INTO @Estados (NombreEstado, Descripcion)
VALUES
    (N'Pendiente', N'Orden creada y pendiente de asignación'),
    (N'Asignada', N'Orden asignada a un técnico'),
    (N'En progreso', N'Trabajo en ejecución'),
    (N'Reprogramada', N'Fecha de trabajo reprogramada'),
    (N'Finalizada', N'Trabajo completado');

INSERT INTO dbo.Estado (CategoriaEstadoID, NombreEstado, Descripcion)
SELECT @CategoriaOrdenes, e.NombreEstado, e.Descripcion
FROM @Estados e
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Estado actual
    WHERE actual.CategoriaEstadoID = @CategoriaOrdenes
      AND actual.NombreEstado = e.NombreEstado);

COMMIT TRANSACTION;

SELECT e.EstadoID, e.NombreEstado
FROM dbo.Estado e
WHERE e.CategoriaEstadoID = @CategoriaOrdenes
ORDER BY e.EstadoID;
