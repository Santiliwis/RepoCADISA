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
Codigo BD/Tablas                         Script del esquema CADISADB
Codigo VSC/Backend/SGO.CADISA.Api       API HTTP y endpoints de salud
Codigo VSC/Backend/SGO.CADISA.Application Servicios y contratos de aplicación
Codigo VSC/Backend/SGO.CADISA.Infrastructure Acceso a SQL Server
Codigo VSC/FrontEnd                      Interfaz React y navegación
Pruebas/SGO.CADISA.Application.Tests    Pruebas automatizadas del backend
iniciar-desarrollo.cmd                   Inicio local de API, frontend y navegador
GUIA_INICIO.md                           Configuración e inicio local
```

## Alcance actual

- Conexión real de la API con `CADISADB`.
- Comprobaciones de disponibilidad de API y base de datos.
- Inicio de sesión, creación y activación de cuentas, y asignación de roles.
- Interfaz de CADISA con navegación según el rol y estilos preparados para los módulos del negocio.
- Estados vacíos para módulos que todavía no tienen implementación funcional.
- Registro y búsqueda de clientes, con acceso según el rol. El resto de operaciones de negocio sigue pendiente.

## Puntos de entrada locales

- Frontend: `http://localhost:5173`
- API: `https://localhost:7043`
- Salud de la API: `/health/live` y `/health/ready`
- Estado integrado: `/api/system/status`
