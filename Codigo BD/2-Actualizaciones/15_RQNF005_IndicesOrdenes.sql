/*
  RQNF-005: índices para órdenes (RM-04-03, RM-04-05) y agenda (RM-05-01, RM-05-02).

  TecnicoOrden no tenía índices fuera de su clave primaria. El listado, el detalle,
  el filtro por técnico y la disponibilidad de la agenda la buscan por orden o por
  empleado, y la recorrían completa en cada consulta.

  Se puede ejecutar varias veces. Ejecutar sobre CADISADB con respaldo previo:
    sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i "Codigo BD\2-Actualizaciones\15_RQNF005_IndicesOrdenes.sql"
*/
SET NOCOUNT ON;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TecnicoOrden_OrdenCompletaID' AND object_id = OBJECT_ID('dbo.TecnicoOrden'))
    CREATE INDEX IX_TecnicoOrden_OrdenCompletaID ON dbo.TecnicoOrden (OrdenCompletaID) INCLUDE (EmpleadoID);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TecnicoOrden_EmpleadoID' AND object_id = OBJECT_ID('dbo.TecnicoOrden'))
    CREATE INDEX IX_TecnicoOrden_EmpleadoID ON dbo.TecnicoOrden (EmpleadoID) INCLUDE (OrdenCompletaID);

SELECT name AS IndiceCreado
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.TecnicoOrden') AND name LIKE 'IX_TecnicoOrden_%';
