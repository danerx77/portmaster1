@echo off
:: ======================================================================
:: run-windows.bat
:: Uruchamia zbudowany program Portmaster pod Windows.
::
:: Uruchom z katalogu głównego repozytorium:
::     C:\...\portmaster1> run-windows.bat
::
:: Skrypt szuka aplikacji w dist\windows_amd64 (lub wskazanym folderze)
:: i uruchamia portmaster.exe (interfejs) oraz portmaster-core.exe (usluga).
:: ======================================================================

setlocal enabledelayedexpansion
title Portmaster - uruchomienie (Windows)

set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

:: Można przesłać katalog z programem jako pierwszy argument, np.:
::     run-windows.bat "C:\Program Files\Portmaster"
if not "%~1"=="" set "APPDIR=%~1"
if not defined APPDIR set "APPDIR=%ROOT%\dist\windows_amd64"

set "CORE_EXE=%APPDIR%\portmaster-core.exe"
set "APP_EXE=%APPDIR%\portmaster.exe"
set "START_EXE=%APPDIR%\portmaster-start.exe"

echo.
echo ================================================================
echo  Portmaster - uruchomienie (Windows)
echo  Katalog aplikacji: %APPDIR%
echo ================================================================
echo.

if not exist "%APPDIR%\" (
    echo [ERROR] Katalog aplikacji nie istnieje: %APPDIR%
    echo         Najpierw uruchom build-windows.bat lub podaj sciezke do programu.
    goto :end
)

if not exist "%APP_EXE%" if not exist "%START_EXE%" (
    echo [ERROR] Nie znaleziono pliku uruchomieniowego (portmaster.exe / portmaster-start.exe).
    goto :end
)

echo [INFO] Sprawdzanie folderu tlumaczen i18n...
if exist "%APPDIR%\locales\pl.json" (
    echo [INFO] Znaleziono polskie tlumaczenie: %APPDIR%\locales\pl.json
) else if exist "%APPDIR%\locales\en.json" (
    echo [INFO] Znaleziono angielskie tlumaczenie: %APPDIR%\locales\en.json
) else (
    echo [WARN] Nie znaleziono plikow locales/*.json obok programu.
    echo         Tlumaczenia zostana wczytane z wbudowanych domyslow.
)
echo.

:: Uruchomienia Core (uslugi tla) - opcjonalne, jesli plik istnieje
if exist "%CORE_EXE%" (
    echo [INFO] Uruchamianie Portmaster Core (%CORE_EXE%)...
    start "" "%CORE_EXE%"
    timeout /t 2 >nul
)

:: Uruchomienia aplikacji (interfejsu)
echo [INFO] Uruchamianie Portmaster App...
if exist "%APP_EXE%" (
    start "" "%APP_EXE%"
) else if exist "%START_EXE%" (
    start "" "%START_EXE%"
)

echo.
echo [OK] Portmaster zostal uruchomiony.
echo.

:end
echo.
echo ----------------------------------------------------------------
echo  Nacisnij dowolny klawisz, zeby zamknac to okno konsoli...
echo ----------------------------------------------------------------
pause