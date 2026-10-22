@echo off
setlocal

set "ROOT=%~dp0"
set "FRONTEND=%ROOT%Codigo VSC\FrontEnd"
set "CURL=%SystemRoot%\System32\curl.exe"

start "SGO-CADISA API" powershell.exe -NoExit -Command "Set-Location -LiteralPath '%ROOT%'; dotnet run --project '.\Codigo VSC\Backend\SGO.CADISA.Api\SGO.CADISA.Api.csproj' --launch-profile https"

if not exist "%FRONTEND%\node_modules\.bin\vite.cmd" (
    echo Dependencias del frontend no encontradas. Ejecutando npm.cmd ci...
    pushd "%FRONTEND%"
    call npm.cmd ci
    if errorlevel 1 (
        echo No fue posible instalar las dependencias del frontend.
        popd
        pause
        exit /b 1
    )
    popd
)

start "SGO-CADISA Frontend" powershell.exe -NoExit -Command "Set-Location -LiteralPath '%FRONTEND%'; npm.cmd run dev"

rem Se abre el navegador cuando la API ya responde. Si se abre antes, Vite muestra
rem "http proxy error ... ECONNREFUSED" mientras la API termina de compilar.
if not exist "%CURL%" (
    %SystemRoot%\System32\ping.exe 127.0.0.1 -n 4 >nul
    goto abrir
)

echo Esperando a que la API responda (la primera vez compila y puede tardar)...
set /a INTENTOS=0

:esperar_api
set "CODIGO=000"
for /f %%c in ('%CURL% -s -o nul -w "%%{http_code}" http://localhost:5043/health/live') do set "CODIGO=%%c"
if not "%CODIGO%"=="000" goto api_lista
set /a INTENTOS+=1
if %INTENTOS% geq 90 (
    echo La API no respondio en 3 minutos. Revise la ventana "SGO-CADISA API".
    goto abrir
)
%SystemRoot%\System32\ping.exe 127.0.0.1 -n 3 >nul
goto esperar_api

:api_lista
echo API lista.

:abrir
start "" "http://localhost:5173"

endlocal
