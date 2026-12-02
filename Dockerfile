# Imagen de despliegue de SGO-CADISA (API + interfaz en un solo contenedor).
# Guía: Documentacion/Guias/Despliegue-Azure.md
#
#   docker build -t sgo-cadisa .
#
# La configuración (base de datos, correo, origen público) llega por variables de entorno;
# la imagen no contiene secretos.

# 1. Interfaz (React + Vite)
FROM node:22-bookworm-slim AS frontend
WORKDIR /src/FrontEnd
COPY ["Codigo VSC/FrontEnd/package.json", "Codigo VSC/FrontEnd/package-lock.json", "./"]
RUN npm ci --no-audit --no-fund
COPY ["Codigo VSC/FrontEnd/", "./"]
RUN npm run build

# 2. API (.NET)
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS backend
WORKDIR /src
COPY Directory.Build.props ./
COPY ["Codigo VSC/Backend/SGO.CADISA.Api/", "Backend/SGO.CADISA.Api/"]
COPY ["Codigo VSC/Backend/SGO.CADISA.Application/", "Backend/SGO.CADISA.Application/"]
COPY ["Codigo VSC/Backend/SGO.CADISA.Infrastructure/", "Backend/SGO.CADISA.Infrastructure/"]
COPY ["Codigo VSC/Backend/Logicas/", "Backend/Logicas/"]
RUN dotnet publish Backend/SGO.CADISA.Api/SGO.CADISA.Api.csproj -c Release -o /app --nologo

# 3. Ejecución: runtime de ASP.NET + Google Chrome para los PDF de órdenes y facturas.
# La imagen base es Ubuntu 24.04, donde el paquete «chromium» solo existe como Snap (no funciona
# en contenedores); por eso se instala el .deb oficial de Google Chrome.
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
# Enlaza el paquete de GitHub Container Registry con el repositorio (permisos del flujo).
LABEL org.opencontainers.image.source="https://github.com/Santiliwis/RepoCADISA"
ADD https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb /tmp/google-chrome.deb
RUN apt-get update \
    && apt-get install -y --no-install-recommends /tmp/google-chrome.deb fonts-dejavu-core fonts-liberation \
    && rm -rf /var/lib/apt/lists/* /tmp/google-chrome.deb \
    && google-chrome --version
WORKDIR /app
COPY --from=backend /app ./
COPY --from=frontend /src/FrontEnd/dist ./wwwroot

ENV ASPNETCORE_URLS=http://+:8080 \
    ASPNETCORE_ENVIRONMENT=Production \
    ASPNETCORE_FORWARDEDHEADERS_ENABLED=true \
    Pdf__Navegador=/usr/bin/google-chrome \
    TZ=America/Costa_Rica
EXPOSE 8080
USER app
ENTRYPOINT ["dotnet", "SGO.CADISA.Api.dll"]
