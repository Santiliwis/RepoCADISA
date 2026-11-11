/*
  RM-06-03: observaciones y fotografías que el técnico agrega a una orden asignada.

  ObservacionOrden guarda el texto, la fecha, el empleado y el usuario que la registró.
  FotoObservacionOrden guarda cada fotografía (JPG, PNG o WEBP, hasta 5 MB) en la base,
  para que solo se entregue a través de la API con los permisos de la orden.

  Se puede ejecutar varias veces. Ejecutar sobre CADISADB con respaldo previo:
    sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i "Codigo BD\2-Actualizaciones\16_RM-06-03_ObservacionesOrden.sql"
*/
USE CADISADB;
GO

IF OBJECT_ID(N'dbo.ObservacionOrden', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ObservacionOrden
    (
        ObservacionOrdenID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_ObservacionOrden PRIMARY KEY,
        OrdenCompletaID INT NOT NULL,
        EmpleadoID INT NOT NULL,
        UsuarioID INT NOT NULL,
        Texto NVARCHAR(3000) NOT NULL,
        FechaObservacion DATE NOT NULL,
        FechaRegistroUtc DATETIME2(7) NOT NULL
            CONSTRAINT DF_ObservacionOrden_FechaRegistro DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_ObservacionOrden_Orden FOREIGN KEY (OrdenCompletaID)
            REFERENCES dbo.OrdenCompleta(OrdenCompletaID),
        CONSTRAINT FK_ObservacionOrden_Empleado FOREIGN KEY (EmpleadoID)
            REFERENCES dbo.Empleado(EmpleadoID),
        CONSTRAINT FK_ObservacionOrden_Usuario FOREIGN KEY (UsuarioID)
            REFERENCES dbo.Usuario(UsuarioID)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.ObservacionOrden')
               AND name = N'IX_ObservacionOrden_OrdenFecha')
    CREATE INDEX IX_ObservacionOrden_OrdenFecha
        ON dbo.ObservacionOrden (OrdenCompletaID, FechaRegistroUtc DESC);
GO

IF OBJECT_ID(N'dbo.FotoObservacionOrden', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FotoObservacionOrden
    (
        FotoObservacionOrdenID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_FotoObservacionOrden PRIMARY KEY,
        ObservacionOrdenID INT NOT NULL,
        NombreArchivo NVARCHAR(255) NOT NULL,
        TipoContenido VARCHAR(30) NOT NULL,
        Contenido VARBINARY(MAX) NOT NULL,
        CONSTRAINT FK_FotoObservacionOrden_Observacion FOREIGN KEY (ObservacionOrdenID)
            REFERENCES dbo.ObservacionOrden(ObservacionOrdenID)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.FotoObservacionOrden')
               AND name = N'IX_FotoObservacionOrden_Observacion')
    CREATE INDEX IX_FotoObservacionOrden_Observacion
        ON dbo.FotoObservacionOrden (ObservacionOrdenID);
GO
