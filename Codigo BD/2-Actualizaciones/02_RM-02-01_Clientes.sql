USE CADISADB;
GO
SET NOCOUNT ON;
GO

-- RM-02-01 - Registrar clientes
-- Estructura y datos maestros

-- =========================================================
-- 1. CAMBIOS DE ESTRUCTURA
-- =========================================================

IF COL_LENGTH('Empresa', 'Cedula') IS NULL
    ALTER TABLE Empresa ADD Cedula VARCHAR(20) NULL;
GO

IF COL_LENGTH('Empresa', 'RazonSocial') IS NULL
    ALTER TABLE Empresa ADD RazonSocial NVARCHAR(200) NULL;
GO

IF COL_LENGTH('Empresa', 'CorreoID') IS NULL
    ALTER TABLE Empresa ADD CorreoID INT NULL;
GO

IF COL_LENGTH('Empresa', 'NumeroTelefono') IS NULL
    ALTER TABLE Empresa ADD NumeroTelefono VARCHAR(20) NULL;
GO

IF COL_LENGTH('Cliente', 'EmpresaID') IS NULL
    ALTER TABLE Cliente ADD EmpresaID INT NULL;
GO

IF COL_LENGTH('Cliente', 'TipoPagoID') IS NULL
    ALTER TABLE Cliente ADD TipoPagoID INT NULL;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_Empresa_Correo'
)
BEGIN
    ALTER TABLE Empresa
    ADD CONSTRAINT FK_Empresa_Correo
        FOREIGN KEY (CorreoID)
        REFERENCES Correo(CorreoID);
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_Empresa_Telefono'
)
BEGIN
    ALTER TABLE Empresa
    ADD CONSTRAINT FK_Empresa_Telefono
        FOREIGN KEY (NumeroTelefono)
        REFERENCES Telefono(NumeroTelefono);
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_Cliente_Empresa'
)
BEGIN
    ALTER TABLE Cliente
    ADD CONSTRAINT FK_Cliente_Empresa
        FOREIGN KEY (EmpresaID)
        REFERENCES Empresa(EmpresaID);
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_Cliente_TipoPago'
)
BEGIN
    ALTER TABLE Cliente
    ADD CONSTRAINT FK_Cliente_TipoPago
        FOREIGN KEY (TipoPagoID)
        REFERENCES TipoPago(TipoPagoID);
END
GO
-- =========================================================
-- 2. CATÁLOGOS BÁSICOS
-- =========================================================

IF NOT EXISTS (
    SELECT 1
    FROM TipoCliente
    WHERE Descripcion COLLATE Latin1_General_CI_AI =
          N'Persona física' COLLATE Latin1_General_CI_AI
)
    INSERT INTO TipoCliente (Descripcion)
    VALUES (N'Persona física');
GO

IF NOT EXISTS (
    SELECT 1
    FROM TipoCliente
    WHERE Descripcion COLLATE Latin1_General_CI_AI =
          N'Persona jurídica' COLLATE Latin1_General_CI_AI
)
    INSERT INTO TipoCliente (Descripcion)
    VALUES (N'Persona jurídica');
GO

IF NOT EXISTS (
    SELECT 1
    FROM TipoPago
    WHERE Descripcion COLLATE Latin1_General_CI_AI =
          N'Contado' COLLATE Latin1_General_CI_AI
)
    INSERT INTO TipoPago (Descripcion)
    VALUES (N'Contado');
GO

IF NOT EXISTS (
    SELECT 1
    FROM TipoPago
    WHERE Descripcion COLLATE Latin1_General_CI_AI =
          N'Crédito' COLLATE Latin1_General_CI_AI
)
    INSERT INTO TipoPago (Descripcion)
    VALUES (N'Crédito');
GO

IF NOT EXISTS (
    SELECT 1
    FROM CategoriaEstado
    WHERE Nombre COLLATE Latin1_General_CI_AI =
          N'Cliente' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO CategoriaEstado
    (
        DescripcionCategoria,
        Nombre
    )
    VALUES
    (
        N'Estados aplicables a clientes',
        N'Cliente'
    );
END
GO

DECLARE @CategoriaClienteID INT =
(
    SELECT TOP 1 CategoriaEstadoID
    FROM CategoriaEstado
    WHERE Nombre COLLATE Latin1_General_CI_AI =
          N'Cliente' COLLATE Latin1_General_CI_AI
);

IF NOT EXISTS (
    SELECT 1
    FROM Estado
    WHERE CategoriaEstadoID = @CategoriaClienteID
      AND NombreEstado COLLATE Latin1_General_CI_AI =
          N'Activo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Estado
    (
        CategoriaEstadoID,
        NombreEstado,
        Descripcion
    )
    VALUES
    (
        @CategoriaClienteID,
        N'Activo',
        N'Cliente activo'
    );
END

IF NOT EXISTS (
    SELECT 1
    FROM Estado
    WHERE CategoriaEstadoID = @CategoriaClienteID
      AND NombreEstado COLLATE Latin1_General_CI_AI =
          N'Inactivo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Estado
    (
        CategoriaEstadoID,
        NombreEstado,
        Descripcion
    )
    VALUES
    (
        @CategoriaClienteID,
        N'Inactivo',
        N'Cliente inactivo'
    );
END
GO

-- =========================================================
-- 3. PROVINCIAS
-- =========================================================

IF NOT EXISTS (
    SELECT 1
    FROM Provincia
    WHERE NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Provincia (NombreProvincia)
    VALUES (N'San José');
END

IF NOT EXISTS (
    SELECT 1
    FROM Provincia
    WHERE NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Provincia (NombreProvincia)
    VALUES (N'Alajuela');
END

IF NOT EXISTS (
    SELECT 1
    FROM Provincia
    WHERE NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Provincia (NombreProvincia)
    VALUES (N'Cartago');
END

IF NOT EXISTS (
    SELECT 1
    FROM Provincia
    WHERE NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Provincia (NombreProvincia)
    VALUES (N'Heredia');
END

IF NOT EXISTS (
    SELECT 1
    FROM Provincia
    WHERE NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Provincia (NombreProvincia)
    VALUES (N'Guanacaste');
END

IF NOT EXISTS (
    SELECT 1
    FROM Provincia
    WHERE NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Provincia (NombreProvincia)
    VALUES (N'Puntarenas');
END

IF NOT EXISTS (
    SELECT 1
    FROM Provincia
    WHERE NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Provincia (NombreProvincia)
    VALUES (N'Limón');
END
GO

-- =========================================================
-- 4. CANTONES
-- =========================================================

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'San José'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Escazú' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Escazú'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Desamparados'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Puriscal'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tarrazú' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Tarrazú'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Aserrí'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Mora'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Goicoechea'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Santa Ana'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Alajuelita'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Vázquez de Coronado'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Acosta'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Tibás'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Moravia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Moravia'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Montes de Oca'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Turrubares'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Dota' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Dota'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Curridabat'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Pérez Zeledón'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'León Cortés Castro'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Alajuela'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'San Ramón'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Grecia'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'San Mateo'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Atenas'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Naranjo'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Palmares'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Poás'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Orotina'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'San Carlos'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Zarcero'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Sarchí'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Upala'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Los Chiles'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Guatuso'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Río Cuarto' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Río Cuarto'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Cartago'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Paraíso'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'La Unión'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Jiménez'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Turrialba'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alvarado' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Alvarado'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Oreamuno'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'El Guarco'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Heredia'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Barva'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Santo Domingo'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Santa Bárbara'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'San Rafael'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'San Isidro'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Belén' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Belén'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Flores' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Flores'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'San Pablo'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Sarapiquí'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Liberia'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Nicoya'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Santa Cruz'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Bagaces'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Carrillo'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Cañas'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Abangares'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Tilarán'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Nandayure'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'La Cruz'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Hojancha'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Puntarenas'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Esparza'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Buenos Aires'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Montes de Oro'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Osa'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Quepos'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Golfito'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Coto Brus'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Parrita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Parrita'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Corredores'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Garabito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Garabito'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Monteverde' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Monteverde'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puerto Jimenez' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Puerto Jimenez'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Limón'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Pococí'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Siquirres'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Talamanca'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Matina'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Canton
    (
        ProvinciaID,
        NombreCanton
    )
    SELECT
        p.ProvinciaID,
        N'Guácimo'
    FROM Provincia p
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END
GO

-- =========================================================
-- 5. DISTRITOS
-- =========================================================

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Carmen' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Carmen'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Merced' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Merced'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Hospital' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Hospital'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Catedral' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Catedral'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Zapote' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Zapote'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Francisco de Dos RÃ­os' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Francisco de Dos RÃ­os'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Uruca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Uruca'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mata Redonda' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mata Redonda'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pavas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pavas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Hatillo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Hatillo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San SebastiÃ¡n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San SebastiÃ¡n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Escazú' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'EscazÃº' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'EscazÃº'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Escazú' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Escazú' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Escazú' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Escazú' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Escazú' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Desamparados'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Miguel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Miguel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan de Dios' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan de Dios'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael Arriba' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael Arriba'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Frailes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Frailes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'PatarrÃ¡' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'PatarrÃ¡'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San CristÃ³bal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San CristÃ³bal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Rosario' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Rosario'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Damas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Damas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael Abajo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael Abajo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Gravilias' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Gravilias'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Los Guido' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Los Guido'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santiago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santiago'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mercedes Sur' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mercedes Sur'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Barbacoas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Barbacoas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Grifo Alto' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Grifo Alto'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Candelarita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Candelarita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Desamparaditos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Desamparaditos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Chires' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Chires'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puriscal' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tarrazú' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Marcos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Marcos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tarrazú' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tarrazú' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Lorenzo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Lorenzo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tarrazú' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tarrazú' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Carlos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tarrazú' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'AserrÃ­' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'AserrÃ­'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tarbaca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tarbaca'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Vuelta de Jorco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Vuelta de Jorco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Gabriel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Gabriel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Legua' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Legua'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Monterrey' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Monterrey'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Salitrillos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Salitrillos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Aserrí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Ciudad ColÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Ciudad ColÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Guayabo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Guayabo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tabarcia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tabarcia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Piedras Negras' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Piedras Negras'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Picagres' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Picagres'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Jaris' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Jaris'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'QuitirrisÃ­' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'QuitirrisÃ­'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Mora' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Goicoechea'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Francisco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Francisco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Calle Blancos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Calle Blancos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mata de PlÃ¡tano' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mata de PlÃ¡tano'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'IpÃ­s' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'IpÃ­s'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Rancho Redondo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Rancho Redondo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Purral' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Purral'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Goicoechea' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Ana'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Salitral' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Salitral'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pozos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pozos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Uruca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Uruca'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Piedades' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Piedades'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Brasil' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Brasil'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Ana' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Alajuelita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Josecito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Josecito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ConcepciÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ConcepciÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Felipe' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Felipe'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuelita' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Dulce Nombre de JesÃºs' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Dulce Nombre de JesÃºs'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Patalillo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Patalillo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cascajal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cascajal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Vázquez de Coronado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Ignacio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Ignacio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Guaitil' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Guaitil'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Palmichal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Palmichal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cangrejal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cangrejal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sabanillas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sabanillas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Acosta' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cinco Esquinas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cinco Esquinas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Anselmo Llorente' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Anselmo Llorente'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'LeÃ³n XIII' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'LeÃ³n XIII'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Colima' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Colima'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tibás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Moravia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Vicente' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Vicente'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Moravia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Moravia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JerÃ³nimo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JerÃ³nimo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Moravia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Moravia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Trinidad' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Trinidad'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Moravia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pedro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pedro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sabanilla' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sabanilla'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mercedes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mercedes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pablo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pedro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pedro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan de Mata' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan de Mata'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Luis' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Luis'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Carara' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Carara'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrubares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Dota' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa MarÃ­a' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa MarÃ­a'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Dota' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Dota' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'JardÃ­n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'JardÃ­n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Dota' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Dota' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Copey' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Copey'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Dota' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Curridabat'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Granadilla' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Granadilla'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'SÃ¡nchez' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'SÃ¡nchez'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tirrases' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tirrases'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Curridabat' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro de El General' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro de El General'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'El General' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'El General'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Daniel Flores' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Daniel Flores'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Rivas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Rivas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pedro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pedro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Platanares' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Platanares'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pejibaye' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pejibaye'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CajÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CajÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BarÃº' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BarÃº'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RÃ­o Nuevo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RÃ­o Nuevo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'PÃ¡ramo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'PÃ¡ramo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Amistad' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Amistad'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pérez Zeledón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pablo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San AndrÃ©s' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San AndrÃ©s'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Llano Bonito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Llano Bonito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Cruz'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'San José' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'León Cortés Castro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Alajuela'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JosÃ©' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JosÃ©'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Carrizal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Carrizal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'GuÃ¡cima' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'GuÃ¡cima'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sabanilla' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sabanilla'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RÃ­o Segundo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RÃ­o Segundo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Desamparados' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Desamparados'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'TurrÃºcares' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'TurrÃºcares'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tambor' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tambor'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Garita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Garita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'SarapiquÃ­' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'SarapiquÃ­'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San RamÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San RamÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santiago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santiago'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Piedades Norte' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Piedades Norte'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Piedades Sur' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Piedades Sur'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Ãngeles' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Ãngeles'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Alfaro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Alfaro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Volio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Volio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ConcepciÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ConcepciÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Zapotal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Zapotal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'PeÃ±as Blancas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'PeÃ±as Blancas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Lorenzo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Lorenzo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Ramón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Grecia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JosÃ©' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JosÃ©'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Roque' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Roque'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tacares' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tacares'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Puente de Piedra' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Puente de Piedra'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BolÃ­var' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BolÃ­var'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Grecia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Mateo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Desmonte' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Desmonte'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'JesÃºs MarÃ­a' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'JesÃºs MarÃ­a'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Labrador' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Labrador'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Mateo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Atenas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'JesÃºs' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'JesÃºs'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mercedes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mercedes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ConcepciÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ConcepciÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JosÃ©' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JosÃ©'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Eulalia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Eulalia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Escobal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Escobal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Atenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Naranjo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Miguel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Miguel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JosÃ©' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JosÃ©'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CirrÃ­ Sur' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CirrÃ­ Sur'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JerÃ³nimo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JerÃ³nimo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'El Rosario' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'El Rosario'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Palmitos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Palmitos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Naranjo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Palmares'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Zaragoza' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Zaragoza'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Buenos Aires'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santiago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santiago'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Candelaria' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Candelaria'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Esquipulas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Esquipulas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Granja' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Granja'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Palmares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pedro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pedro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Carrillos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Carrillos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sabana Redonda' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sabana Redonda'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Poás' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Orotina'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mastate' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mastate'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Hacienda Vieja' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Hacienda Vieja'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Coyolar' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Coyolar'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Ceiba' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Ceiba'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Orotina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Quesada' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Quesada'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Florencia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Florencia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Buenavista' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Buenavista'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Aguas Zarcas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Aguas Zarcas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Venecia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Venecia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pital' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pital'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Fortuna' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Fortuna'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Tigra' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Tigra'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Palmera' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Palmera'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Venado' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Venado'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cutris' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cutris'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Monterrey' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Monterrey'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pocosol' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pocosol'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Carlos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Zarcero'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Laguna' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Laguna'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tapezco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tapezco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Guadalupe' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Guadalupe'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Palmira' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Palmira'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Zapote' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Zapote'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Brisas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Brisas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Zarcero' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'SarchÃ­ Norte' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'SarchÃ­ Norte'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'SarchÃ­ Sur' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'SarchÃ­ Sur'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Toro Amarillo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Toro Amarillo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pedro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pedro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RodrÃ­guez' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RodrÃ­guez'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarchí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Upala'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Aguas Claras' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Aguas Claras'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JosÃ© (Pizote)' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JosÃ© (Pizote)'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Bijagua' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Bijagua'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Delicias' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Delicias'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Dos RÃ­os' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Dos RÃ­os'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Yolillal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Yolillal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Canalete' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Canalete'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Upala' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Los Chiles'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CaÃ±o Negro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CaÃ±o Negro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'El Amparo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'El Amparo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Jorge' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Jorge'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Los Chiles' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Buenavista' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Buenavista'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cote' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cote'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Katira' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Katira'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guatuso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Río Cuarto' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RÃ­o Cuarto' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RÃ­o Cuarto'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Río Cuarto' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Río Cuarto' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Rita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Rita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Río Cuarto' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Río Cuarto' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Isabel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Isabel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Alajuela' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Río Cuarto' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cartago'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Occidental' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Occidental'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Carmen' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Carmen'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San NicolÃ¡s' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San NicolÃ¡s'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Aguacaliente' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Aguacaliente'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Guadalupe o Arenilla' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Guadalupe o Arenilla'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Corralillo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Corralillo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tierra Blanca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tierra Blanca'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Dulce Nombre' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Dulce Nombre'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Llano Grande' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Llano Grande'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Quebradilla' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Quebradilla'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ParaÃ­so' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ParaÃ­so'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santiago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santiago'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Orosi' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Orosi'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CachÃ­' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CachÃ­'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Llanos de Santa LucÃ­a' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Llanos de Santa LucÃ­a'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Birrisito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Birrisito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Paraíso' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tres RÃ­os' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tres RÃ­os'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Diego' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Diego'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ConcepciÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ConcepciÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Dulce Nombre' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Dulce Nombre'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San RamÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San RamÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RÃ­o Azul' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RÃ­o Azul'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Unión' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Juan ViÃ±as' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Juan ViÃ±as'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tucurrique' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tucurrique'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pejibaye' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pejibaye'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Victoria' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Victoria'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Jiménez' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Turrialba'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Suiza' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Suiza'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Peralta' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Peralta'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Cruz'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Teresita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Teresita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pavones' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pavones'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tuis' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tuis'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tayutic' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tayutic'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Rosa' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Rosa'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tres Equis' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tres Equis'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Isabel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Isabel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ChirripÃ³' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ChirripÃ³'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Turrialba' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alvarado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pacayas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pacayas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alvarado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alvarado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cervantes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cervantes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alvarado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alvarado' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Capellades' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Capellades'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Alvarado' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cot' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cot'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Potrero Cerrado' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Potrero Cerrado'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cipreses' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cipreses'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Rosa' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Rosa'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Oreamuno' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'El Tejar' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'El Tejar'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tobosi' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tobosi'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Patio de Agua' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Patio de Agua'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Cartago' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'El Guarco' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Heredia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mercedes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mercedes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Francisco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Francisco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Ulloa' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Ulloa'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Vara Blanca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Vara Blanca'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Barva'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pedro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pedro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pablo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Roque' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Roque'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa LucÃ­a' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa LucÃ­a'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JosÃ© de la MontaÃ±a' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JosÃ© de la MontaÃ±a'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Puente Salas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Puente Salas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Barva' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santo Domingo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Vicente' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Vicente'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Miguel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Miguel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Paracito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Paracito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santo TomÃ¡s' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santo TomÃ¡s'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Rosa' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Rosa'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tures' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tures'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ParÃ¡' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ParÃ¡'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa BÃ¡rbara' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa BÃ¡rbara'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pedro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pedro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'JesÃºs' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'JesÃºs'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santo Domingo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santo Domingo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'PurabÃ¡' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'PurabÃ¡'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Bárbara' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Josecito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Josecito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santiago' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santiago'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Ãngeles' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Ãngeles'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ConcepciÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ConcepciÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JosÃ©' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JosÃ©'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ConcepciÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ConcepciÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Francisco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Francisco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Belén' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Belén' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Belén' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Ribera' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Ribera'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Belén' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Belén' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La AsunciÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La AsunciÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Belén' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Flores' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JoaquÃ­n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JoaquÃ­n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Flores' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Flores' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Barrantes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Barrantes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Flores' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Flores' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Llorente' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Llorente'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Flores' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pablo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RincÃ³n de Sabanilla' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RincÃ³n de Sabanilla'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Puerto Viejo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Puerto Viejo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Virgen' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Virgen'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Horquetas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Horquetas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Llanuras del Gaspar' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Llanuras del Gaspar'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CureÃ±a' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CureÃ±a'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Heredia' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Sarapiquí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Liberia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CaÃ±as Dulces' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CaÃ±as Dulces'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mayorga' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mayorga'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Nacascolo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Nacascolo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CurubandÃ©' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CurubandÃ©'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Liberia' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Nicoya'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'MansiÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'MansiÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Antonio' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Antonio'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Quebrada Honda' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Quebrada Honda'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'SÃ¡mara' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'SÃ¡mara'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Nosara' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Nosara'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BelÃ©n de Nosarita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BelÃ©n de Nosarita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nicoya' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Cruz'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BolsÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BolsÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Veintisiete de Abril' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Veintisiete de Abril'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tempate' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tempate'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cartagena' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cartagena'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cuajiniquil' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cuajiniquil'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'DiriÃ¡' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'DiriÃ¡'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cabo Velas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cabo Velas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tamarindo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tamarindo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Santa Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Bagaces'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Fortuna' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Fortuna'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mogote' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mogote'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RÃ­o Naranjo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RÃ­o Naranjo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pijije' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pijije'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Bagaces' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Filadelfia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Filadelfia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Palmira' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Palmira'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sardinal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sardinal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BelÃ©n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BelÃ©n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Carrillo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CaÃ±as' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CaÃ±as'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Palmira' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Palmira'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Miguel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Miguel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Bebedero' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Bebedero'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Porozal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Porozal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Cañas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Las Juntas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Las Juntas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sierra' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sierra'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Colorado' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Colorado'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Abangares' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'TilarÃ¡n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'TilarÃ¡n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Quebrada Grande' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Quebrada Grande'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tronadora' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tronadora'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Rosa' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Rosa'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'LÃ­bano' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'LÃ­bano'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Tierras Morenas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Tierras Morenas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Arenal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Arenal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cabeceras' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cabeceras'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Tilarán' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Carmona' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Carmona'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Rita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Rita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Zapotal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Zapotal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Pablo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Pablo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Porvenir' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Porvenir'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Bejuco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Bejuco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Nandayure' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Cruz'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Cecilia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Cecilia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Garita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Garita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Santa Elena' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Santa Elena'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'La Cruz' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Hojancha'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Monte Romo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Monte Romo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Puerto Carrillo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Puerto Carrillo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Huacas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Huacas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'MatambÃº' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'MatambÃº'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Guanacaste' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Hojancha' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Puntarenas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pitahaya' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pitahaya'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Chomes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Chomes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Lepanto' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Lepanto'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Paquera' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Paquera'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Manzanillo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Manzanillo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Guacimal' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Guacimal'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Barranca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Barranca'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Isla del Coco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Isla del Coco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'CÃ³bano' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'CÃ³bano'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Chacarita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Chacarita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Chira' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Chira'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Acapulco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Acapulco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'El Roble' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'El Roble'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Arancibia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Arancibia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'EspÃ­ritu Santo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'EspÃ­ritu Santo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Juan Grande' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Juan Grande'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Macacona' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Macacona'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Rafael' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Rafael'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San JerÃ³nimo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San JerÃ³nimo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Caldera' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Caldera'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Esparza' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Buenos Aires'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'VolcÃ¡n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'VolcÃ¡n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Potrero Grande' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Potrero Grande'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Boruca' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Boruca'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pilas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pilas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Colinas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Colinas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ChÃ¡nguena' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ChÃ¡nguena'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Biolley' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Biolley'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Brunka' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Brunka'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cabagra' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cabagra'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Buenos Aires' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Miramar' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Miramar'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La UniÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La UniÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oro' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Isidro' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Isidro'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Montes de Oro' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Ciudad CortÃ©s' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Ciudad CortÃ©s'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Palmar' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Palmar'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sierpe' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sierpe'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BahÃ­a Ballena' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BahÃ­a Ballena'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Piedras Blancas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Piedras Blancas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BahÃ­a Drake' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BahÃ­a Drake'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Osa' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Quepos'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Savegre' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Savegre'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Naranjito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Naranjito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Quepos' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Golfito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'GuaycarÃ¡' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'GuaycarÃ¡'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'PavÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'PavÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Golfito' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'San Vito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'San Vito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sabalito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sabalito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Aguabuena' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Aguabuena'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Limoncito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Limoncito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pittier' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pittier'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'GutiÃ©rrez Brown' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'GutiÃ©rrez Brown'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Coto Brus' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Parrita' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Parrita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Parrita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Parrita' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Corredor' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Corredor'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Cuesta' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Cuesta'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Paso Canoas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Paso Canoas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Laurel' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Laurel'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Corredores' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Garabito' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'JacÃ³' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'JacÃ³'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Garabito' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Garabito' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'TÃ¡rcoles' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'TÃ¡rcoles'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Garabito' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Garabito' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Lagunillas' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Lagunillas'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Garabito' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Monteverde' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Monteverde' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Monteverde'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Monteverde' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puerto Jimenez' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Puerto JimÃ©nez' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Puerto JimÃ©nez'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Puntarenas' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Puerto Jimenez' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'LimÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'LimÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Valle La Estrella' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Valle La Estrella'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RÃ­o Blanco' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RÃ­o Blanco'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Matama' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Matama'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'GuÃ¡piles' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'GuÃ¡piles'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'JimÃ©nez' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'JimÃ©nez'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Rita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Rita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Roxana' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Roxana'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cariari' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cariari'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Colorado' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Colorado'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'La Colonia' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'La Colonia'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Pococí' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Siquirres'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pacuarito' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pacuarito'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Florida' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Florida'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Germania' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Germania'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cairo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cairo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'AlegrÃ­a' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'AlegrÃ­a'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'ReventazÃ³n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'ReventazÃ³n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Siquirres' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Bratsi' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Bratsi'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Sixaola' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Sixaola'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Cahuita' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Cahuita'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Telire' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Telire'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Talamanca' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Matina'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'BatÃ¡n' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'BatÃ¡n'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Carrandi' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Carrandi'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Matina' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'GuÃ¡cimo' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'GuÃ¡cimo'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Mercedes' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Mercedes'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'Pocora' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'Pocora'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'RÃ­o JimÃ©nez' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'RÃ­o JimÃ©nez'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI;
END

IF NOT EXISTS (
    SELECT 1
    FROM Distrito d
    INNER JOIN Canton c
        ON c.CantonID = d.CantonID
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI
      AND d.NombreDistrito COLLATE Latin1_General_CI_AI =
          N'DuacarÃ­' COLLATE Latin1_General_CI_AI
)
BEGIN
    INSERT INTO Distrito
    (
        CantonID,
        NombreDistrito
    )
    SELECT
        c.CantonID,
        N'DuacarÃ­'
    FROM Canton c
    INNER JOIN Provincia p
        ON p.ProvinciaID = c.ProvinciaID
    WHERE p.NombreProvincia COLLATE Latin1_General_CI_AI =
          N'Limón' COLLATE Latin1_General_CI_AI
      AND c.NombreCanton COLLATE Latin1_General_CI_AI =
          N'Guácimo' COLLATE Latin1_General_CI_AI;
END
GO

-- =========================================================
-- 6. VERIFICACIÓN
-- =========================================================

SELECT 'Provincia' AS Tabla, COUNT(*) AS Registros
FROM Provincia
UNION ALL
SELECT 'Canton', COUNT(*) FROM Canton
UNION ALL
SELECT 'Distrito', COUNT(*) FROM Distrito
UNION ALL
SELECT 'TipoCliente', COUNT(*) FROM TipoCliente
UNION ALL
SELECT 'TipoPago', COUNT(*) FROM TipoPago;
GO
