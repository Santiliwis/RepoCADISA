# SGO-CADISA

Sistema de Gestión Operativa para el Grupo Empresarial CADISA.

Este repositorio contiene la base ejecutable del proyecto: API, frontend y esquema de base de datos. Para instalarlo e iniciarlo, seguir la [Guía de inicio](GUIA_INICIO.md); este README no repite esos pasos.

## Tecnologías

- API: ASP.NET Core sobre .NET 10.
- Persistencia: Entity Framework Core 10 y SQL Server.
- Frontend: React 19, TypeScript y Vite 6.
- Pruebas: xUnit y Vitest.

## Estructura

```text
Codigo BD/                    Base de datos (ver Codigo BD/README.md)
  1-Esquema/                  Creación de CADISADB y sus tablas
  2-Actualizaciones/          Scripts numerados; Actualizar-BaseDatos.ps1 los ejecuta en orden
  3-Opcionales/               Reparaciones puntuales
  4-Historico/                Scripts antiguos que no se ejecutan
  Pruebas/                    Datos de demostración y de medición
Codigo VSC/Backend/           API, aplicación, infraestructura y sus pruebas
Codigo VSC/FrontEnd/          Interfaz React (src/components, src/pages, src/api, src/styles)
Documentacion/Requisitos/     Evidencia de los requisitos no funcionales (RQNF)
Documentacion/Pruebas/        Plan, matriz de casos, regresión y reportes de pruebas
Documentacion/Guias/          Guías de uso de módulos
Herramientas/                 Scripts de configuración local (correo)
Pruebas/                      Pruebas de aplicación, rendimiento, carga y disponibilidad
GUIA_INICIO.md                Instalación e inicio local
iniciar-desarrollo.cmd        Inicia API, frontend y navegador
```

En la raíz solo quedan la guía, el inicio rápido y los archivos de configuración que .NET y Git necesitan ahí (`SGO-CADISA.slnx`, `global.json`, `Directory.Build.props`, `.editorconfig`, `.gitattributes` y `.gitignore`).

## Alcance actual

- Conexión real de la API con `CADISADB`.
- Comprobaciones de disponibilidad de API y base de datos.
- Inicio de sesión, creación y activación de cuentas, y asignación de roles.
- Interfaz de CADISA con navegación según el rol y estilos preparados para los módulos del negocio.
- Estados vacíos para módulos que todavía no tienen implementación funcional.
- Clientes, servicios, órdenes de servicio, agenda de técnicos, facturación y empleados, con acceso según el rol.
- Todos los listados comparten la misma barra de filtros, la misma tabla (tarjetas en celular), la misma paginación y los mismos colores de estado.

## Puntos de entrada locales

- Frontend: `http://localhost:5173`
- API: `https://localhost:7043`
- Salud de la API: `/health/live` y `/health/ready`
- Estado integrado: `/api/system/status`

## Despliegue

Azure App Service (contenedor) + Azure SQL: [Documentacion/Guias/Despliegue-Azure.md](Documentacion/Guias/Despliegue-Azure.md).
