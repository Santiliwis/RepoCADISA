# Documentación de pruebas de SGO-CADISA

Aquí queda la evidencia de **todas** las pruebas del software: automáticas, manuales, de flujos completos y de requisitos no funcionales.

## Qué hay en esta carpeta

| Archivo | Para qué | Cuándo se actualiza |
|---|---|---|
| [MatrizCasosPrueba.md](MatrizCasosPrueba.md) | Todos los casos de prueba con su ID, la HU o el RQNF que cubren, si son automáticos o manuales y dónde está la evidencia. | Cada vez que se termina una HU. |
| [Regresion.md](Regresion.md) | Recorrido corto de los flujos completos, que se repite antes de cada PR a `main` y antes de cada demo. | Antes de cada PR o demo. |
| [Plantilla-PlanDePruebas.md](Plantilla-PlanDePruebas.md) | Plan de pruebas de un sprint: alcance, datos, ambiente y criterio de terminado. Se copia como `Sprint-N/PlanDePruebas.md`. | Al planificar el sprint. |
| `Reportes/Reporte-AAAA-MM-DD.md` | Resultado de todas las pruebas automáticas en una fecha. Lo genera el script de abajo. | Al cerrar cada HU y al cerrar el sprint. |
| `Sprint-N/` | Plan del sprint, resultados de las pruebas manuales y capturas. | Durante el sprint. |

Evidencia que ya existe en otros lugares:

- `Documentacion/Requisitos/RQNF-*.md`: rendimiento (005), 30 usuarios concurrentes (006), usabilidad (007), compatibilidad (008), disponibilidad (009), validación (015) y manejo de errores (016).
- `Pruebas/Rendimiento` y `Pruebas/Disponibilidad`: scripts de carga y de monitoreo.
- `Codigo BD/Pruebas`: datos de demostración y de volumen (10 001 clientes y 6 000 órdenes).

## Cómo se trabaja

1. **Al planificar el sprint**, el responsable de cada HU agrega sus casos a la matriz:
   - IDs `CP-<módulo>-NN`;
   - los criterios de aceptación de la HU convertidos en casos;
   - **al menos un caso negativo** por HU: datos inválidos, duplicados, permisos o fechas pasadas.
2. **Al terminar la HU**:
   - automatizar lo que se pueda: xUnit para reglas de backend y permisos, Vitest para pantallas;
   - ejecutar a mano el resto;
   - llenar la columna «Resultado» con la fecha y la evidencia (archivo de prueba, captura o reporte).
3. **Antes de cada PR a `main`**:

   ```powershell
   .\Pruebas\Generar-ReportePruebas.ps1
   ```

   Debe terminar en «TODAS CORRECTAS». Además se recorre la [regresión](Regresion.md). El reporte `.md` se sube junto con el PR.
4. **Definition of Done**: una HU está terminada cuando:
   - está implementada e integrada en `main`;
   - sus casos de la matriz están en «Aprobado»;
   - el reporte automático no tiene fallas;
   - la regresión pasó.

## Tipos de prueba y herramienta

| Tipo | Herramienta | Dónde |
|---|---|---|
| Reglas de negocio, validaciones y permisos (API) | xUnit + `WebApplicationFactory` | `Codigo VSC/Backend/SGO.CADISA.Api.Tests` |
| Lógica de aplicación | xUnit | `Pruebas/SGO.CADISA.Application.Tests` |
| Pantallas, navegación por rol y formularios | Vitest + Testing Library | `Codigo VSC/FrontEnd/src/**/*.test.tsx` |
| Flujos completos y casos manuales | Recorrido guiado con datos demo | [Regresion.md](Regresion.md) y la matriz |
| Rendimiento y carga | PowerShell, sin dependencias | `Pruebas/Rendimiento` |
| Disponibilidad | Monitor de `/health/ready` | `Pruebas/Disponibilidad` |
| Compatibilidad (escritorio y celular) | DevTools (Network, Elements, modo dispositivo) y teléfono real | `Documentacion/Requisitos/RQNF-008-MatrizCompatibilidad.md` |

## Datos de prueba

Nunca se prueba sobre datos reales. Se usa una de estas opciones:

- `CADISADB` con el script demo: `Codigo BD/Pruebas/Demo_5Clientes_5Tecnicos_5Ordenes.sql`;
- una **copia desechable** de la base. `Codigo BD/Actualizar-BaseDatos.ps1 -BaseDatos CADISADB_PRUEBA` la deja al día.

Para paginación, filtros y rendimiento se usan los scripts `RQNF005_*` de `Codigo BD/Pruebas`.
