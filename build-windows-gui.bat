@echo off
setlocal enabledelayedexpansion
title Portmaster - Budowa (GUI)

:: ======================================================================
:: build-windows-gui.bat
:: Wersja GUI - otwiera nowe okno konsoli, ktore NIE znika po zakonczeniu.
:: Uruchamiaj dwuklikiem myszką (nie trzeba otwierać cmd ręcznie).
:: ======================================================================

set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

if not exist "build-windows.bat" (
    echo [ERROR] Nie znaleziono pliku build-windows.bat w tym samym folderze!
    echo.
    pause
    goto :eof
)

echo [INFO] Uruchamianie budowy w osobnym oknie...
echo [INFO] Okno zostanie otwarte i pozostanie otwarte po zakonczeniu.
echo.

:: Uruchom glówny skrypt w nowym oknie cmd, ktore zostaje otwarte (/k)
start "Portmaster - Budowa" cmd /k "build-windows.bat"

echo [INFO] Okno budowy zostalo uruchomione.
echo [INFO] To okno mozna zamknac.
echo.
pause