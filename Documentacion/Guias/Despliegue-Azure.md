# Despliegue de SGO-CADISA en Azure

El sistema corre en **un solo contenedor** (API + interfaz) en **Azure App Service para Linux**, con la base en **Azure SQL Database**. GitHub Actions construye la imagen y la publica en **GitHub Container Registry**; Azure la descarga desde ahí.

```
Navegador ──HTTPS──> App Service (contenedor sgo-cadisa: API .NET + interfaz React + Google Chrome) ──> Azure SQL (CADISADB)
                              ▲
GitHub (push) ─> Actions «Imagen de despliegue» ─> ghcr.io/sajmzrs/repocadisa
```

| Pieza | Archivo |
|---|---|
| Imagen | `Dockerfile` (interfaz compilada en `wwwroot`, Google Chrome para los PDF, puerto 8080) |
| Construcción y prueba de la imagen | `.github/workflows/imagen.yml` |
| Base de datos | `Codigo BD/Instalar-BaseDatosRemota.ps1` |

## 1. Base de datos (Azure SQL)

En el portal de Azure → **Crear un recurso** → **SQL Database**:

1. Grupo de recursos: `rg-sgo-cadisa` (nuevo). Región: **Central US** (en esta suscripción East US y East US 2 no permiten crear servidores SQL).
2. Nombre de la base: `CADISADB`.
3. Servidor: **Crear nuevo**, con nombre único (por ejemplo `sgo-cadisa-sql`), **autenticación SQL**, usuario administrador y contraseña propios. Guardar los dos datos en un lugar seguro; no se suben al repositorio.
4. Proceso y almacenamiento: **Básico (5 DTU)**. No usar *sin servidor* (*serverless*): se pausa sola y la primera entrada tras la pausa falla o tarda cerca de un minuto, lo que en la revisión parece un error.
5. Redes: **Punto de conexión público**, activar **Permitir que los servicios y recursos de Azure accedan a este servidor** y **Agregar la dirección IP del cliente actual** (para cargar la base desde esta computadora).

Cargar el esquema, las actualizaciones, los datos ficticios y una cuenta por rol (pide la contraseña del usuario SQL):

```powershell
.\Codigo BD\Instalar-BaseDatosRemota.ps1 -Servidor sgo-cadisa-sql.database.windows.net -BaseDatos CADISADB -Usuario <usuario-sql> -ConDatosDemo -ClaveDemo "<clave-de-las-cuentas-demo>"
```

Resultado esperado: `Listo: CADISADB al día (5 usuarios; 5 clientes; 16 órdenes).` Las cuentas son `admin`, `operaciones`, `tecnico`, `facturacion` y `gerente` `.demo@cadisa.test`, todas con la clave indicada. El script se puede repetir: no duplica datos.

## 2. Imagen del contenedor

La imagen se publica desde la copia del repositorio `sajmzrs/RepoCADISA` (fork): GitHub no permite que el flujo de un colaborador cree paquetes en la cuenta personal del dueño (`denied`). Cada cambio se sube también a esa copia (`git push fork Branch-Sebastian`).

Cada push o merge aprobado en la rama protegida `produccion` que toque el código ejecuta **Actions → Imagen de despliegue**. El flujo construye la imagen, comprueba que arranca, que sirve la interfaz, que `/api` sin sesión responde `401` y que Chrome genera un PDF, y la publica como:

- `ghcr.io/santiliwis/repocadisa:produccion` (rama de producción conectada a Azure);
- `ghcr.io/santiliwis/repocadisa:<commit>` (siete caracteres del commit).

El plan gratuito de GitHub solo admite 500 MB en paquetes privados y la imagen los supera (el push termina en `denied`), por eso el paquete `repocadisa` es **público** (no contiene secretos) y Azure lo descarga sin token. Si se usara un paquete privado, Azure necesitaría un token de GitHub de solo lectura: GitHub → **Settings → Developer settings → Personal access tokens (classic)** → permiso **`read:packages`**. Si Azure no puede descargarla con ese token, se puede volver pública la imagen en GitHub → perfil de sajmzrs → **Packages → repocadisa → Package settings → Change visibility** (no contiene secretos).

## 3. App Service

Portal → **Crear un recurso** → **Aplicación web**:

1. Grupo de recursos `rg-sgo-cadisa`, nombre único (por ejemplo `sgo-cadisa`): la dirección será `https://sgo-cadisa.azurewebsites.net`.
2. Publicar: **Contenedor**. Sistema operativo: **Linux**. Misma región que la base.
3. Región: **West US 3** (Central US no tiene cuota de instancias B1 en esta suscripción). Plan: **Básico B1**. El plan gratuito F1 limita el uso de CPU por día y puede detenerse durante la revisión.
4. Pestaña **Contenedor**: origen **Otros registros de contenedor**, acceso **Público** (o **Privado** con token `read:packages`), servidor `https://ghcr.io`, imagen y etiqueta **`santiliwis/repocadisa:produccion`**.

Después de crearla, en la aplicación web:

**Configuración → Variables de entorno → Configuración de la aplicación:**

| Nombre | Valor |
|---|---|
| `WEBSITES_PORT` | `8080` |
| `Frontend__Origin` | `https://sgo-cadisa.azurewebsites.net` (la dirección real; se usa en los enlaces de los correos) |
| `Smtp__Host`, `Smtp__Port`, `Smtp__User`, `Smtp__Password`, `Smtp__From` | Opcional: datos del correo (ver `Herramientas/configurar-correo.ps1`). Sin ellos, activar cuentas y recuperar contraseña no envían correo. |

**Configuración → Variables de entorno → Cadenas de conexión:** nombre `CadisaDb`, tipo **SQLAzure**, valor:

```
Server=tcp:sgo-cadisa-sql.database.windows.net,1433;Database=CADISADB;User ID=<usuario-sql>;Password=<contraseña>;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;
```

**Configuración → Configuración general:** **Solo HTTPS** activado. **Supervisión → Comprobación de estado:** ruta `/health/ready`.

Guardar y **Reiniciar**.

La imagen ya trae `ASPNETCORE_ENVIRONMENT=Production` y `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true`. Lo segundo es obligatorio: Azure recibe el HTTPS y le pasa la solicitud al contenedor por HTTP con el encabezado `X-Forwarded-Proto`; sin él, la API no reconoce la conexión segura y el inicio de sesión falla (el token CSRF exige HTTPS fuera de desarrollo).

## 4. Comprobar

1. `https://<app>.azurewebsites.net/health/ready` → `Healthy` (la API llega a la base).
2. Entrar con cada cuenta demo y recorrer su módulo: Operaciones crea y asigna una orden; Técnico la ve en «Mi agenda» y la avanza; Facturación genera la factura, registra un abono y descarga el PDF; Gerente consulta y exporta Reportes; Administrador revisa Usuarios, la bitácora y exporta el PDF de una orden.
3. Recargar el navegador dentro de una pantalla (por ejemplo `/ordenes`): debe volver a la misma pantalla, no a un error 404.

## 5. Publicar una nueva versión

1. Integrar el PR revisado y con pruebas en verde en la rama protegida `produccion`.
2. Esperar que **Imagen de despliegue** termine en verde y publique `:produccion`.
3. En App Service → **Reiniciar** (descarga de nuevo la etiqueta `:produccion`). Para que lo haga solo: **Centro de implementación → Implementación continua → Activado**, y registrar el webhook que muestra Azure en GitHub (lo hace el dueño del repositorio).

## 6. Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| La aplicación no inicia; el registro dice que no pudo descargar la imagen | Token sin `read:packages`, usuario incorrecto o imagen privada sin acceso. Revisar el paso 2. |
| *Application Error* y el registro muestra que espera el puerto 80 | Falta `WEBSITES_PORT=8080`. |
| `/health/ready` responde `Unhealthy` | Cadena de conexión incorrecta o el firewall de Azure SQL no permite servicios de Azure. |
| El inicio de sesión no avanza (error 500 en `/api/auth/csrf`) | Se usó otra imagen sin `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true`, o se entra por `http://`. Usar la imagen del flujo y activar **Solo HTTPS**. |
| El script de la base no conecta | Falta la IP del equipo en **Redes** del servidor SQL. |

Registro del contenedor: App Service → **Supervisión → Secuencia de registro** (o **Centro de implementación → Registros**).
