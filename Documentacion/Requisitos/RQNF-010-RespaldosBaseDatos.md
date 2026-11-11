# RQNF-010 — Respaldos automáticos diarios y política de retención

Requisito: la base de datos deberá contar con respaldos automáticos diarios y una política documentada de retención.
Tipo: confiabilidad.
Criterio: revisión mensual de los respaldos y evidencia de la política de retención configurada.

## Política de retención

| Tipo | Frecuencia | Se conserva | Dónde |
|---|---|---|---|
| Diario | Todos los días, 02:00 | 30 días | `Diarios\` |
| Mensual | El primer respaldo de cada mes | 12 meses | `Mensuales\` |

- El respaldo es completo, con `CHECKSUM`, y se comprueba al terminar con `RESTORE VERIFYONLY`.
- La retención solo se aplica después de un respaldo verificado. Si el respaldo de un día falla, no se borra nada y la falla queda en `respaldos.csv`.
- Los valores (30 días, 12 meses) son los parámetros `-DiasDiarios` y `-MesesMensuales` de la tarea programada; esa tarea es la evidencia de la política configurada.
- Con la base actual (~1 MB) el espacio es insignificante. Si crece, revisar el espacio libre del destino en la revisión mensual.
- Los plazos (30 días y 12 meses) son una propuesta del equipo. Antes de producción deben aprobarse en conjunto con la política de conservación de [RQNF-014](RQNF-014-ProteccionDatos.md), porque una copia de seguridad también contiene datos personales y no debe conservarse más de lo necesario.

## Cómo funciona

`Codigo BD/Respaldos/Respaldar-BaseDatos.ps1`:

1. Ejecuta `BACKUP DATABASE CADISADB` y escribe un archivo `CADISADB_AAAAMMDD_HHMMSS.bak` en `Diarios\` (con compresión si la edición de SQL Server la admite).
2. Verifica el archivo con `RESTORE VERIFYONLY ... WITH CHECKSUM`.
3. Guarda una copia en `Mensuales\` si el mes aún no tiene una.
4. Elimina de cada carpeta lo que supera su plazo.
5. Agrega una fila a `respaldos.csv`: fecha UTC, `Correcto` o `Fallo`, archivo, tamaño y detalle. Si falla, termina con código de salida 1 y borra el archivo parcial.

No usa SQL Server Agent porque no todas las ediciones lo incluyen (Express no); se programa con el Programador de tareas de Windows.

## Instalación en producción

La instala quien administre el servidor, en una ventana de PowerShell con permisos de administrador:

```powershell
$accion = New-ScheduledTaskAction -Execute "powershell.exe" -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\Respaldos\Respaldar-BaseDatos.ps1" -Servidor localhost -BaseDatos CADISADB -Destino D:\Respaldos\CADISADB -DiasDiarios 30 -MesesMensuales 12'
$disparador = New-ScheduledTaskTrigger -Daily -At 2:00
$ajustes = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 2)
Register-ScheduledTask -TaskName "SGO-CADISA respaldo diario" -Action $accion -Trigger $disparador -Settings $ajustes -User "<cuenta de servicio>" -Password "<clave>" -RunLevel Highest
```

Requisitos:

- La cuenta de la tarea necesita `BACKUP DATABASE` sobre `CADISADB` (rol `db_backupoperator`), y la cuenta del servicio de SQL Server necesita escritura en el destino.
- `-StartWhenAvailable` recupera un respaldo perdido si el servidor estaba apagado a las 02:00.
- Lo recomendable es que el destino esté **en otro disco o equipo** distinto al de los datos. Si el disco falla, un respaldo en el mismo disco se pierde también. Además, copiar periódicamente la carpeta a un lugar externo (nube institucional u otro equipo) es decisión del equipo, porque implica una cuenta o un equipo adicional.
- Restringir el acceso a la carpeta de respaldos: contiene los mismos datos personales que la base.

## Revisión mensual

Durante los primeros días del mes, quien administre el servidor ejecuta:

```powershell
.\Revisar-Respaldos.ps1 -Destino D:\Respaldos\CADISADB -Mes 2026-11
```

(si se omite `-Mes`, revisa el mes anterior). El script comprueba:

- que hubo un respaldo correcto **todos los días** del mes y muestra los fallos;
- que el último respaldo existe y pasa `RESTORE VERIFYONLY`;
- que la retención se cumple: nada en `Diarios\` supera 30 días ni nada en `Mensuales\` supera 12 meses, y existe la copia mensual.

Termina con `CUMPLE` o `NO CUMPLE`. Guardar esa salida (por ejemplo `... | Tee-Object Revision-2026-11.txt`) como evidencia del mes.

### Prueba de restauración (trimestral)

Verificar que el archivo se lea no demuestra que se pueda restaurar. Cada trimestre se restaura el último respaldo en una base desechable y se compara con la original:

```sql
RESTORE DATABASE CADISADB_RESTAURACION
FROM DISK = N'D:\Respaldos\CADISADB\Diarios\CADISADB_AAAAMMDD_HHMMSS.bak'
WITH MOVE 'CADISADB' TO 'D:\Datos\CADISADB_RESTAURACION.mdf',
     MOVE 'CADISADB_log' TO 'D:\Datos\CADISADB_RESTAURACION_log.ldf', STATS = 10;
```

(Los nombres lógicos se consultan con `RESTORE FILELISTONLY FROM DISK = N'...'`.) Anotar la fecha y el resultado, y eliminar la base desechable.

## Evidencia en desarrollo (4 de noviembre de 2026)

Se probó contra la instancia local de SQL Server con una carpeta temporal, luego eliminada.

| Prueba | Resultado |
|---|---|
| Respaldo de `CADISADB` | Correcto: 1,01 MB, verificado, fila `Correcto` en `respaldos.csv`. |
| Retención | Un archivo falso con 45 días de antigüedad se eliminó al ejecutar el respaldo; el nuevo se conservó. |
| Copia mensual | Se creó una sola copia en `Mensuales\` aunque hubo dos respaldos el mismo mes. |
| Falla (base inexistente) | Fila `Fallo` con el motivo, código de salida 1 y sin archivo parcial. |
| Revisión mensual | Reportó correctamente los días sin respaldo (1 a 3 de noviembre) como `NO CUMPLE`; con respaldo de cada día habría dado `CUMPLE`. |

Estos resultados prueban que los scripts funcionan en un equipo de desarrollo. No son evidencia de producción.

## Estado

**Implementados los scripts, la política y la revisión; la evidencia real queda pendiente.** Cuando exista el servidor de producción:

1. aprobar los plazos de retención (30 días y 12 meses) con quien responda por los datos;
2. copiar los scripts al servidor y registrar la tarea programada (la tarea es la evidencia de la política configurada: exportar con `Get-ScheduledTask "SGO-CADISA respaldo diario" | Export-ScheduledTask`);
3. ejecutar `Revisar-Respaldos.ps1` cada mes y archivar la salida;
4. hacer la primera prueba de restauración.
