/*
  RQNF-005: datos ficticios representativos para medir tiempos de respuesta.

  SOLO para una base desechable (por ejemplo CADISADB_RQNF005, restaurada desde una copia).
  El script se niega a ejecutarse sobre CADISADB.

  Uso:
    sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\Pruebas\RQNF005_DatosRepresentativos.sql"

  Volumen por defecto: 7 000 personas físicas, 3 000 personas jurídicas y 500 servicios.
  Todos los correos terminan en @rqnf005.test y las cédulas empiezan con 0 (no válidas en Costa Rica).
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() = N'CADISADB'
BEGIN
    RAISERROR(N'RQNF005: este script no se ejecuta sobre CADISADB. Use una base desechable.', 16, 1);
    RETURN;
END;

IF EXISTS (SELECT 1 FROM dbo.Correo WHERE Correo LIKE N'%@rqnf005.test')
BEGIN
    RAISERROR(N'RQNF005: la base ya tiene los datos de prueba.', 16, 1);
    RETURN;
END;

DECLARE @Personas INT = 7000;
DECLARE @Empresas INT = 3000;
DECLARE @Servicios INT = 500;

DECLARE @EstadoCliente INT = (
    SELECT TOP 1 e.EstadoID FROM dbo.Estado e
    JOIN dbo.CategoriaEstado c ON c.CategoriaEstadoID = e.CategoriaEstadoID
    WHERE c.Nombre = N'Cliente' AND e.NombreEstado = N'Activo');
DECLARE @EstadoServicio INT = (
    SELECT TOP 1 e.EstadoID FROM dbo.Estado e
    JOIN dbo.CategoriaEstado c ON c.CategoriaEstadoID = e.CategoriaEstadoID
    WHERE c.Nombre = N'Servicios' AND e.NombreEstado = N'Activo');
DECLARE @Categoria INT = (SELECT MIN(CategoriaServicioID) FROM dbo.CategoriaServicio);
DECLARE @Distritos INT = (SELECT COUNT(*) FROM dbo.Distrito);

IF @EstadoCliente IS NULL OR @EstadoServicio IS NULL OR @Categoria IS NULL OR @Distritos = 0
BEGIN
    RAISERROR(N'RQNF005: faltan catálogos. Ejecute antes RM-02-01_Clientes.sql y RegistrarServicios.sql.', 16, 1);
    RETURN;
END;

BEGIN TRANSACTION;

CREATE TABLE #N (n INT PRIMARY KEY);
WITH d AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n))
INSERT INTO #N (n)
SELECT a.n + 10 * b.n + 100 * c.n + 1000 * e.n + 1
FROM d a CROSS JOIN d b CROSS JOIN d c CROSS JOIN d e
WHERE a.n + 10 * b.n + 100 * c.n + 1000 * e.n + 1 <= @Personas + @Empresas;

DECLARE @Nombres TABLE (i INT PRIMARY KEY, v NVARCHAR(40));
INSERT INTO @Nombres VALUES (0,N'Ana'),(1,N'Luis'),(2,N'María'),(3,N'José'),(4,N'Sofía'),(5,N'Carlos'),
    (6,N'Daniela'),(7,N'Andrés'),(8,N'Valeria'),(9,N'Jorge'),(10,N'Camila'),(11,N'Diego'),(12,N'Laura'),
    (13,N'Pablo'),(14,N'Fernanda'),(15,N'Esteban'),(16,N'Gabriela'),(17,N'Mauricio'),(18,N'Paola'),(19,N'Ricardo');
DECLARE @Apellidos TABLE (i INT PRIMARY KEY, v NVARCHAR(40));
INSERT INTO @Apellidos VALUES (0,N'Rodríguez'),(1,N'Vargas'),(2,N'Jiménez'),(3,N'Mora'),(4,N'Rojas'),
    (5,N'Solano'),(6,N'Araya'),(7,N'Castro'),(8,N'Chaves'),(9,N'Quesada'),(10,N'Alfaro'),(11,N'Herrera'),
    (12,N'Calderón'),(13,N'Salas'),(14,N'Campos'),(15,N'Méndez'),(16,N'Navarro'),(17,N'Segura'),
    (18,N'Brenes'),(19,N'Fallas'),(20,N'Ulate'),(21,N'Murillo'),(22,N'Porras');
DECLARE @Giros TABLE (i INT PRIMARY KEY, v NVARCHAR(60));
INSERT INTO @Giros VALUES (0,N'Servicios Corporativos'),(1,N'Distribuidora'),(2,N'Inmobiliaria'),
    (3,N'Comercializadora'),(4,N'Clínica'),(5,N'Constructora'),(6,N'Hotelera'),(7,N'Logística'),
    (8,N'Restaurantes'),(9,N'Consultores');

-- Correos y direcciones (una por cliente)
INSERT INTO dbo.Correo (TipoCorreo, Correo)
SELECT N'Principal', CONCAT(N'cliente', n, N'@rqnf005.test') FROM #N;

INSERT INTO dbo.Direccion (DistritoID, DireccionExacta)
SELECT dis.DistritoID, CONCAT(N'RQNF005 dirección ', x.n, N', 100 m norte del parque')
FROM #N x
CROSS APPLY (
    SELECT DistritoID FROM dbo.Distrito
    ORDER BY DistritoID OFFSET (x.n % @Distritos) ROWS FETCH NEXT 1 ROWS ONLY) dis;

CREATE TABLE #Ref (n INT PRIMARY KEY, CorreoID INT, DireccionID INT);
INSERT INTO #Ref (n, CorreoID, DireccionID)
SELECT x.n, c.CorreoID, d.DireccionID
FROM #N x
JOIN dbo.Correo c ON c.Correo = CONCAT(N'cliente', x.n, N'@rqnf005.test')
JOIN dbo.Direccion d ON d.DireccionExacta = CONCAT(N'RQNF005 dirección ', x.n, N', 100 m norte del parque');

-- Teléfonos (Persona y Empresa los referencian)
INSERT INTO dbo.Telefono (NumeroTelefono, TipoNumero)
SELECT CASE WHEN n <= @Personas
            THEN CONCAT('8', RIGHT(CONCAT('0000000', n), 7))
            ELSE CONCAT('2', RIGHT(CONCAT('0000000', n), 7)) END,
       N'Principal'
FROM #N;

-- Personas físicas: n = 1 .. @Personas
INSERT INTO dbo.Persona (Cedula, Nombre, Apellido1, Apellido2, NumeroTelefono, CorreoID, EstadoID)
SELECT CONCAT('0', RIGHT(CONCAT('00000000', r.n), 8)),
       nom.v, ap1.v, ap2.v,
       CONCAT('8', RIGHT(CONCAT('0000000', r.n), 7)),
       r.CorreoID, @EstadoCliente
FROM #Ref r
JOIN @Nombres nom ON nom.i = r.n % 20
JOIN @Apellidos ap1 ON ap1.i = (r.n / 20) % 23
JOIN @Apellidos ap2 ON ap2.i = (r.n / 7) % 23
WHERE r.n <= @Personas;

INSERT INTO dbo.Cliente (TipoClienteID, Cedula, DireccionID, EstadoID, EmpresaID, TipoPagoID)
SELECT 1, CONCAT('0', RIGHT(CONCAT('00000000', r.n), 8)), r.DireccionID, @EstadoCliente, NULL,
       (SELECT MIN(TipoPagoID) FROM dbo.TipoPago) + r.n % 2
FROM #Ref r
WHERE r.n <= @Personas;

-- Personas jurídicas: n = @Personas + 1 .. @Personas + @Empresas
INSERT INTO dbo.Empresa (TipoClienteID, CantonID, NumeroTelefono, EstadoID, DireccionID, Cedula, RazonSocial, CorreoID)
SELECT 2, dis.CantonID,
       CONCAT('2', RIGHT(CONCAT('0000000', r.n), 7)),
       @EstadoCliente, r.DireccionID,
       CONCAT('0399', RIGHT(CONCAT('000000', r.n), 6)),
       CONCAT(g.v, N' ', ap.v, N' ', r.n, N' S.A.'),
       r.CorreoID
FROM #Ref r
JOIN dbo.Direccion d ON d.DireccionID = r.DireccionID
JOIN dbo.Distrito dis ON dis.DistritoID = d.DistritoID
JOIN @Giros g ON g.i = r.n % 10
JOIN @Apellidos ap ON ap.i = (r.n / 10) % 23
WHERE r.n > @Personas;

INSERT INTO dbo.Cliente (TipoClienteID, Cedula, DireccionID, EstadoID, EmpresaID, TipoPagoID)
SELECT 2, NULL, e.DireccionID, @EstadoCliente, e.EmpresaID,
       (SELECT MIN(TipoPagoID) FROM dbo.TipoPago) + e.EmpresaID % 2
FROM dbo.Empresa e
WHERE e.Cedula LIKE '0399%';

-- Servicios
INSERT INTO dbo.Servicio (CategoriaServicioID, EstadoID, NombreServicio, DescripcionServicio,
    PrecioUnitarioEstimado, TiempoEstimado, Codigo, UnidadCobro, Impuesto)
SELECT @Categoria, @EstadoServicio,
       CONCAT(N'Limpieza RQNF005 ', n),
       N'Servicio ficticio para pruebas de rendimiento.',
       15000 + (n % 40) * 2500, N'2 horas',
       CONCAT(N'RQNF-', RIGHT(CONCAT('0000', n), 4)),
       N'Servicio', 13
FROM #N
WHERE n <= @Servicios;

COMMIT TRANSACTION;

SELECT
    (SELECT COUNT(*) FROM dbo.Cliente) AS Clientes,
    (SELECT COUNT(*) FROM dbo.Cliente WHERE TipoClienteID = 1) AS PersonasFisicas,
    (SELECT COUNT(*) FROM dbo.Cliente WHERE TipoClienteID = 2) AS PersonasJuridicas,
    (SELECT COUNT(*) FROM dbo.Servicio) AS Servicios;
