-- Ejecutar una vez sobre una CADISADB existente; el script se puede repetir.
USE CADISADB;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF COL_LENGTH('dbo.Usuario', 'Correo') IS NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Usuario)
        THROW 51000, 'Hay usuarios existentes: acordar la conversión de sus datos antes de añadir credenciales.', 1;

    ALTER TABLE dbo.Usuario ADD
        Nombre NVARCHAR(150) NULL,
        Correo NVARCHAR(254) NULL,
        PasswordHash NVARCHAR(500) NULL;
    ALTER TABLE dbo.Usuario ALTER COLUMN Nombre NVARCHAR(150) NOT NULL;
    ALTER TABLE dbo.Usuario ALTER COLUMN Correo NVARCHAR(254) NOT NULL;
END;
GO

IF COL_LENGTH('dbo.Usuario', 'CorreoNormalizado') IS NULL
    ALTER TABLE dbo.Usuario ADD CorreoNormalizado AS UPPER(LTRIM(RTRIM(Correo))) PERSISTED;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Usuario_CorreoNormalizado' AND object_id = OBJECT_ID('dbo.Usuario'))
    CREATE UNIQUE INDEX UX_Usuario_CorreoNormalizado ON dbo.Usuario(CorreoNormalizado);
GO

IF OBJECT_ID('dbo.ActivacionUsuario', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ActivacionUsuario
    (
        ActivacionUsuarioID INT IDENTITY(1,1) PRIMARY KEY,
        UsuarioID INT NOT NULL,
        TokenHash CHAR(64) NOT NULL,
        ExpiraUtc DATETIME2 NOT NULL,
        UsadoUtc DATETIME2 NULL,
        CONSTRAINT FK_ActivacionUsuario_Usuario FOREIGN KEY (UsuarioID) REFERENCES dbo.Usuario(UsuarioID)
    );
    CREATE UNIQUE INDEX UX_ActivacionUsuario_TokenHash ON dbo.ActivacionUsuario(TokenHash);
END;
GO

IF OBJECT_ID('dbo.BitacoraSeguridad', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.BitacoraSeguridad
    (
        BitacoraSeguridadID BIGINT IDENTITY(1,1) PRIMARY KEY,
        UsuarioID INT NULL,
        CorreoIntentado NVARCHAR(254) NULL,
        ActorUsuarioID INT NULL,
        Evento NVARCHAR(50) NOT NULL,
        Detalle NVARCHAR(200) NULL,
        FechaUtc DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_BitacoraSeguridad_Usuario FOREIGN KEY (UsuarioID) REFERENCES dbo.Usuario(UsuarioID),
        CONSTRAINT FK_BitacoraSeguridad_Actor FOREIGN KEY (ActorUsuarioID) REFERENCES dbo.Usuario(UsuarioID)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.CategoriaEstado WHERE Nombre = N'Acceso')
    INSERT INTO dbo.CategoriaEstado(DescripcionCategoria, Nombre)
    VALUES (N'Estados de cuentas de usuario', N'Acceso');

INSERT INTO dbo.Estado(CategoriaEstadoID, NombreEstado)
SELECT c.CategoriaEstadoID, v.NombreEstado
FROM dbo.CategoriaEstado c
CROSS JOIN (VALUES (N'Pendiente'), (N'Activo'), (N'Inactivo')) v(NombreEstado)
WHERE c.Nombre = N'Acceso'
  AND NOT EXISTS (SELECT 1 FROM dbo.Estado e WHERE e.CategoriaEstadoID = c.CategoriaEstadoID AND e.NombreEstado = v.NombreEstado);

INSERT INTO dbo.Roles(Descripcion)
SELECT v.Descripcion
FROM (VALUES (N'Administrador'), (N'Operaciones'), (N'Técnico'), (N'Gerente'), (N'Facturación')) v(Descripcion)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Roles r WHERE r.Descripcion = v.Descripcion);
GO
