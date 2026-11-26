@echo off
:: ======================================================================
:: build-windows.bat
:: Buduje program Portmaster pod Windows.
::
:: Uruchom z katalogu głównego repozytorium:
::     C:\...\portmaster1> build-windows.bat
::
:: Co robi skrypt:
::   1. Sprawdza obecność wymaganych narzędzi (Earthly, Docker, Go).
::   2. Jeśli Earthly + Docker są dostępne -> buduje przez Earthly
::      (Go binaria + Angular + Tauri + zasoby + folder locales).
::   3. Jeśli Earthly nie jest dostępne, ale Go tak -> buduje bezpośrednio
::      binaria Go Core (portmaster-core.exe, portmaster-start.exe).
::   4. Kopiuje zewnętrzne pliki i18n (locales/*.json) obok zbudowanego
::      programu, aby tłumaczenia były czytane z folderu nawet po buildzie.
:: ======================================================================

setlocal enabledelayedexpansion
title Portmaster - budowa (Windows)

:: Katalog główny repozytorium (miejsce, w którym leży ten skrypt)
set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

echo.
echo ================================================================
echo  Portmaster - budowa pod Windows
echo  Katalog: %ROOT%
echo ================================================================
echo.

:: Sprawdź narzędzia
where earthly >nul 2>&1
set "HAS_EARTHLY=%errorlevel%"
where docker >nul 2>&1
set "HAS_DOCKER=%errorlevel%"
where go >nul 2>&1
set "HAS_GO=%errorlevel%"
where npm >nul 2>&1
set "HAS_NPM=%errorlevel%"

if "%HAS_EARTHLY%"=="0" (
    echo [INFO] Znaleziono Earthly.
) else (
    echo [WARN] Earthly nie znaleziony w PATH.
)
if "%HAS_DOCKER%"=="0" (
    echo [INFO] Znaleziono Docker.
) else (
    echo [WARN] Docker nie znaleziony w PATH.
)
if "%HAS_GO%"=="0" (
    echo [INFO] Znaleziono Go.
) else (
    echo [WARN] Go nie znaleziony w PATH.
)
echo.

:: Tworzenie katalogu wyjściowego
set "DIST=%ROOT%\dist\windows_amd64"
if not exist "%DIST%" mkdir "%DIST%"

:: ----------------------------------------------------------------------
:: Ścieżka A: budowa przez Earthly (pełna: Go + Angular + Tauri)
:: ----------------------------------------------------------------------
if "%HAS_EARTHLY%"=="0" if "%HAS_DOCKER%"=="0" (
    echo [STEP 1/3] Budowanie przez Earthly (+go-build +angular-release +tauri-build)...
    earthly +go-build --GOOS="windows" --GOARCH="amd64" --CMDS="portmaster-core"
    if errorlevel 1 goto :earthly_failed
    earthly +go-build --GOOS="windows" --GOARCH="amd64" --CMDS="portmaster-start"
    if errorlevel 1 goto :earthly_failed
    earthly +angular-release
    if errorlevel 1 goto :earthly_failed
    earthly +tauri-build --target="x86_64-pc-windows-gnu"
    if errorlevel 1 goto :earthly_failed

    echo [STEP 2/3] Kopiowanie artefaktów do %DIST%...
    if exist "%ROOT%\dist\windows_amd64\portmaster-core.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster-core.exe" "%DIST%\">nul
    if exist "%ROOT%\dist\windows_amd64\portmaster-start.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster-start.exe" "%DIST%\">nul
    if exist "%ROOT%\dist\windows_amd64\portmaster.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster.exe" "%DIST%\">nul
    if exist "%ROOT%\dist\windows_amd64\WebView2Loader.dll" copy /y "%ROOT%\dist\windows_amd64\WebView2Loader.dll" "%DIST%\">nul

    echo [STEP 3/3] Kopiowanie zewnętrznych plikow i18n (locales) obok programu...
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

:: ----------------------------------------------------------------------
:: Ścieżka B: fallback - tylko binaria Go (gdy brak Earthly/Docker)
:: ----------------------------------------------------------------------
:earthly_failed
if "%HAS_GO%"=="0" (
    echo.
    echo [INFO] Earthly niedostepny lub nie powiodl sie. Proba budowy
    echo        bezpośrednia za pomoca Go (tylko binaria Core).
    echo.

    echo [STEP 1/2] Kompilacja portmaster-core.exe...
    set "CGO_ENABLED=0"
    set "GOOS=windows"
    set "GOARCH=amd64"
    go build -ldflags="-s -w -X github.com/safing/portmaster/base/info.version=dev_build -X github.com/safing/portmaster/base/info.buildSource=local -X github.com/safing/portmaster/base/info.buildTime=%DATE% %TIME%" -o "%DIST%\portmaster-core.exe" ./cmds/portmaster-core
    if errorlevel 1 (
        echo [ERROR] Kompilacja portmaster-core.exe nie powiodla sie.
        goto :end
    )

    echo [STEP 2/2] Kopiowanie zewnętrznych plikow i18n (locales) obok programu...
    if not exist "%DIST%\locales\" mkdir "%DIST%\locales\"
    if exist "%ROOT%\locales\en.json" copy /y "%ROOT%\locales\en.json" "%DIST%\locales\en.json">nul
    if exist "%ROOT%\locales\pl.json" copy /y "%ROOT%\locales\pl.json" "%DIST%\locales\pl.json">nul

    echo.
    echo ================================================================
    echo  UWAGO: Zbudowano tylko portmaster-core.exe (Go).
    echo  Pełna aplikacja (Tauri + Angular) wymaga Earthly + Docker.
    echo  Pliki i18n: %DIST%\locales\en.json, %DIST%\locales\pl.json
    echo ================================================================
) else (
    echo [ERROR] Brak Earthly, Dockera ani Go - nie mozna zbudowac programu.
    echo         Zainstaluj Earthly (https://earthly.dev/get-earthly) i Docker,
    echo         lub co najmniej Go (https://go.dev/dl/).
)

:end
echo.
echo ----------------------------------------------------------------
echo  Nacisnij dowolny klawisz, zeby zamknac to okno konsoli...
echo ----------------------------------------------------------------
pause