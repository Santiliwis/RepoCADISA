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
| Carga | 1, 10 y 30 sesiones simultáneas. Aquí las 30 sesiones son una sola cuenta repartida en hilos. La prueba con 30 usuarios reales, cada uno con su cuenta, está en `RQNF-006-UsuariosConcurrentes.md`. |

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
- **Índices:** `Codigo BD/2-Actualizaciones/14_RQNF005_IndicesBusquedaClientes.sql`, que se puede repetir sin efecto adicional. Crea 6 índices para las columnas que compara la búsqueda exacta: `Correo.Correo`, `Persona.NumeroTelefono`, `Persona.CorreoID`, `Empresa.Cedula`, `Empresa.NumeroTelefono` y `Empresa.CorreoID`.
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
- Las consultas de órdenes y agenda ya están medidas; ver la sección siguiente.
- Medición hecha en una sola laptop de desarrollo, no en un ambiente equivalente a producción. Se repetirá en el espacio de pruebas del Sprint 3.

## Órdenes y agenda (21 de octubre de 2026)

**Datos:** `CADISADB_RQNF005` actualizada con los scripts del Sprint 2 y con `Codigo BD/Pruebas/RQNF005_OrdenesRepresentativas.sql`:
- 6 000 órdenes repartidas entre 120 días antes y 60 días después de la medición;
- 40 técnicos y 5 400 asignaciones;
- se suman a los 10 001 clientes y 500 servicios anteriores.

**Consultas nuevas en `Medir-RQNF005.ps1`:**
- órdenes: primera y última página, filtros por estado, cliente, técnico y fechas, búsqueda por número, detalle y técnicos asignables;
- agenda: opciones y disponibilidad.

**Resultado inicial: NO CUMPLÍA.** La última página del listado de órdenes tenía estos p95:

| Sesiones | Original | Final |
|---:|---:|---:|
| 1 | 1 348 ms | **9 ms** |
| 10 | 3 347 ms | **41 ms** |
| 30 | 11 059 ms | **135 ms** |

**Causa:** el listado calculaba el nombre del cliente, el estado y el técnico con subconsultas **para todas las órdenes** antes de saltar a la página pedida. En una sola ejecución eran 1 065 ms y 61 575 lecturas en `TecnicoOrden`, que no tenía índices. Pedir primero solo los ID de la página tarda 6 ms.

**Cambios:**
- `ObtenerOrdenesServicioAD.ListAsync`:
  1. primero pagina solo por ID, con el mismo orden: fecha descendente y luego número de orden;
  2. después arma el resumen únicamente de esas filas y conserva el orden de la página.
- `Codigo BD/2-Actualizaciones/15_RQNF005_IndicesOrdenes.sql`: dos índices en `TecnicoOrden` (por orden y por empleado). El script se puede repetir. **Hay que ejecutarlo en cada `CADISADB`.**

**Equivalencia:** se compararon 11 respuestas de `GET /api/ordenes` antes y después del cambio, con la misma base:
- primera, segunda, intermedia, última y fuera de rango;
- tamaño de página 100;
- filtros por estado, cliente, técnico, fecha y número.

**Las 11 respuestas fueron idénticas byte a byte.** El backend pasa 214 de 214 pruebas.

**Resultado final con 30 sesiones: CUMPLE.** Todas las consultas quedan con p95 ≤ 3 s:

| Consulta | p95 con 30 sesiones |
|---|---:|
| Órdenes: primera página | 129 ms |
| Órdenes: última página | 135 ms |
| Órdenes: filtro por estado / cliente / técnico / fechas | 174 / 94 / 115 / 99 ms |
| Órdenes: buscar por número | 162 ms |
| Órdenes: detalle | 176 ms |
| Agenda: opciones / disponibilidad | 92 / 256 ms |
| p95 global (25 consultas) | 1 187 ms |

La consulta más lenta sigue siendo la búsqueda de clientes con una sola letra: 1 604 ms con 30 sesiones.

**Límites:**
- Todas las órdenes de prueba quedaron en estado «Pendiente», porque la copia solo tenía ese estado de órdenes. El costo del filtro no depende del nombre del estado.
- Los scripts de `Codigo BD` empiezan con `USE CADISADB;`. Para aplicarlos a la base desechable se usaron copias sin esa línea; de lo contrario, se ejecutan sobre `CADISADB` aunque se indique `-d CADISADB_RQNF005`.

## Cómo repetir la medición

```powershell
# 1. Base desechable (desde una copia de CADISADB) y datos ficticios
sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\Pruebas\RQNF005_DatosRepresentativos.sql"
sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\2-Actualizaciones\14_RQNF005_IndicesBusquedaClientes.sql"
sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\Pruebas\RQNF005_OrdenesRepresentativas.sql"
sqlcmd -S localhost -E -C -I -b -f 65001 -d CADISADB_RQNF005 -i "Codigo BD\2-Actualizaciones\15_RQNF005_IndicesOrdenes.sql"
# Si -OrdenId, -ClienteConOrdenes o -TecnicoConOrdenes no existen en su base, páselos al script de medición.

# 2. API contra la base desechable (otra terminal); el administrador se crea solo si la base no tiene usuarios
$env:ASPNETCORE_ENVIRONMENT = "Development"; $env:ASPNETCORE_URLS = "http://localhost:5091"
$env:ConnectionStrings__CadisaDb = "Server=localhost;Database=CADISADB_RQNF005;Integrated Security=True;Encrypt=True;TrustServerCertificate=True"
$env:BootstrapAdmin__Email = "admin@rqnf005.test"; $env:BootstrapAdmin__Password = "<contraseña de prueba>"
dotnet run -c Release --no-launch-profile --project ".\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"

# 3. Medición
$env:CADISA_PERF_PASSWORD = "<contraseña de prueba>"
.\Pruebas\Rendimiento\Medir-RQNF005.ps1 -Email admin@rqnf005.test -Concurrencia 10 -Repeticiones 10
```

## Consultas nuevas (28 de octubre de 2026)

Se agregaron dos consultas interactivas. Siguen las tres reglas del requisito: `AsNoTracking`, proyección solo de las columnas que muestra la pantalla y volumen acotado.

- `GET /api/servicios` (listado de Servicios): un solo `SELECT` con los nombres de categoría y estado ya unidos, sin consultas por fila. Devuelve el catálogo completo porque es pequeño (decenas de servicios); los filtros se aplican en el navegador sin volver a llamar a la API.
- `GET /api/agenda/calendario?desde=&hasta=` (calendario de la Agenda): rango máximo de seis semanas (la API responde 400 si se pide más). Hace una consulta para las asignaciones del rango y otra para las duraciones de esas órdenes, igual que la consulta de disponibilidad ya medida.

Se midieron en la prueba de RQNF-006, con 30 usuarios y la base de 6 000 órdenes. El p95 fue de 100 ms en el listado de servicios y de 301 ms en el calendario (ver `RQNF-006-UsuariosConcurrentes.md`).
