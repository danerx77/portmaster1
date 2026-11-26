@echo off
:: ======================================================================
:: dev-windows.bat
:: Tryb deweloperski Portmaster pod Windows.
::
:: Uruchamia Angular (ng serve) oraz Tauri w trybie dev.
:: Wymaga: Node.js, npm oraz zainstalowanych zaleznosci (npm install).
:: ======================================================================

setlocal enabledelayedexpansion
title Portmaster - tryb deweloperski (Windows)

set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

set "ANGULAR_DIR=%ROOT%\desktop\angular"

echo.
echo ================================================================
echo  Portmaster - tryb deweloperski (Windows)
echo ================================================================
echo.

if not exist "%ANGULAR_DIR%\package.json" (
    echo [ERROR] Nie znaleziono katalogu desktop\angular.
    goto :end
)

echo [INFO] Instalacja zaleznosci npm (jesli potrzebne)...
cd /d "%ANGULAR_DIR%"
npm install
if errorlevel 1 (
    echo [ERROR] npm install nie powiodl sie.
    goto :end
)

echo.
echo [INFO] Uruchamianie trybu deweloperskiego Tauri (Angular + Rust).
echo         Aplikacja powinna otworzyc sie w przegladarce/WebView2.
npm run tauri-dev

:end
echo.
echo ----------------------------------------------------------------
echo  Nacisnij dowolny klawisz, zeby zamknac to okno konsoli...
echo ----------------------------------------------------------------
pause