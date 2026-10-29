IF DB_ID('CADISADB') IS NULL
BEGIN
    EXEC('CREATE DATABASE CADISADB');
END
GO

USE CADISADB;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


/*TIPO DE CLIENTE*/
CREATE TABLE TipoCliente
(
    TipoClienteID INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion NVARCHAR(100) NOT NULL
);
GO


/*CATEGORÍA DE ESTADO*/
CREATE TABLE CategoriaEstado
(
    CategoriaEstadoID INT IDENTITY(1,1) PRIMARY KEY,
    DescripcionCategoria NVARCHAR(150),
    Nombre NVARCHAR(100) NOT NULL
);
GO


/*PROVINCIA*/
CREATE TABLE Provincia
(
    ProvinciaID INT IDENTITY(1,1) PRIMARY KEY,
    NombreProvincia NVARCHAR(100) NOT NULL
);
GO


/*ESTADO*/
CREATE TABLE Estado
(
    EstadoID INT IDENTITY(1,1) PRIMARY KEY,
    CategoriaEstadoID INT NOT NULL,
    NombreEstado NVARCHAR(100) NOT NULL,
    Descripcion NVARCHAR(200),

    CONSTRAINT FK_Estado_CategoriaEstado
        FOREIGN KEY (CategoriaEstadoID)
        REFERENCES CategoriaEstado(CategoriaEstadoID)
);
GO


/* 5. CANTÓN*/
CREATE TABLE Canton
(
    CantonID INT IDENTITY(1,1) PRIMARY KEY,
    ProvinciaID INT NOT NULL,
    NombreCanton NVARCHAR(100) NOT NULL,

    CONSTRAINT FK_Canton_Provincia
        FOREIGN KEY (ProvinciaID)
        REFERENCES Provincia(ProvinciaID)
);
GO


/*DISTRITO*/
CREATE TABLE Distrito
(
    DistritoID INT IDENTITY(1,1) PRIMARY KEY,
    CantonID INT NOT NULL,
    NombreDistrito NVARCHAR(100) NOT NULL,

    CONSTRAINT FK_Distrito_Canton
        FOREIGN KEY (CantonID)
        REFERENCES Canton(CantonID)
);
GO


/*CORREO*/
CREATE TABLE Correo
(
    CorreoID INT IDENTITY(1,1) PRIMARY KEY,
    TipoCorreo NVARCHAR(50),
    Correo NVARCHAR(150) NOT NULL
);
GO


/*TELÉFONO*/
CREATE TABLE Telefono
(
    NumeroTelefono VARCHAR(20) PRIMARY KEY,
    TipoNumero NVARCHAR(50)
);
GO


/*DIRECCIÓN*/
CREATE TABLE Direccion
(
    DireccionID INT IDENTITY(1,1) PRIMARY KEY,
    DistritoID INT NOT NULL,
    DireccionExacta NVARCHAR(300),

    CONSTRAINT FK_Direccion_Distrito
        FOREIGN KEY (DistritoID)
        REFERENCES Distrito(DistritoID)
);
GO


/*PERSONA*/
CREATE TABLE Persona
(
    Cedula VARCHAR(20) PRIMARY KEY,
    Nombre NVARCHAR(100) NOT NULL,
    Apellido1 NVARCHAR(100) NOT NULL,
    Apellido2 NVARCHAR(100) NOT NULL,
    NumeroTelefono VARCHAR(20),
    CorreoID INT,
    EstadoID INT,

    CONSTRAINT FK_Persona_Telefono
        FOREIGN KEY (NumeroTelefono)
        REFERENCES Telefono(NumeroTelefono),
    CONSTRAINT FK_Persona_Correo
        FOREIGN KEY (CorreoID)
        REFERENCES Correo(CorreoID),
    CONSTRAINT FK_Persona_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
);
GO


/*EMPRESA*/

CREATE TABLE Empresa
(
    EmpresaID INT IDENTITY(1,1) PRIMARY KEY,
    TipoClienteID INT NOT NULL,
    CantonID INT,
    NumeroTelefono VARCHAR(20),
    EstadoID INT,
    DireccionID INT,

    CONSTRAINT FK_Empresa_TipoCliente
        FOREIGN KEY (TipoClienteID)
        REFERENCES TipoCliente(TipoClienteID),

    CONSTRAINT FK_Empresa_Canton
        FOREIGN KEY (CantonID)
        REFERENCES Canton(CantonID),

    CONSTRAINT FK_Empresa_Telefono
        FOREIGN KEY (NumeroTelefono)
        REFERENCES Telefono(NumeroTelefono),

    CONSTRAINT FK_Empresa_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID),

    CONSTRAINT FK_Empresa_Direccion
        FOREIGN KEY (DireccionID)
        REFERENCES Direccion(DireccionID)
);
GO


/*CLIENTE*/

CREATE TABLE Cliente
(
    ClienteID INT IDENTITY(1,1) PRIMARY KEY,
    TipoClienteID INT NOT NULL,
    Cedula VARCHAR(20),
    DireccionID INT,
    EstadoID INT,

    CONSTRAINT FK_Cliente_TipoCliente
        FOREIGN KEY (TipoClienteID)
        REFERENCES TipoCliente(TipoClienteID),

    CONSTRAINT FK_Cliente_Persona
        FOREIGN KEY (Cedula)
        REFERENCES Persona(Cedula),

    CONSTRAINT FK_Cliente_Direccion
        FOREIGN KEY (DireccionID)
        REFERENCES Direccion(DireccionID),

    CONSTRAINT FK_Cliente_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
);
GO


/* DIRECCIÓN - CLIENTE*/
CREATE TABLE DireccionCliente
(
    DireccionID INT NOT NULL,
    ClienteID INT NOT NULL,
    EmpresaID INT NOT NULL,

    CONSTRAINT PK_DireccionCliente
        PRIMARY KEY (DireccionID, ClienteID, EmpresaID),

    CONSTRAINT FK_DireccionCliente_Direccion
        FOREIGN KEY (DireccionID)
        REFERENCES Direccion(DireccionID),

    CONSTRAINT FK_DireccionCliente_Cliente
        FOREIGN KEY (ClienteID)
        REFERENCES Cliente(ClienteID),

    CONSTRAINT FK_DireccionCliente_Empresa
        FOREIGN KEY (EmpresaID)
        REFERENCES Empresa(EmpresaID)
);
GO


/*EMPLEADO*/
CREATE TABLE Empleado
(
    EmpleadoID INT IDENTITY(1,1) PRIMARY KEY,

    Cedula VARCHAR(20) NOT NULL,
    EstadoID INT NOT NULL,
    Salario DECIMAL(12,2),

    CONSTRAINT FK_Empleado_Persona
        FOREIGN KEY (Cedula)
        REFERENCES Persona(Cedula),

    CONSTRAINT FK_Empleado_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
);
GO


/*ROLES*/
CREATE TABLE Roles
(
    RolID INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion NVARCHAR(100) NOT NULL,
    Accesos NVARCHAR(500)
);
GO


/*USUARIO*/

CREATE TABLE Usuario
(
    UsuarioID INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(150) NOT NULL,
    Correo NVARCHAR(254) NOT NULL,
    CorreoNormalizado AS UPPER(LTRIM(RTRIM(Correo))) PERSISTED,
    PasswordHash NVARCHAR(500) NULL,
    EstadoID INT NOT NULL,
    EmpleadoID INT,
    RolID INT NOT NULL,

    CONSTRAINT FK_Usuario_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID),

    CONSTRAINT FK_Usuario_Empleado
        FOREIGN KEY (EmpleadoID)
        REFERENCES Empleado(EmpleadoID),

    CONSTRAINT FK_Usuario_Roles
        FOREIGN KEY (RolID)
        REFERENCES Roles(RolID)
);
GO

GO
/*TIPO ORDEN*/
CREATE TABLE TipoOrden(
	TipoOrden INT IDENTITY(1,1) PRIMARY KEY,
	Nombre VARCHAR(20)
);
GO

/*CATEGORIA SERVICIO*/
CREATE TABLE CategoriaServicio(
    CategoriaServicioID INT IDENTITY(1,1) PRIMARY KEY,
    DescripcionCategoriaServicio VARCHAR(250),
    TipoOrden INT,

    CONSTRAINT FK_CategoriaServicio_TipoOrden
        FOREIGN KEY (TipoOrden)
        REFERENCES TipoOrden(TipoOrden)
);
GO
/*SERVICIO*/
CREATE TABLE Servicio(
    ServicoID INT IDENTITY (1,1) PRIMARY KEY,
    CategoriaServicioID INT,
    EstadoID INT,
    NombreServicio NVARCHAR(20),
    DescripcionServicio NVARCHAR(250),
    PrecioUnitarioEstimado DECIMAL(18,2),
    TiempoEstimado NVARCHAR(35),

   CONSTRAINT FK_Servicio_CategoriaServicio
        FOREIGN KEY (CategoriaServicioID)
        REFERENCES CategoriaServicio(CategoriaServicioID),

    CONSTRAINT FK_Servicio_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
);
GO

/*TIPO PRODUCTO VENTA*/
CREATE TABLE TipoProductoVenta(
	TipoProductoVenta INT IDENTITY (1,1) PRIMARY KEY,
	EstadoID INT,
	Descripcion NVARCHAR (250),

	CONSTRAINT FK_TipoProductoVenta_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
);
GO

CREATE UNIQUE INDEX UX_Usuario_CorreoNormalizado ON Usuario(CorreoNormalizado);
GO

CREATE TABLE ActivacionUsuario
(
    ActivacionUsuarioID INT IDENTITY(1,1) PRIMARY KEY,
    UsuarioID INT NOT NULL,
    TokenHash CHAR(64) NOT NULL,
    ExpiraUtc DATETIME2 NOT NULL,
    UsadoUtc DATETIME2 NULL,
    CONSTRAINT FK_ActivacionUsuario_Usuario FOREIGN KEY (UsuarioID) REFERENCES Usuario(UsuarioID)
);
GO

CREATE UNIQUE INDEX UX_ActivacionUsuario_TokenHash ON ActivacionUsuario(TokenHash);
GO

CREATE TABLE BitacoraSeguridad
(
    BitacoraSeguridadID BIGINT IDENTITY(1,1) PRIMARY KEY,
    UsuarioID INT NULL,
    CorreoIntentado NVARCHAR(254) NULL,
    ActorUsuarioID INT NULL,
    Evento NVARCHAR(50) NOT NULL,
    Detalle NVARCHAR(200) NULL,
    FechaUtc DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_BitacoraSeguridad_Usuario FOREIGN KEY (UsuarioID) REFERENCES Usuario(UsuarioID),
    CONSTRAINT FK_BitacoraSeguridad_Actor FOREIGN KEY (ActorUsuarioID) REFERENCES Usuario(UsuarioID)
);
GO

INSERT INTO CategoriaEstado(DescripcionCategoria, Nombre)
VALUES (N'Estados de cuentas de usuario', N'Acceso');
GO

INSERT INTO Estado(CategoriaEstadoID, NombreEstado)
SELECT CategoriaEstadoID, estado.NombreEstado
FROM CategoriaEstado
CROSS JOIN (VALUES (N'Pendiente'), (N'Activo'), (N'Inactivo')) estado(NombreEstado)
WHERE Nombre = N'Acceso';
GO

INSERT INTO Roles(Descripcion)
VALUES (N'Administrador'), (N'Operaciones'), (N'Técnico'), (N'Gerente'), (N'Facturación');
GO

/*PRODUCTO VENTA STOCK*/
CREATE TABLE ProductoVentaStok(
    ProductoVentaStok INT IDENTITY(1,1) PRIMARY KEY,
    TipoProductoVenta INT NOT NULL,
    EstadoID INT NOT NULL,
    NombreProducto NVARCHAR(100) NOT NULL,
    CantidadDisponible INT NOT NULL,

    CONSTRAINT CK_ProductoVentaStok_Cantidad
        CHECK (CantidadDisponible >= 0),

    CONSTRAINT FK_ProductoVentaStok_TipoProductoVenta
        FOREIGN KEY (TipoProductoVenta)
        REFERENCES TipoProductoVenta(TipoProductoVenta),

    CONSTRAINT FK_ProductoVentaStok_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
);
GO


/*PRODUCTO VENTA*/
CREATE TABLE ProductoVenta (
	ProductoVenta INT IDENTITY (1,1) PRIMARY KEY,
	TipoOrden INT,
	EstadoID INT,
	ProductoVentaStok INT,
	NombreProductoVenta NVARCHAR(100),
	PrecioUnitario FLOAT,

	    CONSTRAINT FK_ProductoVenta_TipoOrden
        FOREIGN KEY (TipoOrden)
        REFERENCES TipoOrden(TipoOrden),

    CONSTRAINT FK_ProductoVenta_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID),

    CONSTRAINT FK_ProductoVenta_ProductoVentaStock
        FOREIGN KEY (ProductoVentaStok)
        REFERENCES ProductoVentaStok(ProductoVentaStok)
);

/*ORDEN UNITARIA*/
CREATE TABLE OrdenUnitaria(
    OrdenUnitariaID INT IDENTITY(1,1) PRIMARY KEY,
    ServicioID INT,
    ProductoVenta INT,
    Fecha DATE,

    CONSTRAINT FK_OrdenUnitaria_Servicio
        FOREIGN KEY (ServicioID)
        REFERENCES Servicio(ServicoID),

    CONSTRAINT FK_OrdenUnitaria_ProductoVenta
        FOREIGN KEY (ProductoVenta)
        REFERENCES ProductoVenta(ProductoVenta)
)
GO

/*TIPO MATERIAL*/
CREATE TABLE TipoMaterial(
    TipoMaterialID INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion NVARCHAR(100)
)
GO

/*MATERIAL*/
CREATE TABLE Materiales(
    MaterialID INT IDENTITY(1,1) PRIMARY KEY,
    TipoMaterialID INT,
    CantidadDisponible INT,
    Descripcion NVARCHAR(250),
    PrecioUnitario DECIMAL(10,2),

    CONSTRAINT FK_Materiales_TipoMaterial
        FOREIGN KEY (TipoMaterialID)
        REFERENCES TipoMaterial(TipoMaterialID)
)
GO

/*MATERIAL SERVICIO*/
CREATE TABLE MaterialServicio(
    ServicioID INT,
    MaterialID INT,

    CONSTRAINT PK_MaterialServicio
        PRIMARY KEY (ServicioID, MaterialID),

    CONSTRAINT FK_MaterialServicio_Servicio
        FOREIGN KEY (ServicioID)
        REFERENCES Servicio(ServicoID),

    CONSTRAINT FK_MaterialServicio_Materiales
        FOREIGN KEY (MaterialID)
        REFERENCES Materiales(MaterialID)
)
GO

/*ORDEN COMPLETA*/
CREATE TABLE OrdenCompleta(
    OrdenCompletaID INT IDENTITY(1,1) PRIMARY KEY,
    EstadoID INT,
    Fecha DATE,
    HoraInicio TIME,
    Descripcion NVARCHAR(250),
    ClienteID INT,
    EmpresaID INT,

    CONSTRAINT FK_OrdenCompleta_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID),

    CONSTRAINT FK_OrdenCompleta_Cliente
        FOREIGN KEY (ClienteID)
        REFERENCES Cliente(ClienteID),

    CONSTRAINT FK_OrdenCompleta_Empresa
        FOREIGN KEY (EmpresaID)
        REFERENCES Empresa(EmpresaID)
)
GO

/*ORDEN MEDIA*/
CREATE TABLE OrdenMedia(
    OrdenUnitariaID INT,
    OrdenCompletaID INT,

    CONSTRAINT PK_OrdenMedia
        PRIMARY KEY (OrdenUnitariaID, OrdenCompletaID),

    CONSTRAINT FK_OrdenMedia_OrdenUnitaria
        FOREIGN KEY (OrdenUnitariaID)
        REFERENCES OrdenUnitaria(OrdenUnitariaID),

    CONSTRAINT FK_OrdenMedia_OrdenCompleta
        FOREIGN KEY (OrdenCompletaID)
        REFERENCES OrdenCompleta(OrdenCompletaID)
)
GO

/*TECNICO ORDEN*/
CREATE TABLE TecnicoOrden(
    TecnicoOrdenID INT IDENTITY(1,1) PRIMARY KEY,
    OrdenCompletaID INT,
    EmpleadoID INT,

    CONSTRAINT FK_TecnicoOrden_OrdenCompleta
        FOREIGN KEY (OrdenCompletaID)
        REFERENCES OrdenCompleta(OrdenCompletaID),

    CONSTRAINT FK_TecnicoOrden_Empleado
        FOREIGN KEY (EmpleadoID)
        REFERENCES Empleado(EmpleadoID)
)
GO

/*OBSERVACIONES*/

/*ESTA TABLA FUE CREADA PENSANDO PRINCIPALMENTE EN LOS REPORTES 
DE LOS TECNICOS HACIA LAS ORDENES, PERO TAMBIEN PUEDE SER USADA 
PARA QUE EL GERENTE HAGA SUS OBSERVACIONES*/
CREATE TABLE Observaciones(
    ObservacionID INT IDENTITY(1,1) PRIMARY KEY,
    TecnicoOrdenID INT,
    Detalles NVARCHAR(350),

    CONSTRAINT FK_Observaciones_TecnicoOrden
        FOREIGN KEY (TecnicoOrdenID)
        REFERENCES TecnicoOrden(TecnicoOrdenID)
)
GO

/*FACTURA INTERNA*/
CREATE TABLE FacturaInterna(
    FacturaInterna INT IDENTITY(1,1) PRIMARY KEY,
    OrdenCompletaID INT,
    PrecioTotal DECIMAL(10,2),
    ClienteID INT,
    EmpresaID INT,
    EstadoID INT,
    FechaEmision DATE,
    HoraEmision TIME,

    CONSTRAINT FK_FacturaInterna_OrdenCompleta
        FOREIGN KEY (OrdenCompletaID)
        REFERENCES OrdenCompleta(OrdenCompletaID),

    CONSTRAINT FK_FacturaInterna_Cliente
        FOREIGN KEY (ClienteID)
        REFERENCES Cliente(ClienteID),

    CONSTRAINT FK_FacturaInterna_Empresa
        FOREIGN KEY (EmpresaID)
        REFERENCES Empresa(EmpresaID),

    CONSTRAINT FK_FacturaInterna_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
)
GO

/*TIPO PAGO*/
CREATE TABLE TipoPago(
    TipoPagoID INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion NVARCHAR(100)
)
GO

/*ESTAS TABLAS SON COMO PARA DECIR SE PAGA DE CONTADO O POR PAGOS
  SI SE PAGA POR SIMPE, TARGETA O EFECTIVO, REALMENTE SON INTERCAMBIABLES
  SOLO HAY QUE ACORDAR CUAL EL CUAL*/

/*TIPO TRANSACCION*/
CREATE TABLE TipoTransaccion(
    TipoTransaccionID INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion NVARCHAR(100)
)
GO

/*PAGO*/
CREATE TABLE Pago(
    PagoID INT IDENTITY(1,1) PRIMARY KEY,
    TipoTransaccionID INT,
    TipoPagoID INT,

    CONSTRAINT FK_Pago_TipoTransaccion
        FOREIGN KEY (TipoTransaccionID)
        REFERENCES TipoTransaccion(TipoTransaccionID),

    CONSTRAINT FK_Pago_TipoPago
        FOREIGN KEY (TipoPagoID)
        REFERENCES TipoPago(TipoPagoID)
)
GO

/*FACTURA CLIENTE*/
CREATE TABLE FacturaCliente(
    FacturaClienteID INT IDENTITY(1,1) PRIMARY KEY,
    PagoID INT,
    ClienteID INT,
    EmpresaID INT,
    FacturaInterna INT,
    EstadoID INT,

    CONSTRAINT FK_FacturaCliente_Pago
        FOREIGN KEY (PagoID)
        REFERENCES Pago(PagoID),

    CONSTRAINT FK_FacturaCliente_Cliente
        FOREIGN KEY (ClienteID)
        REFERENCES Cliente(ClienteID),

    CONSTRAINT FK_FacturaCliente_Empresa
        FOREIGN KEY (EmpresaID)
        REFERENCES Empresa(EmpresaID),

    CONSTRAINT FK_FacturaCliente_FacturaInterna
        FOREIGN KEY (FacturaInterna)
        REFERENCES FacturaInterna(FacturaInterna),

    CONSTRAINT FK_FacturaCliente_Estado
        FOREIGN KEY (EstadoID)
        REFERENCES Estado(EstadoID)
)
GO
