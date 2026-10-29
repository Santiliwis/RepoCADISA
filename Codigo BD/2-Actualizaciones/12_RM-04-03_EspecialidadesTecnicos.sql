USE CADISADB;
GO

IF OBJECT_ID(N'dbo.TecnicoEspecialidad', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TecnicoEspecialidad
    (
        EmpleadoID INT NOT NULL,
        CategoriaServicioID INT NOT NULL,
        CONSTRAINT PK_TecnicoEspecialidad
            PRIMARY KEY (EmpleadoID, CategoriaServicioID),
        CONSTRAINT FK_TecnicoEspecialidad_Empleado
            FOREIGN KEY (EmpleadoID) REFERENCES dbo.Empleado(EmpleadoID),
        CONSTRAINT FK_TecnicoEspecialidad_CategoriaServicio
            FOREIGN KEY (CategoriaServicioID)
            REFERENCES dbo.CategoriaServicio(CategoriaServicioID)
    );
END;
GO
