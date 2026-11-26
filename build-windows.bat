@echo off
setlocal enabledelayedexpansion
title Portmaster - budowa (Windows)

:: ======================================================================
:: build-windows.bat
:: Sprawdza i (opcjonalnie) instaluje narzędzia, potem buduje Portmaster.
::
:: Uruchom ZAWSZE w Wierszu polecenia (cmd.exe), NIE w PowerShellu.
::   1. Otwórz cmd.exe
::   2. cd /d "C:\sciezka\do\portmaster1"
::   3. build-windows.bat
:: ======================================================================

set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

set "DIST=%ROOT%\dist\windows_amd64"

echo.
echo ================================================================
echo  Portmaster - budowa pod Windows
echo  Katalog: %ROOT%
echo ================================================================
echo.

:: ----------------------------------------------------------------------
:: KROK 1: Sprawdź zainstalowane narzędzia
:: ----------------------------------------------------------------------
echo [KROK 1/4] Sprawdzanie zainstalowanych narzędzi...
echo.

set "HAS_GO=0"
set "HAS_NODE=0"
set "HAS_NPM=0"
set "HAS_EARTHLY=0"
set "HAS_DOCKER=0"

where go >nul 2>&1
if %errorlevel%==0 set "HAS_GO=1"

where node >nul 2>&1
if %errorlevel%==0 set "HAS_NODE=1"

where npm >nul 2>&1
if %errorlevel%==0 set "HAS_NPM=1"

where earthly >nul 2>&1
if %errorlevel%==0 set "HAS_EARTHLY=1"

where docker >nul 2>&1
if %errorlevel%==0 set "HAS_DOCKER=1"

if %HAS_GO%==1      (echo   [OK] go)      else (echo   [BRAK] go)
if %HAS_NODE%==1    (echo   [OK] node)    else (echo   [BRAK] node)
if %HAS_NPM%==1     (echo   [OK] npm)     else (echo   [BRAK] npm)
if %HAS_EARTHLY%==1 (echo   [OK] earthly) else (echo   [BRAK] earthly)
if %HAS_DOCKER%==1  (echo   [OK] docker)  else (echo   [BRAK] docker)

echo.

:: ----------------------------------------------------------------------
:: KROK 2: Jeśli brakuje narzędzi - pokaż instrukcję i przerwij
::         (automatyczna instalacja przez .bat bywa niestabilna,
::          lepiej zainstalować ręcznie i mieć pełną kontrolę)
:: ----------------------------------------------------------------------
echo [KROK 2/4] Ocena gotowosci do budowy...
echo.

if %HAS_GO%==0 (
    echo [BRAK] Go jest wymagany do co najmniej sprogramowania portmaster-core.exe.
    echo        Pobierz i zainstaluj Go z: https://go.dev/dl/
    echo        (wybierz Windows MSI installer, nastepnie zrestartuj konsolę)
    echo.
)

if %HAS_NODE%==0 if %HAS_NPM%==0 (
    echo [BRAK] Node.js + npm sa wymagane do budowy interfejsu (Angular/Tauri).
    echo        Pobierz i zainstaluj Node.js z: https://nodejs.org/ (wersja LTS)
    echo.
)

if %HAS_EARTHLY%==0 (
    echo [INFO] Earthly nie jest zainstalowany (wymagany do pelnej budowy Earthly).
    echo        Pobierz z: https://earthly.dev/get-earthly
    echo.
)

if %HAS_DOCKER%==0 (
    echo [INFO] Docker nie jest zainstalowany (wymagany do pelnej budowy Earthly).
    echo        Pobierz z: https://www.docker.com/
    echo.
)

echo.
if %HAS_GO%==0 (
    echo >>> ZAINSTALUJ GO, Nastepnie uruchom ten skrypt ponownie. <<<
    echo.
    echo ----------------------------------------------------------------
    echo  Nacisnij dowolny klawisz, zeby zamknac to okno konsoli...
    echo ----------------------------------------------------------------
    pause
    goto :eof
)

:: ----------------------------------------------------------------------
:: KROK 3: Przygotuj katalog wyjsciowy
:: ----------------------------------------------------------------------
echo [KROK 3/4] Tworzenie katalogu wyjsciowego...
if not exist "%DIST%" mkdir "%DIST%"
echo   Katalog: %DIST%
echo.

:: ----------------------------------------------------------------------
:: KROK 4: Budowa
:: ----------------------------------------------------------------------
echo [KROK 4/4] Rozpoczecie budowy...
echo.

:: Jezeli mamy Earthly + Docker - pelna budowa
if %HAS_EARTHLY%==1 if %HAS_DOCKER%==1 (
    echo [INFO] Uzycie Earthly + Docker (pelna budowa: Go + Angular + Tauri).
    echo.

    echo [1/3] earthly +go-build --GOOS=windows --GOARCH=amd64 --CMDS=portmaster-core
    earthly +go-build --GOOS="windows" --GOARCH="amd64" --CMDS="portmaster-core"
    if errorlevel 1 goto :build_error

    echo [2/3] earthly +angular-release
    earthly +angular-release
    if errorlevel 1 goto :build_error

    echo [3/3] earthly +tauri-build --target=x86_64-pc-windows-gnu
    earthly +tauri-build --target="x86_64-pc-windows-gnu"
    if errorlevel 1 goto :build_error

    echo.
    echo [INFO] Kopiowanie artefaktow do %DIST%...
    if exist "%ROOT%\dist\windows_amd64\portmaster-core.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster-core.exe" "%DIST%\\">nul
    if exist "%ROOT%\dist\windows_amd64\portmaster-start.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster-start.exe" "%DIST%\\">nul
    if exist "%ROOT%\dist\windows_amd64\portmaster.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster.exe" "%DIST%\\">nul
    if exist "%ROOT%\dist\windows_amd64\WebView2Loader.dll" copy /y "%ROOT%\dist\windows_amd64\WebView2Loader.dll" "%DIST%\\">nul

    echo [INFO] Kopiowanie plikow i18n (locales) obok programu...
    if not exist "%DIST%\locales\" mkdir "%DIST%\locales\"
    if exist "%ROOT%\locales\en.json" copy /y "%ROOT%\locales\en.json" "%DIST%\locales\en.json">nul
    if exist "%ROOT%\locales\pl.json" copy /y "%ROOT%\locales\pl.json" "%DIST%\locales\pl.json">nul

    echo.
    echo ================================================================
    echo  SUKCES: Program zbudowany w %DIST%
    echo  Pliki i18n: %DIST%\locales\en.json, %DIST%\locales\pl.json
    echo ================================================================
    goto :end
)

:: Fallback: tylko Go (bez Earthly/Docker)
if %HAS_GO%==1 (
    echo [INFO] Earthly/Docker niedostepne. Uzycie Go (tylko portmaster-core.exe).
    echo.

    echo Kompilacja portmaster-core.exe...
    set "CGO_ENABLED=0"
    set "GOOS=windows"
    set "GOARCH=amd64"
    go build -ldflags="-s -w -X github.com/safing/portmaster/base/info.version=dev_build -X github.com/safing/portmaster/base/info.buildSource=local -X github.com/safing/portmaster/base/info.buildTime=%DATE% %TIME%" -o "%DIST%\portmaster-core.exe" ./cmds/portmaster-core
    if errorlevel 1 goto :build_error

    echo [INFO] Kopiowanie plikow i18n (locales) obok programu...
    if not exist "%DIST%\locales\" mkdir "%DIST%\locales\"
    if exist "%ROOT%\locales\en.json" copy /y "%ROOT%\locales\en.json" "%DIST%\locales\en.json">nul
    if exist "%ROOT%\locales\pl.json" copy /y "%ROOT%\locales\pl.json" "%DIST%\locales\pl.json">nul

    echo.
    echo ================================================================
    echo  UWAGO: Zbudowano tylko portmaster-core.exe (Go).
    echo  Pełna aplikacja (Tauri + Angular) wymaga Earthly + Docker.
    echo  Pliki i18n: %DIST%\locales\en.json, %DIST%\locales\pl.json
    echo ================================================================
    goto :end
)

:build_error
echo.
echo [ERROR] Budowa nie powiodla sie.
echo         Sprawdz powyższe komunikaty i sprobuj ponownie.
goto :end

:end
echo.
echo ----------------------------------------------------------------
echo  Nacisnij dowolny klawisz, zeby zamknac to okno konsoli...
echo ----------------------------------------------------------------
pause