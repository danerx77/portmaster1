@echo off
setlocal enabledelayedexpansion
title Portmaster - Tryb deweloperski (GUI)

:: ======================================================================
:: dev-windows-gui.bat
:: Wersja GUI - otwiera nowe okno konsoli, ktore NIE znika po zakonczeniu.
:: Uruchamiaj dwuklikiem myszką.
:: ======================================================================

set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

if not exist "dev-windows.bat" (
    echo [ERROR] Nie znaleziono pliku dev-windows.bat w tym samym folderze!
    echo.
    pause
    goto :eof
)

echo [INFO] Uruchamianie trybu deweloperskiego w osobnym oknie...
echo.

:: Uruchom glówny skrypt w nowym oknie cmd, ktore zostaje otwarte (/k)
start "Portmaster - Deweloper" cmd /k "dev-windows.bat"

echo [INFO] Okno trybu deweloperskiego zostalo uruchomione.
echo [INFO] To okno mozna zamknac.
echo.
pause