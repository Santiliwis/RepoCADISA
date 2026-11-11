/*
  RM-07-01, RM-08-01 y RM-08-02: facturas internas, sus líneas y los pagos o abonos.

  Son las tablas que usa la API (Facturas, FacturaDetalles y Pagos). Las tablas
  FacturaInterna, Pago y FacturaCliente de CrearBaseDatos.sql son del diseño inicial
  y la aplicación no las usa.

  Reglas que la base garantiza aunque dos usuarios trabajen al mismo tiempo:
    - el número de factura es único;
    - una orden tiene como máximo una factura activa (no Anulada);
    - el saldo pendiente nunca es negativo ni mayor que el total;
    - un pago siempre tiene un monto mayor a cero.

  Se puede ejecutar varias veces. Ejecutar sobre CADISADB con respaldo previo:
    sqlcmd -S ".\SQLEXPRESS" -E -C -I -b -f 65001 -d CADISADB -i "Codigo BD\2-Actualizaciones\17_RM-07-RM-08_Facturacion.sql"
*/
USE CADISADB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID(N'dbo.Facturas', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Facturas
    (
        FacturaID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_Facturas PRIMARY KEY,
        OrdenCompletaID INT NOT NULL,
        ClienteID INT NOT NULL,
        NumeroFactura NVARCHAR(50) NOT NULL,
        FechaEmision DATETIME2 NOT NULL,
        FechaVencimiento DATETIME2 NULL,
        Subtotal DECIMAL(18,2) NOT NULL,
        Impuestos DECIMAL(18,2) NOT NULL,
        Total DECIMAL(18,2) NOT NULL,
        SaldoPendiente DECIMAL(18,2) NOT NULL,
        Estado NVARCHAR(20) NOT NULL
            CONSTRAINT DF_Facturas_Estado DEFAULT N'Pendiente',
        CreadoPorUsuarioID INT NOT NULL,
        CreadoEn DATETIME2 NOT NULL
            CONSTRAINT DF_Facturas_CreadoEn DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_Facturas_OrdenCompleta
            FOREIGN KEY (OrdenCompletaID)
            REFERENCES dbo.OrdenCompleta(OrdenCompletaID),
        CONSTRAINT FK_Facturas_Cliente
            FOREIGN KEY (ClienteID)
            REFERENCES dbo.Cliente(ClienteID),
        CONSTRAINT FK_Facturas_Usuario
            FOREIGN KEY (CreadoPorUsuarioID)
            REFERENCES dbo.Usuario(UsuarioID),
        CONSTRAINT CK_Facturas_Estado
            CHECK (Estado IN (N'Pendiente', N'Abonada', N'Pagada', N'Anulada')),
        CONSTRAINT CK_Facturas_Montos
            CHECK (Subtotal >= 0 AND Impuestos >= 0 AND Total >= 0),
        CONSTRAINT CK_Facturas_Saldo
            CHECK (SaldoPendiente >= 0 AND SaldoPendiente <= Total)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID(N'dbo.Facturas') AND name = N'UX_Facturas_NumeroFactura')
    CREATE UNIQUE INDEX UX_Facturas_NumeroFactura
        ON dbo.Facturas (NumeroFactura);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID(N'dbo.Facturas') AND name = N'UX_Facturas_OrdenActiva')
    CREATE UNIQUE INDEX UX_Facturas_OrdenActiva
        ON dbo.Facturas (OrdenCompletaID)
        WHERE Estado <> N'Anulada';
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID(N'dbo.Facturas') AND name = N'IX_Facturas_Estado')
    CREATE INDEX IX_Facturas_Estado
        ON dbo.Facturas (Estado, FechaEmision DESC);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID(N'dbo.Facturas') AND name = N'IX_Facturas_Cliente')
    CREATE INDEX IX_Facturas_Cliente
        ON dbo.Facturas (ClienteID);
GO

IF OBJECT_ID(N'dbo.FacturaDetalles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FacturaDetalles
    (
        FacturaDetalleID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_FacturaDetalles PRIMARY KEY,
        FacturaID INT NOT NULL,
        Descripcion NVARCHAR(255) NOT NULL,
        Cantidad DECIMAL(18,2) NOT NULL,
        PrecioUnitario DECIMAL(18,2) NOT NULL,
        SubtotalLinea DECIMAL(18,2) NOT NULL,
        CONSTRAINT FK_FacturaDetalles_Factura
            FOREIGN KEY (FacturaID)
            REFERENCES dbo.Facturas(FacturaID)
            ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID(N'dbo.FacturaDetalles') AND name = N'IX_FacturaDetalles_Factura')
    CREATE INDEX IX_FacturaDetalles_Factura
        ON dbo.FacturaDetalles (FacturaID);
GO

IF OBJECT_ID(N'dbo.Pagos', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Pagos
    (
        PagoID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_Pagos PRIMARY KEY,
        FacturaID INT NOT NULL,
        Fecha DATETIME2 NOT NULL,
        Monto DECIMAL(18,2) NOT NULL,
        MedioPago NVARCHAR(50) NOT NULL,
        Referencia NVARCHAR(100) NOT NULL,
        UsuarioID INT NOT NULL,
        CONSTRAINT FK_Pagos_Factura
            FOREIGN KEY (FacturaID)
            REFERENCES dbo.Facturas(FacturaID),
        CONSTRAINT FK_Pagos_Usuario
            FOREIGN KEY (UsuarioID)
            REFERENCES dbo.Usuario(UsuarioID),
        CONSTRAINT CK_Pagos_Monto
            CHECK (Monto > 0)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID(N'dbo.Pagos') AND name = N'IX_Pagos_Factura')
    CREATE INDEX IX_Pagos_Factura
        ON dbo.Pagos (FacturaID, Fecha);
GO
