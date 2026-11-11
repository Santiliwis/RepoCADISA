# RQNF-011 — Restauración con RPO de 24 h y RTO de 4 h

Requisito: la información deberá poder restaurarse en un ambiente controlado con un **RPO máximo de 24 horas** y un **RTO máximo de 4 horas**.
Tipo: recuperación.
Criterio: simulacro de restauración **trimestral** con tiempos documentados.

Depende de los respaldos de [RQNF-010-RespaldosBaseDatos.md](RQNF-010-RespaldosBaseDatos.md).

## Qué significan en este sistema

| Término | Significado | Cómo se mide | Meta |
|---|---|---|---|
| **RPO** (punto de recuperación) | Cuántos datos se pueden perder: lo trabajado desde el último respaldo. | Antigüedad del último respaldo correcto y mayor brecha entre respaldos correctos de los últimos 30 días. | ≤ 24 h |
| **RTO** (tiempo de recuperación) | Cuánto tarda volver a tener los datos utilizables. | Cronómetro del script: restauración + `DBCC CHECKDB` + comparación con la base original. | ≤ 4 h |

- El respaldo diario completo (RQNF-010) hace que, en el peor caso, se pierdan hasta 24 h de datos. Por eso el RPO se cumple solo si el respaldo diario no falla ningún día; la revisión mensual de esa HU lo vigila.
- La brecha entre respaldos admite 30 minutos de tolerancia, porque cada respaldo dura unos segundos y la tarea corre a la misma hora.
- El tiempo del script es la parte **técnica** del RTO. El RTO real también incluye detectar la falla, decidir, preparar el servidor y apuntar la API a la base restaurada. Para que las 4 h alcancen, el equipo debe reservar ese tiempo humano: con el procedimiento de abajo, la parte técnica de una base pequeña toma segundos o minutos, y el resto es coordinación.

## Cómo se hace el simulacro

`Codigo BD/Respaldos/Simulacro-Restauracion.ps1`:

1. Toma el último respaldo correcto de `respaldos.csv` y calcula el RPO.
2. Restaura el respaldo en `CADISADB_SIMULACRO` (una base distinta; el script se niega a usar un nombre que no termine en `_SIMULACRO`, así que nunca toca la base real).
3. Ejecuta `DBCC CHECKDB` sobre la base restaurada y compara el número de tablas y filas con `CADISADB`.
4. Elimina la base restaurada (usar `-Conservar` para dejarla y revisarla a mano).
5. Agrega una fila a `simulacros.csv` con el trimestre, el respaldo, edad, brecha, segundos de restauración y verificación, total, tablas, filas y resultado.
6. Imprime `CUMPLE` o `NO CUMPLE` (código de salida 0 o 1).

Falla el simulacro si: el último respaldo tiene más de 24 h, la brecha entre respaldos supera 24 h (+30 min), la restauración o `CHECKDB` fallan, el número de tablas difiere o el total supera 4 h. Las diferencias de filas solo se informan: la base original puede haber cambiado después del respaldo.

```powershell
.\Simulacro-Restauracion.ps1 -Destino D:\Respaldos\CADISADB
```

Se ejecuta en una instancia de SQL Server de pruebas o en la misma, con la cuenta que hace los respaldos más `CREATE DATABASE`/`RESTORE`. Si la instancia de pruebas es otra máquina, copiar allí la carpeta de respaldos y pasar `-Servidor`.

## Calendario y revisión trimestral

| Cuándo | Quién | Qué |
|---|---|---|
| Primera semana de enero, abril, julio y octubre | Administrador del servidor | Ejecutar el simulacro y archivar la salida. |
| Después de cambios grandes (nueva versión de SQL Server, cambio de servidor o de disco de respaldos) | Administrador del servidor | Repetir el simulacro fuera de calendario. |

Para comprobar que cada trimestre tiene su simulacro:

```powershell
.\Revisar-Simulacros.ps1 -Destino D:\Respaldos\CADISADB -Trimestres 4
```

Muestra los tiempos de cada simulacro (la evidencia documentada) y termina con `CUMPLE` solo si cada trimestre revisado tiene al menos uno que cumplió.

Si un simulacro da `NO CUMPLE`: revisar el motivo en `simulacros.csv` (columna `Detalle`), corregir la causa (respaldo fallido, disco, permisos, base demasiado grande) y repetirlo antes de terminar el trimestre.

## Si hay un desastre real

1. Registrar la hora de la falla y avisar al responsable.
2. Preparar una instancia de SQL Server y copiar el último respaldo verificado (o el anterior, si el último falla `RESTORE VERIFYONLY`).
3. Restaurar con `RESTORE DATABASE CADISADB FROM DISK = N'...' WITH CHECKSUM, RECOVERY` (con `MOVE` si las rutas difieren).
4. Ejecutar `DBCC CHECKDB (CADISADB)`.
5. Apuntar `ConnectionStrings:CadisaDb` de la API a la base restaurada y comprobar `GET /health/ready` (200).
6. Informar a los usuarios del período sin datos (hasta 24 h) y registrar la hora de recuperación para calcular el RTO real.

## Evidencia en desarrollo (4 de noviembre de 2026)

Contra la instancia local de SQL Server, con una carpeta temporal ya eliminada. `CADISADB` tiene 40 tablas y 823 filas (~1 MB).

| Prueba | Resultado |
|---|---|
| Simulacro con respaldo recién hecho | **CUMPLE**: RPO 0 h (meta 24 h); restauración 0,5 s, verificación 0,6 s, total 1,5 s (meta 4 h); 40 tablas y 823 filas, iguales a la original. |
| La base `CADISADB_SIMULACRO` se elimina | Confirmado: no queda ninguna base `_SIMULACRO` después del simulacro. |
| RTO imposible (meta de 0,00001 h) | `NO CUMPLE`, con el motivo. |
| Respaldo de 30 h de antigüedad | `NO CUMPLE`: «RPO: el último respaldo tiene 30 h (máximo 24 h)». |
| Sin respaldos registrados | `NO CUMPLE` con mensaje claro, y la fila queda en `simulacros.csv`. |
| Nombre de base restaurada igual al de la real (`CADISADB`) | Rechazado sin ejecutar nada. |

Estos tiempos son de un equipo de desarrollo con una base muy pequeña. Prueban que el procedimiento funciona; no son una estimación del RTO de producción, que crecerá con el tamaño de la base.

## Estado

**Implementados el procedimiento, los scripts y la prueba en desarrollo. Pendiente al existir producción:**

1. ejecutar el primer simulacro trimestral con un respaldo real de producción y archivar la salida;
2. repetirlo cada trimestre y verificar con `Revisar-Simulacros.ps1`;
3. si la base crece, volver a medir el tiempo total frente al límite de 4 h.
