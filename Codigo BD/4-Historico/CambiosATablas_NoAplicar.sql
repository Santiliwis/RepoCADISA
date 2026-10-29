/*
  NO EJECUTAR. Se conserva como referencia.
  Propuesta de cambios al esquema (antes "Codigo BD/Cambios a Tablas") que no se aplicó:
  CrearBaseDatos.sql y los scripts de 2-Actualizaciones no la incluyen, y la API usa columnas
  que este script elimina (por ejemplo Persona.CorreoID).
*/

USE CADISADB;
GO


-- Las credenciales de Usuario se gestionan con PasswordHash en Sprint1Seguridad.sql.

/* =========================================================
   1. DISTRITO
   =========================================================
   Corregir FK para que use CantonID
*/

ALTER TABLE Distrito
DROP CONSTRAINT FK_Distrito_Canton;
GO

ALTER TABLE Distrito
ADD CONSTRAINT FK_Distrito_Canton
    FOREIGN KEY (CantonID)
    REFERENCES Canton(CantonID);
GO


/* =========================================================
   2. PERSONA
   =========================================================
   El nuevo diseño elimina:
      - CorreoID
      - EstadoID



ALTER TABLE Persona
DROP CONSTRAINT FK_Persona_Correo;
GO

ALTER TABLE Persona
DROP CONSTRAINT FK_Persona_Estado;
GO



ALTER TABLE Persona
DROP COLUMN CorreoID;
GO

ALTER TABLE Persona
DROP COLUMN EstadoID;
GO


/* =========================================================
   3. EMPRESA
   =========================================================
   El nuevo diseño elimina:
      - CantonID
      - NumeroTelefono
      - DireccionID

   Se mantienen:
      - EmpresaID
      - TipoClienteID
      - EstadoID
*/

ALTER TABLE Empresa
DROP CONSTRAINT FK_Empresa_Canton;
GO

ALTER TABLE Empresa
DROP CONSTRAINT FK_Empresa_Telefono;
GO

ALTER TABLE Empresa
DROP CONSTRAINT FK_Empresa_Direccion;
GO

ALTER TABLE Empresa
DROP COLUMN CantonID;
GO

ALTER TABLE Empresa
DROP COLUMN NumeroTelefono;
GO

ALTER TABLE Empresa
DROP COLUMN DireccionID;
GO


/* =========================================================
   4. CLIENTE
   =========================================================
   El nuevo diseño elimina DireccionID
*/

ALTER TABLE Cliente
DROP CONSTRAINT FK_Cliente_Direccion;
GO

ALTER TABLE Cliente
DROP COLUMN DireccionID;
GO


/* =========================================================
   5. DIRECCIONCLIENTE
   =========================================================
   Se mantiene como tabla intermedia entre:
      Direccion
      Cliente
      Empresa

   No necesita cambios estructurales.
*/


/* =========================================================
   6. CORREO
   =========================================================
   NUEVA RELACIÓN:
      Persona 1 ---- N Correo
      Empresa 1 ---- N Correo

   IMPORTANTE:
   Como Persona.Cedula es VARCHAR(20), la FK debe ser VARCHAR(20),
   NO INT.
*/

ALTER TABLE Correo
ADD Cedula VARCHAR(20) NULL;
GO

ALTER TABLE Correo
ADD EmpresaID INT NULL;
GO

ALTER TABLE Correo
ADD CONSTRAINT FK_Correo_Persona
    FOREIGN KEY (Cedula)
    REFERENCES Persona(Cedula);
GO

ALTER TABLE Correo
ADD CONSTRAINT FK_Correo_Empresa
    FOREIGN KEY (EmpresaID)
    REFERENCES Empresa(EmpresaID);
GO


/* =========================================================
   7. TELEFONO
   =========================================================
   NUEVA RELACIÓN:
      Persona 1 ---- N Telefono
      Empresa 1 ---- N Telefono

   Igual que arriba:
   Persona.Cedula es VARCHAR(20), por lo que la FK debe
   tener el mismo tipo.
*/

ALTER TABLE Telefono
ADD Cedula VARCHAR(20) NULL;
GO

ALTER TABLE Telefono
ADD EmpresaID INT NULL;
GO

ALTER TABLE Telefono
ADD CONSTRAINT FK_Telefono_Persona
    FOREIGN KEY (Cedula)
    REFERENCES Persona(Cedula);
GO

ALTER TABLE Telefono
ADD CONSTRAINT FK_Telefono_Empresa
    FOREIGN KEY (EmpresaID)
    REFERENCES Empresa(EmpresaID);
GO

/*Esto es para corregir un error que habia cometido que chat me agrego unas columnas 
que no debia a la tabla de personas, me parece que habia eliminado el escript incorrecto
pero en caso de que no lo haya hecho o ustedes ya hubieran cambiado sus bases de datos acá esta es script para corregirlo*/

ALTER TABLE Persona
DROP CONSTRAINT FK_Persona_TipoCliente;

ALTER TABLE Persona
DROP CONSTRAINT FK_Persona_Telefono;

ALTER TABLE Persona
DROP COLUMN NumeroTelefono, TipoClienteID;

/*por una peticion del compañero roberto agregue estas columnas a la tabla de Empresa, en este momento no hay
que cambiar nada en el codigo por que por el momento no existe el objeto Empresa*/

USE CADISADB
GO

ALTER TABLE Empresa
ADD Cedula VARCHAR(20),
	RazonSocial VARCHAR(100);

ALTER TABLE Empresa
ADD CONSTRAINT FK_Empresa_Cedula 
FOREIGN KEY (Cedula)
REFERENCES Persona (Cedula);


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