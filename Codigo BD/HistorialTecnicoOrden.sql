
USE CADISADB;
GO

IF OBJECT_ID('dbo.HistorialTecnicoOrden', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.HistorialTecnicoOrden
    (
        HistorialTecnicoOrdenID INT IDENTITY(1,1)
            NOT NULL PRIMARY KEY,

        OrdenCompletaID INT NOT NULL,

        EmpleadoAnteriorID INT NULL,

        EmpleadoNuevoID INT NOT NULL,

        Motivo NVARCHAR(500) NULL,

        UsuarioID INT NOT NULL,

        FechaCambioUtc DATETIME2(7) NOT NULL
            CONSTRAINT DF_HistorialTecnicoOrden_Fecha
            DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_HistorialTecnicoOrden_Orden
            FOREIGN KEY (OrdenCompletaID)
            REFERENCES dbo.OrdenCompleta(OrdenCompletaID),

        CONSTRAINT FK_HistorialTecnicoOrden_EmpleadoAnterior
            FOREIGN KEY (EmpleadoAnteriorID)
            REFERENCES dbo.Empleado(EmpleadoID),

        CONSTRAINT FK_HistorialTecnicoOrden_EmpleadoNuevo
            FOREIGN KEY (EmpleadoNuevoID)
            REFERENCES dbo.Empleado(EmpleadoID)
    );
END;
GO

SELECT *
FROM dbo.HistorialTecnicoOrden;
GO
