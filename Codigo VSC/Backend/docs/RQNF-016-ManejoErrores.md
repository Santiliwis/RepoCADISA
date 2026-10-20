# RQNF-016 — Manejo seguro y comprensible de errores

## Descripción

Los errores se muestran en lenguaje comprensible, con un identificador de
seguimiento, sin revelar trazas, secretos ni detalles internos del sistema.

## Criterio de validación

Pruebas de errores funcionales y técnicos con revisión de los mensajes
mostrados al usuario y de los registros internos.

## Solución implementada

### 1. Middleware de manejo de errores

`SGO.CADISA.Api/ErrorHandling/ErrorHandlingMiddleware.cs`

- Asigna un **identificador de seguimiento** (`X-Tracking-Id`) a cada solicitud.
- Captura excepciones no controladas antes de que lleguen al cliente.
- **Registra el error completo** (con stack trace) en el log del servidor.
- Devuelve al usuario un **mensaje limpio** y el identificador de seguimiento.
- Nunca expone el stack trace, la excepción original ni detalles internos.

### 2. Tracking ID en todas las respuestas

El header `X-Tracking-Id` viaja en cada respuesta (éxito o error). En los
errores controlados (`ProblemDetails`) el identificador se incluye en el
cuerpo JSON.

### 3. Mensajes comprensibles

Los mensajes mostrados al usuario son:

- **401 / 403:** "No tiene permiso para realizar esta operación."
- **400 / Validación:** mensaje específico por campo (ver RQNF-015).
- **500 / Error técnico:** "Ocurrió un error inesperado. Si el problema persiste, reporte el código de seguimiento al administrador."
- **Siempre incluye** el `trackingId` para que el soporte pueda buscarlo en los logs.

### 4. Qué NO se filtra al usuario

- ❌ Stack traces (`at SGO.CADISA...`, `at Microsoft...`)
- ❌ Nombres de clases internas
- ❌ Detalles de la base de datos (`SqlException`, `ClientConnectionId`)
- ❌ Connection strings
- ❌ Contraseñas, tokens o secretos
- ❌ Rutas internas del servidor

## Evidencia de ejecución

Comando: dotnet test
Resultado: Resumen de pruebas: total: 153; con errores: 0; correcto: 153.

## Pruebas específicas del RQNF-016

`SGO.CADISA.Api.Tests/RQNF016_ErrorHandlingTests.cs`

| Prueba | Verifica |
|---|---|
| RespuestaExitosaIncluyeHeaderTrackingId | El header `X-Tracking-Id` está en cada respuesta |
| CadaSolicitudGeneraTrackingIdUnico | Cada petición tiene un ID distinto |
| RespuestaNoRevelaTrazasNiDetallesInternos | El body no contiene stack traces, SqlException, passwords, connection strings |
| Error500DevuelveMensajeYTrackingId | Los errores técnicos devuelven mensaje limpio + ID |
| Respuesta401NoRevelaDetalles | 401 sin stack traces |
| Respuesta403NoRevelaDetalles | 403 sin stack traces |

## Cómo reproducir

    dotnet test

Resultado esperado: total: 153; con errores: 0; correcto: 153
