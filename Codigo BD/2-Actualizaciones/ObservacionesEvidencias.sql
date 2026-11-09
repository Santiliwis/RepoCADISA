
USE CADISADB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ============================================
            OBSERVACIONES Y EVIDENCIAS
   ============================================ */

-- 1. Fecha de la observación

IF COL_LENGTH(
    'dbo.Observaciones',
    'FechaObservacion'
) IS NULL
BEGIN
    ALTER TABLE dbo.Observaciones
    ADD FechaObservacion DATETIME2(7) NULL;
END;
GO

-- 2. Usuario que registró la observación

IF COL_LENGTH(
    'dbo.Observaciones',s
    'UsuarioID'
) IS NULL
BEGIN
    ALTER TABLE dbo.Observaciones
    ADD UsuarioID INT NULL;
END;
GO

-- 3. Fecha de registro en el sistema

IF COL_LENGTH(
    'dbo.Observaciones',
    'FechaRegistroUtc'
) IS NULL
BEGIN
    ALTER TABLE dbo.Observaciones
    ADD FechaRegistroUtc DATETIME2(7)
        NOT NULL
        CONSTRAINT DF_Observaciones_FechaRegistro
        DEFAULT SYSUTCDATETIME()
        WITH VALUES;
END;
GO

-- 4. Relación con el usuario

IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_Observaciones_Usuario'
      AND parent_object_id =
          OBJECT_ID('dbo.Observaciones')
)
BEGIN
    ALTER TABLE dbo.Observaciones
    ADD CONSTRAINT FK_Observaciones_Usuario
        FOREIGN KEY (UsuarioID)
        REFERENCES dbo.Usuario(UsuarioID);
END;
GO

-- 5. Tabla de fotografías

IF OBJECT_ID(
    'dbo.EvidenciaObservacion',
    'U'
) IS NULL
BEGIN
    CREATE TABLE dbo.EvidenciaObservacion
    (
        EvidenciaID INT IDENTITY(1,1)
            NOT NULL PRIMARY KEY,

        ObservacionID INT NOT NULL,

        NombreArchivo NVARCHAR(255) NOT NULL,

        RutaArchivo NVARCHAR(500) NOT NULL,

        TipoContenido NVARCHAR(100) NOT NULL,

        TamanoBytes BIGINT NOT NULL,

        FechaRegistroUtc DATETIME2(7)
            NOT NULL
            CONSTRAINT DF_EvidenciaObservacion_Fecha
            DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_EvidenciaObservacion_Observacion
            FOREIGN KEY (ObservacionID)
            REFERENCES dbo.Observaciones(ObservacionID),

        CONSTRAINT CK_EvidenciaObservacion_Tamano
            CHECK (
                TamanoBytes > 0
                AND TamanoBytes <= 5242880
            ),

        CONSTRAINT CK_EvidenciaObservacion_Tipo
            CHECK (
                TipoContenido IN (
                    'image/jpeg',
                    'image/png',
                    'image/webp'
                )
            )
    );
END;
GO

-- 6. Índice para consultar las observaciones

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_Observaciones_TecnicoOrden_Fecha'
      AND object_id =
          OBJECT_ID('dbo.Observaciones')
)
BEGIN
    CREATE INDEX IX_Observaciones_TecnicoOrden_Fecha
    ON dbo.Observaciones(
        TecnicoOrdenID,
        FechaRegistroUtc DESC
    );
END;
GO

-- 7. Índice para consultar fotografías

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_EvidenciaObservacion_Observacion'
      AND object_id =
          OBJECT_ID('dbo.EvidenciaObservacion')
)
BEGIN
    CREATE INDEX IX_EvidenciaObservacion_Observacion
    ON dbo.EvidenciaObservacion(ObservacionID);
END;
GO

PRINT 'Estructura de observaciones y evidencias actualizada.';
GO
