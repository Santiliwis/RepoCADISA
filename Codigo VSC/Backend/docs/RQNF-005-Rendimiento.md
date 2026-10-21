# RQNF-005 — Tiempo de respuesta de consultas

Requisito: el 95 % de las consultas interactivas debe responder en 3 segundos o menos bajo la carga objetivo.
Criterio: prueba con datos representativos; percentil 95 (p95) ≤ 3 s.

## Cómo se midió (4 de octubre de 2026)

| Elemento | Valor |
|---|---|
| Datos | Base desechable `CADISADB_RQNF005`: copia de `CADISADB` más `Codigo BD/Pruebas/RQNF005_DatosRepresentativos.sql`. Contiene 10 001 clientes (7 001 personas físicas, 3 000 jurídicas) y 500 servicios ficticios. |
| API | `dotnet run -c Release`, entorno Development, HTTP en `localhost:5091`. |
| Herramienta | `Pruebas/Rendimiento/Medir-RQNF005.ps1`: inicia sesión una vez, repite 14 consultas GET y calcula p50, p95 y máximo. Admite varias sesiones en paralelo y no necesita dependencias nuevas. |
| Equipo | Una sola laptop: SQL Server 2025 Express, la API y el generador de carga compiten por la misma CPU. Los tiempos con concurrencia son pesimistas. |
| Carga | 1, 10 y 30 sesiones simultáneas. La carga de 30 usuarios corresponde a RQNF-006 (otro sprint); aquí se usa como referencia exigente. |

Consultas medidas: sesión actual, estado del sistema, usuarios, provincias, cantones, distritos, tipos de pago, categorías de servicio, expediente de cliente y cinco búsquedas de clientes: término amplio «a», apellido, empresa, cédula exacta y última página.

## Resultado

**CUMPLE.** Todas las consultas tienen p95 ≤ 3 s con 1, 10 y 30 sesiones. Las consultas que no son búsqueda de clientes responden con p95 menor de 90 ms incluso con 30 sesiones.

La búsqueda de clientes era la única cercana al límite. Con 30 sesiones, el p95 de una búsqueda de una sola letra llegaba a 2,85 s. Se optimizó, y en la tabla se comparan los p95 con 30 sesiones:

| Búsqueda | Original (sin índices) | Final (código + índices) |
|---|---:|---:|
| Cédula exacta | 1 703 ms | **291 ms** |
| Empresa («Constructora») | 1 744 ms | **842 ms** |
| Apellido («Rodríguez») | 1 832 ms | **1 183 ms** |
| Término amplio («a», 9 931 coincidencias) | 2 847 ms | **2 704 ms** |
| Última página del término amplio | 2 613 ms | 2 631 ms |
| p95 global (14 consultas) | 1 987 ms | 2 070 ms |

Con 1 sesión, el p95 de la cédula exacta pasó de 330 ms a 45 ms. El de empresa pasó de 326 ms a 141 ms y el de apellido de 285 ms a 227 ms. El término amplio quedó en 490 ms, frente a 404 ms antes.

## Causa y cambios

- **Causa:** `BusquedaClienteAD` unía las 9 tablas del cliente para **todas** las filas y después filtraba con un `OR` que mezclaba cédula, teléfono, correo y nombre. Por eso SQL no podía usar índices, ni siquiera para buscar una cédula exacta: 30 000 lecturas lógicas por búsqueda.
- **Código:** se cambió solo `Codigo VSC/Backend/SGO.CADISA.Infrastructure/Persistence/AccesoDatos/BusquedaClienteAD.cs`.
  1. Primero se buscan las coincidencias exactas (cédula, teléfono o correo) con una consulta por igualdad.
  2. Si no hay exactas, se filtra por nombre o razón social **antes** de unir las demás tablas.
  3. El orden, el conteo y la paginación siguen en memoria, igual que antes, para no cambiar el orden de los resultados.
- **Índices:** `Codigo BD/RQNF005_IndicesBusquedaClientes.sql`, que se puede repetir sin efecto adicional. Crea 6 índices para las columnas que compara la búsqueda exacta: `Correo.Correo`, `Persona.NumeroTelefono`, `Persona.CorreoID`, `Empresa.Cedula`, `Empresa.NumeroTelefono` y `Empresa.CorreoID`.
- **Probado y descartado:**
  - Paginar en SQL con `UNION ALL`: la última página empeoró de 444 ms a 883 ms porque obliga a ordenar todas las filas ya unidas.
  - Índices en `Cliente.Cedula` y `Cliente.EmpresaID`: hacían más lentas las búsquedas amplias.

## Equivalencia funcional

Se ejecutaron en paralelo la versión anterior (`1fffb36`) y la nueva contra la misma base, con 20 casos:
- paginación normal, profunda y fuera de rango;
- tamaño de página mayor a 50 y página 0;
- apellidos con tilde y término con espacios;
- cédula, teléfono y correo exactos de persona y de empresa;
- un cliente real y términos sin resultados o vacíos.

**Las respuestas JSON fueron idénticas byte a byte en los 20 casos.** Las 165 pruebas de API y las 2 de aplicación siguen aprobadas.

## Límites y recomendaciones

- La búsqueda de una sola letra sigue siendo la más costosa: 2,7 s de p95 con 30 sesiones en la laptop. Recomendación para RM-02-03 (Roberto): exigir al menos 3 caracteres en búsquedas por nombre desde la interfaz. No se aplicó porque cambia el comportamiento acordado de la historia.
- Las consultas de órdenes (RM-04-03 y RM-04-05) deben medirse con este mismo script cuando existan. Hay que paginar en SQL solo si el orden se puede expresar en SQL, usar `AsNoTracking` y proyectar solo las columnas necesarias.
- Medición hecha en una sola laptop de desarrollo, no en un ambiente equivalente a producción. Se repetirá en el espacio de pruebas del Sprint 3.

## Cómo repetir la medición

```powershell
# 1. Base desechable (desde una copia de CADISADB) y datos ficticios
sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\Pruebas\RQNF005_DatosRepresentativos.sql"
sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\RQNF005_IndicesBusquedaClientes.sql"

# 2. API contra la base desechable (otra terminal); el administrador se crea solo si la base no tiene usuarios
$env:ASPNETCORE_ENVIRONMENT = "Development"; $env:ASPNETCORE_URLS = "http://localhost:5091"
$env:ConnectionStrings__CadisaDb = "Server=localhost;Database=CADISADB_RQNF005;Integrated Security=True;Encrypt=True;TrustServerCertificate=True"
$env:BootstrapAdmin__Email = "admin@rqnf005.test"; $env:BootstrapAdmin__Password = "<contraseña de prueba>"
dotnet run -c Release --no-launch-profile --project ".\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"

# 3. Medición
$env:CADISA_PERF_PASSWORD = "<contraseña de prueba>"
.\Pruebas\Rendimiento\Medir-RQNF005.ps1 -Email admin@rqnf005.test -Concurrencia 10 -Repeticiones 10
```
