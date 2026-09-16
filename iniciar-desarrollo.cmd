@echo off
setlocal

set "ROOT=%~dp0"
set "FRONTEND=%ROOT%Codigo VSC\FrontEnd"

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

%SystemRoot%\System32\ping.exe 127.0.0.1 -n 4 >nul
start "" "http://localhost:5173"

endlocal
