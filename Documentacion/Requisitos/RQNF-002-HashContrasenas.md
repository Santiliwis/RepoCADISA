# RQNF-002 — Contraseñas con hash adaptativo y sal

Requisito: las contraseñas deberán almacenarse mediante hash adaptativo con sal; nunca como texto reversible.
Tipo: seguridad.
Criterio: inspección de base de datos y pruebas de autenticación sin presencia de contraseñas legibles.

## 1. Cómo se cumple

El sistema usa `PasswordHasher` de ASP.NET Core Identity en su formato V3, sin opciones que lo debiliten (no se configura `PasswordHasherOptions`):

| Característica | Valor | Por qué importa |
|---|---|---|
| Algoritmo | PBKDF2 con HMAC-SHA512 | Función de derivación diseñada para contraseñas; no se puede revertir. |
| Iteraciones | 100 000 (valor por defecto de .NET 10) | Es **adaptativo**: el costo está guardado en cada hash y se puede subir sin invalidar los existentes (`SuccessRehashNeeded`). |
| Sal | 16 bytes aleatorios por contraseña | Dos usuarios con la misma contraseña tienen hashes distintos; impide tablas precalculadas. |
| Subclave | 32 bytes | — |
| Almacenamiento | Base64 en `dbo.Usuario.PasswordHash` (84 caracteres) | Es la única columna de credenciales; no existe columna de contraseña en texto. |

Los tokens de activación y recuperación tampoco se guardan legibles: se almacena su SHA-256 (`TokenHash`) y son de un solo uso (RQNF-004).

### Dónde se calcula el hash

Hay dos puntos que escriben o leen `PasswordHash`, y ambos usan el mismo formato:

| Flujo | Hasher | Ubicación |
|---|---|---|
| Inicio de sesión, activación de cuenta, restablecimiento y administrador inicial (`BootstrapAdminAsync`) | `PasswordHasher<SecurityUser>` | `SGO.CADISA.Api/AuthenticationEndpoints.cs` |
| Cambiar contraseña (RM-01-05) | `IPasswordHasher<Usuario>` del contenedor | `Logicas/LogicaNegocio/UserModule/CambiarContraseña.cs`, `ComprobarUsuario.cs`; registro en `SGO.CADISA.Infrastructure/DependencyInjection.cs` |

La contraseña en texto solo existe en memoria durante la solicitud. No se escribe en registros ni en la bitácora: RQNF-016 comprueba que las respuestas no incluyan contraseñas y RQNF-013 guarda solo el evento (`ContrasenaCambiada`, `ResetContrasenaExitoso`).

## 2. Pruebas automatizadas

`SGO.CADISA.Api.Tests/RQNF002_HashContrasenasTests.cs` (9 ejecuciones). Cada prueba se ejecuta con los **dos** hashers del sistema:

| Prueba | Qué verifica |
|---|---|
| `ElHashUsaPbkdf2ConHmacSha512SalEIteracionesAdaptativas` | Lee la cabecera del hash: formato V3, HMAC-SHA512, al menos 100 000 iteraciones y sal de al menos 16 bytes. |
| `LaMismaContrasenaProduceHashesDistintosPorLaSal` | Dos hashes de la misma contraseña son diferentes. |
| `ElHashNoContieneLaContrasenaLegible` | La contraseña no aparece ni en el texto del hash ni en sus bytes decodificados. |
| `SoloLaContrasenaCorrectaVerificaContraElHash` | La contraseña correcta verifica; una variante (otro carácter o mayúsculas) falla. |
| `LaTablaUsuarioSoloGuardaElHashDeLaContrasena` | En el modelo de datos, `PasswordHash` es la única columna relacionada con contraseñas. |

## 3. Inspección de la base de datos

Consulta de solo lectura que no muestra ningún hash, solo totales:

    sqlcmd -S ".\SQLEXPRESS" -E -C -I -d CADISADB -Q "SELECT COUNT(*) AS Usuarios, SUM(CASE WHEN PasswordHash LIKE 'AQAAAA%' THEN 1 ELSE 0 END) AS FormatoV3, MIN(LEN(PasswordHash)) AS LargoMin, MAX(LEN(PasswordHash)) AS LargoMax, COUNT(DISTINCT PasswordHash) AS HashesDistintos FROM dbo.Usuario;"

`AQAAAA` es el inicio en Base64 de la cabecera V3 (byte `0x01`).

Resultado del 1 de diciembre de 2026:

| Base | Usuarios | Sin contraseña | Formato V3 | Largo | Hashes distintos |
|---|---:|---:|---:|---:|---:|
| `CADISADB` | 5 | 0 | 5 | 84 | 5 |
| `CADISADB_DEMO` | 4 | 0 | 4 | 84 | 4 |

La búsqueda de columnas con `pass`, `contras` o `clave` en `INFORMATION_SCHEMA.COLUMNS` solo devuelve `Usuario.PasswordHash` y la llave `RecuperacionContrasena.RecuperacionContrasenaID`.

## 4. Cómo reproducir

Desde `Codigo VSC/Backend`:

    dotnet test .\SGO.CADISA.Api.Tests\SGO.CADISA.Api.Tests.csproj --configuration Release --filter "FullyQualifiedName~RQNF002"

Resultado esperado: 9 pruebas correctas y 0 errores. Después, ejecutar la consulta de la sección 3: `FormatoV3` debe ser igual a `Usuarios` (menos las cuentas aún sin activar, que tienen `PasswordHash` nulo) y `HashesDistintos` igual a la cantidad de contraseñas.
