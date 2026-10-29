# RQNF-009 — Disponibilidad del sistema

Requisito: la solución deberá alcanzar al menos 99,5 % de disponibilidad mensual en producción, excluyendo mantenimientos comunicados.
Criterio: métrica mensual de disponibilidad registrada por monitoreo.

## Qué significa 99,5 %

| Mes | Minutos | Caída máxima permitida |
|---|---:|---:|
| 30 días | 43 200 | 216 min (3 h 36 min) |
| 31 días | 44 640 | 223 min (3 h 43 min) |

Los mantenimientos comunicados con anticipación no cuentan como caída.

## Cómo se mide

1. **Qué se revisa:** `GET /health/ready`. Responde 200 solo si la API está arriba **y** SQL Server responde (`CadisaDatabaseHealthCheck`). Si la base se cae, el sistema cuenta como caído aunque la API siga encendida, porque el usuario no puede trabajar. Para saber si solo el proceso está vivo existe `/health/live`; no se usa para la métrica.
2. **Monitor:** `Pruebas/Disponibilidad/Monitorear-Disponibilidad.ps1` revisa cada 60 s y agrega una línea por revisión a un CSV: fecha UTC, Arriba o Abajo, código HTTP, tiempo de respuesta y detalle del error. Una revisión que tarda más de 10 s cuenta como caída.
3. **Reporte mensual:** `Pruebas/Disponibilidad/Reporte-Disponibilidad.ps1` calcula, sin contar los mantenimientos:

   disponibilidad = revisiones arriba ÷ revisiones fuera de mantenimiento × 100

   El reporte también muestra:
   - cada incidente, con su inicio, fin y duración;
   - la cobertura del monitor, para saber si el monitor estuvo apagado parte del mes.

   Termina con CUMPLE o NO CUMPLE frente a la meta del 99,5 %.
4. **Mantenimientos comunicados:** se anotan en un CSV con las columnas `Inicio,Fin,Motivo`, en hora de Costa Rica. Ejemplo:

   ```csv
   Inicio,Fin,Motivo
   2026-11-14 22:00,2026-11-14 23:30,Actualización de la base de datos (avisado el 12-nov)
   ```

### Instalación en el ambiente de producción

El monitor tiene que correr en **otra máquina**: si corre en el mismo servidor y este se apaga, no queda registro de la caída. Lo instala quien administre ese ambiente, con el Programador de tareas de Windows y una tarea que se repite cada minuto:

```powershell
$accion = New-ScheduledTaskAction -Execute "powershell.exe" -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\Monitoreo\Monitorear-Disponibilidad.ps1" -UnaVez -Url https://<servidor>/health/ready -Archivo C:\Monitoreo\disponibilidad.csv'
$disparador = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 1)
Register-ScheduledTask -TaskName "SGO-CADISA disponibilidad" -Action $accion -Trigger $disparador
```

Reporte del mes:

```powershell
.\Reporte-Disponibilidad.ps1 -Archivo C:\Monitoreo\disponibilidad.csv -Mes 2026-11 -Mantenimientos C:\Monitoreo\mantenimientos.csv
```

Si el equipo prefiere un servicio externo gratuito (UptimeRobot, Better Stack u otro), sirve el mismo `/health/ready`. El servicio tiene que ver el servidor desde internet y exportar el historial del mes. Usar uno es decisión del equipo, porque es una cuenta externa.

## Qué ya ayuda a la disponibilidad

- `/health/live` y `/health/ready` ya existían en la API.
- Errores controlados (RQNF-016): una falla en una solicitud devuelve un `ProblemDetails` con su `trackingId` y no detiene la API.
- RQNF-006: con 30 usuarios concurrentes, `/health/ready` siguió respondiendo 200 durante toda la prueba (ver «Evidencia en desarrollo»).
- El correo tiene un tiempo límite de 15 s. Si el SMTP falla, recuperar contraseña no se queda bloqueado.

## Evidencia en desarrollo (28 de octubre de 2026)

Se probó contra la API local conectada a la base desechable `CADISADB_RQNF006`, con revisiones cada 5 segundos para ver resultados en minutos.

| Prueba | Resultado |
|---|---|
| 30 usuarios concurrentes (RQNF-006) | 144 revisiones durante la carga, las 144 «Arriba» (200, `Healthy`). La más lenta tardó 3,2 s. |
| API apagada a propósito | 48 revisiones seguidas «Abajo», con el motivo «el equipo de destino denegó expresamente dicha conexión». |
| Reporte sin mantenimientos | Disponibilidad 77,8 %, un incidente de 4 min con inicio, fin y motivo, advertencia de cobertura y **NO CUMPLE**. Es correcto: la caída no estaba avisada. |
| Reporte con el apagado anotado como mantenimiento | 48 revisiones excluidas, 100 % y **CUMPLE**. |

Límite observado: un reinicio de la API que duró menos de 5 segundos cayó entre dos revisiones y no quedó registrado. Con revisiones cada 60 s pasa lo mismo con caídas cortas. Para el 99,5 % mensual ese margen no cambia el resultado, porque se permiten más de 3 h 30 min de caída.

## Estado

**Implementado el monitoreo; la métrica real queda pendiente.** El requisito se mide en producción, y el espacio de pruebas equivalente a producción todavía no existe. Cuando exista:

1. instalar el monitor en otra máquina;
2. dejarlo correr un mes completo;
3. adjuntar la salida de `Reporte-Disponibilidad.ps1` como evidencia de cumplimiento.

Los resultados de esta sección son de una laptop de desarrollo y solo prueban que la medición funciona.
