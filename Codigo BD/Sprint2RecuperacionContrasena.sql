-- Ejecutar una vez sobre una CADISADB existente; el script se puede repetir.
USE CADISADB;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF OBJECT_ID('dbo.RecuperacionContrasena', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.RecuperacionContrasena
    (
        RecuperacionContrasenaID INT IDENTITY(1,1) PRIMARY KEY,
        UsuarioID INT NOT NULL,
        TokenHash CHAR(64) NOT NULL,
        ExpiraUtc DATETIME2 NOT NULL,
        UsadoUtc DATETIME2 NULL,
        CONSTRAINT FK_RecuperacionContrasena_Usuario FOREIGN KEY (UsuarioID) REFERENCES dbo.Usuario(UsuarioID)
    );
    CREATE UNIQUE INDEX UX_RecuperacionContrasena_TokenHash ON dbo.RecuperacionContrasena(TokenHash);
END;
GO
