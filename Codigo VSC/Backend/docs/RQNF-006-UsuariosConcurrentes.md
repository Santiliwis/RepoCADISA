# RQNF-006 — Soporte para 30 usuarios concurrentes

Requisito: el sistema deberá soportar al menos 30 usuarios concurrentes sin errores ni degradación superior al criterio de RQNF-005.
Criterio: prueba de carga con 30 sesiones concurrentes. Se considera cumplido con 0 errores y p95 ≤ 3 s en cada consulta, que es el límite de RQNF-005.

## Diferencia con la medición de RQNF-005

`Medir-RQNF005.ps1` inicia **una** sesión y la reparte entre varios hilos, y solo hace lecturas. Para RQNF-006 se escribió `Pruebas/Rendimiento/Carga-RQNF006.ps1`, en el que:

- cada uno de los 30 usuarios inicia sesión con **su propia cuenta**, cookie y token CSRF, como 30 personas en 30 navegadores;
- el recorrido depende del rol, y se mezclan lecturas con escrituras reales (crear órdenes);
- los 30 usuarios empiezan exactamente al mismo tiempo.

| Rol | Cuentas | Recorrido por vuelta |
|---|---:|---|
| Administrador | 5 | Sesión, listado y filtro de órdenes, detalle, buscar cliente por apellido, expediente, listado de servicios, disponibilidad, calendario, **exportar PDF** y **crear orden** |
| Operaciones | 20 | Igual que el Administrador, sin exportar PDF |
| Técnico | 5 | Sesión, su listado de órdenes y estados |

Antes de medir, un usuario hace una vuelta de calentamiento que no se cuenta, igual que en RQNF-005: la primera llamada compila las consultas de EF y los planes de SQL. El inicio de sesión tampoco se mide.

## Cómo se midió (28 de octubre de 2026)

| Elemento | Valor |
|---|---|
| Datos | Base desechable `CADISADB_RQNF006`, copia de `CADISADB_RQNF005`: 10 001 clientes, 500 servicios, 6 000 órdenes, 40 técnicos y 5 400 asignaciones (ver RQNF-005). |
| Cuentas | 30, creadas con `Pruebas/Rendimiento/Crear-UsuariosCarga.ps1`. |
| API | `dotnet run -c Release`, entorno Development, `http://localhost:5091`. |
| Equipo | Una sola laptop: SQL Server 2025 Express, la API y los 30 usuarios simulados compiten por la misma CPU. Es un escenario pesimista. |
| Carga | 30 usuarios × 10 vueltas, sin pausas entre solicitudes: 2 700 solicitudes, 250 de ellas escrituras. |

## Resultado: CUMPLE

**0 errores** en 2 700 solicitudes: 2 700 respuestas 2xx, las 250 órdenes creadas con 201 y los 50 PDF con 200. El p95 global fue de **496 ms** y ninguna solicitud tardó más de 1,2 s. La carga completa duró 16 s, unas 169 solicitudes por segundo.

| Consulta | Muestras | Errores | p50 ms | p95 ms | Máx ms |
|---|---:|---:|---:|---:|---:|
| Sesión actual | 300 | 0 | 14 | 146 | 741 |
| Órdenes: listado | 300 | 0 | 87 | 224 | 609 |
| Órdenes: filtro por estado | 250 | 0 | 112 | 278 | 1 007 |
| Órdenes: detalle | 250 | 0 | 74 | 142 | 654 |
| Órdenes: estados (Técnico) | 50 | 0 | 15 | 42 | 59 |
| **Órdenes: crear** (escritura) | 250 | 0 | 95 | 233 | 483 |
| Órdenes: exportar PDF | 50 | 0 | 287 | 407 | 496 |
| Clientes: buscar apellido | 250 | 0 | 496 | 811 | 1 193 |
| Clientes: expediente | 250 | 0 | 24 | 69 | 372 |
| Servicios: listado | 250 | 0 | 49 | 100 | 153 |
| Agenda: disponibilidad | 250 | 0 | 174 | 333 | 408 |
| Agenda: calendario | 250 | 0 | 160 | 301 | 712 |

Durante la prueba, el monitor de RQNF-009 revisó `/health/ready` cada 5 segundos y obtuvo 200 en todas las revisiones.

### Primera corrida, sin calentamiento

La primera corrida empezó con la API recién encendida y sin calentamiento. Tuvo también 0 errores, pero la búsqueda de clientes dio un p95 de 8,7 s:

- en la **primera vuelta**, los 30 usuarios pidieron la misma búsqueda a la vez, antes de que existieran el plan de SQL y la consulta compilada: p95 de 9 s;
- en las vueltas 2 a 10 bajó a entre 0,6 y 1 s.

Hubo además un pico aislado de 7,8 s en el listado de órdenes, en la cuarta vuelta, que no se repitió en la segunda corrida.

Riesgo para producción: justo después de reiniciar la API, las primeras búsquedas pueden tardar varios segundos si muchos usuarios entran a la vez. Se mitiga reiniciando fuera del horario de uso o con una solicitud de calentamiento al arrancar. Sigue vigente la recomendación de RQNF-005 de exigir al menos 3 caracteres en la búsqueda por nombre.

## Límite de inicio de sesión

La API permite **5 inicios de sesión por minuto por dirección IP** (protección contra fuerza bruta). Las 30 cuentas de la prueba salen de la misma computadora, así que el script entra de 5 en 5 y tarda unos 6 minutos en tener a todos dentro. En la realidad cada usuario entra desde su propia computadora y su propia IP, y no se ve afectado.

Hay una excepción: si la empresa sale a internet con una sola IP pública (NAT) y la API está fuera de su red, más de 5 personas que entren en el mismo minuto recibirían «demasiados intentos». Conviene revisarlo al definir el ambiente de producción. No se cambió en esta entrega.

## Cómo repetir la prueba

```powershell
# 1. Base desechable: restaurar una copia de CADISADB_RQNF005 como CADISADB_RQNF006 (ver RQNF-005 para crearla).
# 2. Cuentas de prueba (se niega a usar CADISADB)
$env:CADISA_PERF_PASSWORD = "<contraseña de prueba>"
.\Pruebas\Rendimiento\Crear-UsuariosCarga.ps1 -BaseDatos CADISADB_RQNF006

# 3. API contra la base desechable (otra terminal)
$env:ASPNETCORE_ENVIRONMENT = "Development"; $env:ASPNETCORE_URLS = "http://localhost:5091"
$env:ConnectionStrings__CadisaDb = "Server=localhost\SQLEXPRESS;Database=CADISADB_RQNF006;Integrated Security=True;Encrypt=True;TrustServerCertificate=True"
dotnet run -c Release --no-launch-profile --project ".\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj"

# 4. Carga (crea órdenes de verdad: solo en la base desechable)
.\Pruebas\Rendimiento\Carga-RQNF006.ps1 -BaseUrl http://localhost:5091 -Usuarios 30 -Iteraciones 10 -SalidaCsv .\carga-rqnf006.csv
```

El script termina con código 0 si cumple y 1 si no. `-SinEscrituras` repite la prueba solo con lecturas.

## Pendiente

Repetir la prueba en el espacio de pruebas equivalente a producción cuando exista, con la API y la base en un servidor y la carga desde otra máquina.
