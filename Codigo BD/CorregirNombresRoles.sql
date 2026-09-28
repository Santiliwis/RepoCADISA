USE CADISADB;
GO

SET XACT_ABORT ON;
GO

BEGIN TRANSACTION;

UPDATE dbo.Roles
SET Descripcion = N'T' + NCHAR(233) + N'cnico'
WHERE Descripcion =
    N'T' + NCHAR(195) + NCHAR(169) + N'cnico';

UPDATE dbo.Roles
SET Descripcion = N'Facturaci' + NCHAR(243) + N'n'
WHERE Descripcion =
    N'Facturaci' + NCHAR(195) + NCHAR(179) + N'n';

COMMIT TRANSACTION;
GO

SELECT RolID, Descripcion
FROM dbo.Roles;
