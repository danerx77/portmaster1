@echo off
setlocal enabledelayedexpansion
title Portmaster - Uruchomienie (GUI)

:: ======================================================================
:: run-windows-gui.bat
:: Wersja GUI - otwiera nowe okno konsoli, ktore NIE znika po zakonczeniu.
:: Uruchamiaj dwuklikiem myszką.
:: ======================================================================

set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

if not exist "run-windows.bat" (
    echo [ERROR] Nie znaleziono pliku run-windows.bat w tym samym folderze!
    echo.
    pause
    goto :eof
)

echo [INFO] Uruchamianie Portmaster w osobnym oknie...
echo.

:: Uruchom glówny skrypt w nowym oknie cmd, ktore zostaje otwarte (/k)
start "Portmaster - Uruchomienie" cmd /k "run-windows.bat"

echo [INFO] Okno uruchomienia zostalo uruchomione.
echo [INFO] To okno mozna zamknac.
echo.
pause