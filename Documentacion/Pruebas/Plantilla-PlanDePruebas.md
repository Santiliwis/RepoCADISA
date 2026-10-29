# Plan de pruebas — Sprint N

> Copiar como `Documentacion/Pruebas/Sprint-N/PlanDePruebas.md` y completar al planificar el sprint.

## 1. Alcance

| HU / RQNF | Responsable | Casos en la matriz | Automáticas | Manuales |
|---|---|---|---:|---:|
| RM-XX-XX — Nombre | Nombre | CP-XXX-01 a CP-XXX-NN | 0 | 0 |

Fuera de alcance, con el motivo:

- …

## 2. Ambiente

- Rama: `main` después de integrar las HU del sprint (commit: `…`).
- Base de datos: copia desechable `CADISADB_PRUEBA`, puesta al día con `Codigo BD/Actualizar-BaseDatos.ps1`, más los datos de `Codigo BD/Pruebas/…`.
- Navegadores: Chrome y Edge de escritorio; Chrome Android; Safari iOS si hay iPhone en el equipo.
- Cuentas de prueba, una por rol: Administrador, Operaciones, Técnico, Gerente y Facturación. Las contraseñas no se escriben en este documento.

## 3. Estrategia

- **Automáticas**: cada regla de negocio nueva tiene al menos una prueba xUnit y cada pantalla nueva una prueba Vitest.
- **Casos negativos obligatorios** por HU:
  - campos vacíos;
  - formato inválido;
  - duplicados (mayúsculas, tildes y espacios);
  - fechas pasadas o inválidas;
  - acceso sin permiso, probado contra la API y no solo en la interfaz;
  - error de conexión.
- **Flujos completos**: la regresión de [Regresion.md](../Regresion.md) más los flujos nuevos del sprint.
- **No funcionales**: los RQNF del sprint con su método (por ejemplo, la carga de RQNF-006 y la matriz de RQNF-008).

## 4. Criterio de terminado

- 100 % de los casos del sprint en «Aprobado», o con un defecto registrado y aceptado por el equipo.
- `Pruebas/Generar-ReportePruebas.ps1` sin fallas. El reporte se adjunta en `Reportes/`.
- La regresión pasa en escritorio y en celular.

## 5. Defectos encontrados

| ID | Caso | Descripción | Severidad | Responsable | Estado |
|---|---|---|---|---|---|
| DEF-N-01 | CP-… | … | Alta / Media / Baja | … | Abierto / Corregido |

## 6. Resultado del sprint

| Fecha | Casos aprobados | Casos fallidos | Reporte automático | Observaciones |
|---|---:|---:|---|---|
| | | | `Reportes/Reporte-AAAA-MM-DD.md` | |
