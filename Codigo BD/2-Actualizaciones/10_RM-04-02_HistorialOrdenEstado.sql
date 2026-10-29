USE CADISADB;
GO

IF OBJECT_ID(N'dbo.HistorialOrdenEstado', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.HistorialOrdenEstado
    (
        HistorialOrdenEstadoID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_HistorialOrdenEstado PRIMARY KEY,
        OrdenCompletaID INT NOT NULL,
        EstadoAnteriorID INT NULL,
        EstadoNuevoID INT NOT NULL,
        Motivo NVARCHAR(500) NULL,
        UsuarioID INT NOT NULL,
        FechaCambioUtc DATETIME2 NOT NULL
            CONSTRAINT DF_HistorialOrdenEstado_FechaCambioUtc
            DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_HistorialOrdenEstado_OrdenCompleta
            FOREIGN KEY (OrdenCompletaID)
            REFERENCES dbo.OrdenCompleta(OrdenCompletaID),
        CONSTRAINT FK_HistorialOrdenEstado_EstadoAnterior
            FOREIGN KEY (EstadoAnteriorID)
            REFERENCES dbo.Estado(EstadoID),
        CONSTRAINT FK_HistorialOrdenEstado_EstadoNuevo
            FOREIGN KEY (EstadoNuevoID)
            REFERENCES dbo.Estado(EstadoID),
        CONSTRAINT FK_HistorialOrdenEstado_Usuario
            FOREIGN KEY (UsuarioID)
            REFERENCES dbo.Usuario(UsuarioID)
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_HistorialOrdenEstado_Orden_Fecha'
      AND object_id = OBJECT_ID(N'dbo.HistorialOrdenEstado')
)
BEGIN
    CREATE INDEX IX_HistorialOrdenEstado_Orden_Fecha
        ON dbo.HistorialOrdenEstado (OrdenCompletaID, FechaCambioUtc DESC);
END;
GO
