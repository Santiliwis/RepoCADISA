/*
  RM-10-02: estado correcto de los clientes.

  Hasta ahora, el registro de clientes guardaba EstadoID = 1, que es «Pendiente» de la
  categoría Acceso (usuarios), y no «Activo» de la categoría Cliente. Esos clientes se
  veían como «Pendiente» y no se podían activar ni desactivar.

  Este script pasa a «Activo» (categoría Cliente) a todo cliente, persona cliente o empresa
  cuyo estado no pertenezca a la categoría Cliente. No toca a los que ya están Activos o
  Inactivos ni a las personas que son empleados.

  Se puede ejecutar varias veces. Ejecutar sobre CADISADB con respaldo previo:
    sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i "Codigo BD\2-Actualizaciones\19_RM-10-02_EstadoClientes.sql"
*/
USE CADISADB;
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @CategoriaCliente INT = (
    SELECT CategoriaEstadoID FROM dbo.CategoriaEstado WHERE Nombre = N'Cliente'
);

DECLARE @ClienteActivo INT = (
    SELECT EstadoID FROM dbo.Estado
    WHERE CategoriaEstadoID = @CategoriaCliente AND NombreEstado = N'Activo'
);

IF @ClienteActivo IS NULL
BEGIN
    ;THROW 51019, N'Falta el estado Activo de la categoría Cliente.', 1;
END;

UPDATE c SET EstadoID = @ClienteActivo
FROM dbo.Cliente c
WHERE c.EstadoID IS NULL
   OR NOT EXISTS (SELECT 1 FROM dbo.Estado e WHERE e.EstadoID = c.EstadoID AND e.CategoriaEstadoID = @CategoriaCliente);

UPDATE p SET EstadoID = @ClienteActivo
FROM dbo.Persona p
WHERE EXISTS (SELECT 1 FROM dbo.Cliente c WHERE c.Cedula = p.Cedula)
  AND NOT EXISTS (SELECT 1 FROM dbo.Empleado em WHERE em.Cedula = p.Cedula)
  AND (p.EstadoID IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Estado e WHERE e.EstadoID = p.EstadoID AND e.CategoriaEstadoID = @CategoriaCliente));

UPDATE em SET EstadoID = @ClienteActivo
FROM dbo.Empresa em
WHERE em.EstadoID IS NULL
   OR NOT EXISTS (SELECT 1 FROM dbo.Estado e WHERE e.EstadoID = em.EstadoID AND e.CategoriaEstadoID = @CategoriaCliente);

COMMIT TRANSACTION;
