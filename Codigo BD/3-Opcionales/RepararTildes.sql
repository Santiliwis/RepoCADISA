/*
  Repara textos con tildes guardados mal (por ejemplo "San SebastiÃ¡n" -> "San Sebastián").
  Causa: los scripts se ejecutaron con sqlcmd sin -f 65001, que lee el archivo UTF-8 como ANSI.

  Solo usa códigos de carácter (NCHAR), así que funciona aunque sqlcmd lea mal este archivo.
  Toca únicamente filas que contienen "Ã" en las tres columnas afectadas. Se puede repetir.
*/
USE CADISADB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @A NCHAR(1) = NCHAR(195);
DECLARE @Mapa TABLE (Malo NVARCHAR(2), Bueno NCHAR(1));
INSERT @Mapa VALUES
    (@A + NCHAR(161),  NCHAR(225)),  -- á
    (@A + NCHAR(169),  NCHAR(233)),  -- é
    (@A + NCHAR(173),  NCHAR(237)),  -- í
    (@A + NCHAR(179),  NCHAR(243)),  -- ó
    (@A + NCHAR(186),  NCHAR(250)),  -- ú
    (@A + NCHAR(177),  NCHAR(241)),  -- ñ
    (@A + NCHAR(188),  NCHAR(252)),  -- ü
    (@A + NCHAR(129),  NCHAR(193)),  -- Á
    (@A + NCHAR(8240), NCHAR(201)),  -- É
    (@A + NCHAR(141),  NCHAR(205)),  -- Í
    (@A + NCHAR(8220), NCHAR(211)),  -- Ó
    (@A + NCHAR(353),  NCHAR(218)),  -- Ú
    (@A + NCHAR(8216), NCHAR(209));  -- Ñ

SELECT 'Antes' AS Momento,
    (SELECT COUNT(*) FROM dbo.Distrito        WHERE NombreDistrito       LIKE N'%' + @A + N'%') AS Distritos,
    (SELECT COUNT(*) FROM dbo.CategoriaEstado WHERE DescripcionCategoria LIKE N'%' + @A + N'%') AS Categorias,
    (SELECT COUNT(*) FROM dbo.Estado          WHERE Descripcion          LIKE N'%' + @A + N'%') AS Estados;

BEGIN TRANSACTION;

DECLARE @Malo NVARCHAR(2), @Bueno NCHAR(1);
DECLARE mapa CURSOR LOCAL FAST_FORWARD FOR SELECT Malo, Bueno FROM @Mapa;
OPEN mapa;
FETCH NEXT FROM mapa INTO @Malo, @Bueno;
WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE dbo.Distrito
    SET NombreDistrito = REPLACE(NombreDistrito COLLATE Latin1_General_100_BIN2, @Malo, @Bueno)
    WHERE NombreDistrito COLLATE Latin1_General_100_BIN2 LIKE N'%' + @Malo + N'%';

    UPDATE dbo.CategoriaEstado
    SET DescripcionCategoria = REPLACE(DescripcionCategoria COLLATE Latin1_General_100_BIN2, @Malo, @Bueno)
    WHERE DescripcionCategoria COLLATE Latin1_General_100_BIN2 LIKE N'%' + @Malo + N'%';

    UPDATE dbo.Estado
    SET Descripcion = REPLACE(Descripcion COLLATE Latin1_General_100_BIN2, @Malo, @Bueno)
    WHERE Descripcion COLLATE Latin1_General_100_BIN2 LIKE N'%' + @Malo + N'%';

    FETCH NEXT FROM mapa INTO @Malo, @Bueno;
END;
CLOSE mapa;
DEALLOCATE mapa;

COMMIT TRANSACTION;

SELECT 'Despues' AS Momento,
    (SELECT COUNT(*) FROM dbo.Distrito        WHERE NombreDistrito       LIKE N'%' + @A + N'%') AS Distritos,
    (SELECT COUNT(*) FROM dbo.CategoriaEstado WHERE DescripcionCategoria LIKE N'%' + @A + N'%') AS Categorias,
    (SELECT COUNT(*) FROM dbo.Estado          WHERE Descripcion          LIKE N'%' + @A + N'%') AS Estados;
GO
