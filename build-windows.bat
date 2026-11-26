@echo off
setlocal enabledelayedexpansion
title Portmaster - budowa i instalacja zaleznosci (Windows)

:: ======================================================================
:: build-windows.bat
:: Instaluje wymagane narzędzia i buduje Portmaster pod Windows.
::
:: Uruchom z katalogu głównego repozytorium (Wiersz polecenia cmd.exe):
::     C:\...\portmaster1> build-windows.bat
::
:: Opcje:
::   --skip-install   Pomiń instalację narzędzi (użyj jeśli masz je już)
:: ======================================================================

:: Konfiguracja wersji narzędzi (możesz zmienić na nowsze)
set "GO_VERSION=1.22.0"
set "NODE_VERSION=20.11.0"
set "EARTHLY_VERSION=0.8.9"

:: Ścieżki
set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

set "TEMP_DOWNLOAD=%TEMP%\portmaster-install"
set "DIST=%ROOT%\dist\windows_amd64"
set "GO_INSTALLER=%TEMP_DOWNLOAD%\go-installer.msi"
set "NODE_INSTALLER=%TEMP_DOWNLOAD%\node-installer.msi"
set "EARTHLY_EXE=%TEMP_DOWNLOAD%\earthly.exe"

:: Czy pominąć instalację?
set "SKIP_INSTALL=0"
if not "%~1"=="" if "%~1"=="--skip-install" set "SKIP_INSTALL=1"

echo.
echo ================================================================
echo  Portmaster - budowa pod Windows
echo  Katalog: %ROOT%
echo ================================================================
echo.

:: Tworzenie katalogu tymczasowego na instalatory
if not exist "%TEMP_DOWNLOAD%" mkdir "%TEMP_DOWNLOAD%"

:: ----------------------------------------------------------------------
:: Funkcja: sprawdź czy narzędzie jest w PATH
:: Ustawia zmienne HAS_<NARZĘDZIE>=1 lub 0
:: ----------------------------------------------------------------------
:check_tools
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

goto :eof

:: ----------------------------------------------------------------------
:: Funkcja: pobierz plik (curl lub PowerShell)
:: %1 = URL, %2 = plik docelowy
:: ----------------------------------------------------------------------
:download_file
set "URL=%~1"
set "DEST=%~2"

echo [INFO] Pobieranie: %URL%
echo [INFO] Do: %DEST%

:: Spróbuj curl (dostępny w Windows 10+)
curl -L -o "%DEST%" "%URL%" >nul 2>&1
if %errorlevel%==0 (
    echo [OK] Pobrano pomyślnie.
    goto :eof
)

:: Fallback: PowerShell Invoke-WebRequest
echo [WARN] curl niedostępny, próba przez PowerShell...
powershell -Command "Invoke-WebRequest -Url '%URL%' -OutFile '%DEST%'" >nul 2>&1
if %errorlevel%==0 (
    echo [OK] Pobrano pomyślnie (PowerShell).
    goto :eof
)

echo [ERROR] Nie udało się pobrać: %URL%
goto :eof

:: ----------------------------------------------------------------------
:: Funkcja: zainstaluj Go (MSI, cicho)
:: ----------------------------------------------------------------------
:install_go
echo.
echo [STEP] Instalowanie Go %GO_VERSION%...

set "GO_URL=https://go.dev/dl/go%GO_VERSION%.windows-amd64.msi"
call :download_file "%GO_URL%" "%GO_INSTALLER%"

if not exist "%GO_INSTALLER%" (
    echo [ERROR] Nie udało się pobrać instalatora Go.
    goto :eof
)

echo [INFO] Uruchamianie instalatora Go (cicho, może potrwać chwilę)...
msiexec /i "%GO_INSTALLER%" /quiet /norestart >nul 2>&1
if %errorlevel%==0 (
    echo [OK] Go zainstalowany.
    set "HAS_GO=1"
) else (
    echo [ERROR] Instalacja Go nie powiodła się.
)

goto :eof

:: ----------------------------------------------------------------------
:: Funkcja: zainstaluj Node.js (MSI, cicho)
:: ----------------------------------------------------------------------
:install_node
echo.
echo [STEP] Instalowanie Node.js %NODE_VERSION% (z npm)...

set "NODE_URL=https://nodejs.org/dist/v%NODE_VERSION%/node-v%NODE_VERSION%-x64.msi"
call :download_file "%NODE_URL%" "%NODE_INSTALLER%"

if not exist "%NODE_INSTALLER%" (
    echo [ERROR] Nie udało się pobrać instalatora Node.js.
    goto :eof
)

echo [INFO] Uruchamianie instalatora Node.js (cicho, może potrwać chwilę)...
msiexec /i "%NODE_INSTALLER%" /quiet /norestart >nul 2>&1
if %errorlevel%==0 (
    echo [OK] Node.js i npm zainstalowane.
    set "HAS_NODE=1"
    set "HAS_NPM=1"
) else (
    echo [ERROR] Instalacja Node.js nie powiodła się.
)

goto :eof

:: ----------------------------------------------------------------------
:: Funkcja: zainstaluj Earthly (pojedynczy plik exe)
:: ----------------------------------------------------------------------
:install_earthly
echo.
echo [STEP] Instalowanie Earthly %EARTHLY_VERSION%...

set "EARTHLY_URL=https://github.com/earthly/earthly/releases/download/v%EARTHLY_VERSION%/earthly-windows-amd64.exe"
call :download_file "%EARTHLY_URL%" "%EARTHLY_EXE%"

if not exist "%EARTHLY_EXE%" (
    echo [ERROR] Nie udało się pobrać Earthly.
    goto :eof
)

:: Skopiuj do C:\Windows (już w PATH) lub %USERPROFILE%\bin
copy /y "%EARTHLY_EXE%" "C:\Windows\earthly.exe" >nul 2>&1
if %errorlevel%==0 (
    echo [OK] Earthly zainstalowany (C:\Windows\earthly.exe).
    set "HAS_EARTHLY=1"
) else (
    echo [WARN] Nie można skopiować do C:\Windows. Próba %USERPROFILE%\bin...
    if not exist "%USERPROFILE%\bin" mkdir "%USERPROFILE%\bin"
    copy /y "%EARTHLY_EXE%" "%USERPROFILE%\bin\earthly.exe" >nul 2>&1
    if %errorlevel%==0 (
        echo [OK] Earthly zainstalowany (%USERPROFILE%\bin\earthly.exe).
        echo [WARN] Dodaj %USERPROFILE%\bin do PATH ręcznie lub zrestartuj konsolę.
        set "HAS_EARTHLY=1"
    ) else (
        echo [ERROR] Instalacja Earthly nie powiodła się.
    )
)

goto :eof

:: ----------------------------------------------------------------------
:: Główna logika
:: ----------------------------------------------------------------------

call :check_tools

echo [INFO] Sprawdzanie zainstalowanych narzędzi:
if %HAS_GO%==1 (echo   [OK] Go) else (echo   [BRAK] Go)
if %HAS_NODE%==1 (echo   [OK] Node.js) else (echo   [BRAK] Node.js)
if %HAS_NPM%==1 (echo   [OK] npm) else (echo   [BRAK] npm)
if %HAS_EARTHLY%==1 (echo   [OK] Earthly) else (echo   [BRAK] Earthly)
if %HAS_DOCKER%==1 (echo   [OK] Docker) else (echo   [BRAK] Docker)
echo.

:: Jeśli nie --skip-install, zainstaluj brakujące
if %SKIP_INSTALL%==0 (
    if %HAS_GO%==0 call :install_go
    if %HAS_NODE%==0 call :install_node
    if %HAS_EARTHLY%==0 call :install_earthly

    echo.
    echo [INFO] Ponowne sprawdzenie narzędzi po instalacji...
    call :check_tools
) else (
    echo [INFO] Pomijanie instalacji (--skip-install).
)

echo.

:: Tworzenie katalogu wyjściowego
if not exist "%DIST%" mkdir "%DIST%"

:: ----------------------------------------------------------------------
:: Ścieżka A: pełna budowa przez Earthly + Docker (Go + Angular + Tauri)
:: ----------------------------------------------------------------------
if %HAS_EARTHLY%==1 if %HAS_DOCKER%==1 (
    echo [STEP 1/3] Budowanie przez Earthly (+go-build +angular-release +tauri-build)...
    earthly +go-build --GOOS="windows" --GOARCH="amd64" --CMDS="portmaster-core"
    if errorlevel 1 goto :build_failed
    earthly +go-build --GOOS="windows" --GOARCH="amd64" --CMDS="portmaster-start"
    if errorlevel 1 goto :build_failed
    earthly +angular-release
    if errorlevel 1 goto :build_failed
    earthly +tauri-build --target="x86_64-pc-windows-gnu"
    if errorlevel 1 goto :build_failed

    echo [STEP 2/3] Kopiowanie artefaktów do %DIST%...
    if exist "%ROOT%\dist\windows_amd64\portmaster-core.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster-core.exe" "%DIST%\\">nul
    if exist "%ROOT%\dist\windows_amd64\portmaster-start.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster-start.exe" "%DIST%\\">nul
    if exist "%ROOT%\dist\windows_amd64\portmaster.exe" copy /y "%ROOT%\dist\windows_amd64\portmaster.exe" "%DIST%\\">nul
    if exist "%ROOT%\dist\windows_amd64\WebView2Loader.dll" copy /y "%ROOT%\dist\windows_amd64\WebView2Loader.dll" "%DIST%\\">nul

    echo [STEP 3/3] Kopiowanie zewnętrznych plików i18n (locales) obok programu...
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
:build_failed
if %HAS_GO%==1 (
    echo.
    echo [INFO] Earthly/Docker niedostępne lub budowa nie powiodła się.
    echo        Próba budowy bezpośrednia za pomocą Go (tylko binaria Core).
    echo.

    echo [STEP 1/2] Kompilacja portmaster-core.exe...
    set "CGO_ENABLED=0"
    set "GOOS=windows"
    set "GOARCH=amd64"
    go build -ldflags="-s -w -X github.com/safing/portmaster/base/info.version=dev_build -X github.com/safing/portmaster/base/info.buildSource=local -X github.com/safing/portmaster/base/info.buildTime=%DATE% %TIME%" -o "%DIST%\portmaster-core.exe" ./cmds/portmaster-core
    if errorlevel 1 (
        echo [ERROR] Kompilacja portmaster-core.exe nie powiodła się.
        goto :end
    )

    echo [STEP 2/2] Kopiowanie zewnętrznych plików i18n (locales) obok programu...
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
    echo [ERROR] Brak Earthly, Dockera ani Go - nie można zbudować programu.
    echo.
    echo [ROZWIĄZANIE] Uruchom ponownie ten skrypt bez --skip-install,
    echo         automatycznie zainstaluje Go, Node.js i Earthly.
    echo         Docker trzeba zainstalować ręcznie z https://www.docker.com/
    echo         (wymagany tylko dla pełnej budowy przez Earthly).
)

:end
echo.
echo ----------------------------------------------------------------
echo  Nacisnij dowolny klawisz, zeby zamknac to okno konsoli...
echo ----------------------------------------------------------------
pause