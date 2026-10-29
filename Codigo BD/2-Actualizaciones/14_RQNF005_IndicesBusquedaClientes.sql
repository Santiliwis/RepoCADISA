/*
  RQNF-005: índices para la búsqueda de clientes (RM-02-03).

  La búsqueda exacta compara por igualdad la cédula, el teléfono y el correo. Sin estos
  índices recorre todas las filas. Persona.Cedula ya es la clave primaria.
  No se indexan Cliente.Cedula ni Cliente.EmpresaID: en la medición hicieron más lentas
  las búsquedas amplias (búsqueda fila por fila sobre miles de coincidencias).

  Se puede ejecutar varias veces. Ejecutar sobre CADISADB con respaldo previo:
    sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB -i "Codigo BD\2-Actualizaciones\14_RQNF005_IndicesBusquedaClientes.sql"
*/
SET NOCOUNT ON;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Correo_Correo' AND object_id = OBJECT_ID('dbo.Correo'))
    CREATE INDEX IX_Correo_Correo ON dbo.Correo (Correo);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Persona_NumeroTelefono' AND object_id = OBJECT_ID('dbo.Persona'))
    CREATE INDEX IX_Persona_NumeroTelefono ON dbo.Persona (NumeroTelefono);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Persona_CorreoID' AND object_id = OBJECT_ID('dbo.Persona'))
    CREATE INDEX IX_Persona_CorreoID ON dbo.Persona (CorreoID);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Empresa_Cedula' AND object_id = OBJECT_ID('dbo.Empresa'))
    CREATE INDEX IX_Empresa_Cedula ON dbo.Empresa (Cedula);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Empresa_NumeroTelefono' AND object_id = OBJECT_ID('dbo.Empresa'))
    CREATE INDEX IX_Empresa_NumeroTelefono ON dbo.Empresa (NumeroTelefono);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Empresa_CorreoID' AND object_id = OBJECT_ID('dbo.Empresa'))
    CREATE INDEX IX_Empresa_CorreoID ON dbo.Empresa (CorreoID);

SELECT OBJECT_NAME(object_id) AS Tabla, name AS Indice
FROM sys.indexes
WHERE name LIKE 'IX[_]%' AND OBJECT_NAME(object_id) IN ('Correo', 'Persona', 'Empresa', 'Cliente')
ORDER BY Tabla, Indice;
