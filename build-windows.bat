@echo off
setlocal enabledelayedexpansion
title Portmaster - Budowa (Windows) - instalacja i budowa

:: ======================================================================
:: build-windows.bat
:: Instaluje brakujace narzedzia i buduje Portmaster pod Windows.
::
:: Uruchamiaj dwuklikiem myszką lub w cmd.exe.
:: Okno zostanie otwarte i pozostanie otwarte po zakonczeniu.
:: ======================================================================

set "ROOT=%~dp0"
if not defined ROOT set "ROOT=%CD%"
cd /d "%ROOT%"

set "TEMP_DOWNLOAD=%TEMP%\portmaster-install"
set "DIST=%ROOT%\dist\windows_amd64"

:: Wersje narzedzi
set "GO_VERSION=1.22.0"
set "NODE_VERSION=20.11.0"
set "EARTHLY_VERSION=0.8.9"

echo.
echo ================================================================
echo  Portmaster - budowa pod Windows
echo  Katalog: %ROOT%
echo ================================================================
echo.

:: ----------------------------------------------------------------------
:: KROK 0: Tworzenie folderu tymczasowego na instalatory
:: ----------------------------------------------------------------------
echo [KROK 0/5] Preparowanie folderu tymczasowego...
if not exist "%TEMP_DOWNLOAD%" mkdir "%TEMP_DOWNLOAD%"
echo   Folder: %TEMP_DOWNLOAD%
echo.

:: ----------------------------------------------------------------------
:: KROK 1: Sprawdź zainstalowane narzędzia
:: ----------------------------------------------------------------------
echo [KROK 1/5] Sprawdzanie zainstalowanych narzędzi...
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
:: KROK 2: Instaluj brakujace narzedzia (automatycznie)
:: ----------------------------------------------------------------------
echo [KROK 2/5] Instalowanie brakujących narzędzi...
echo.

set "NEED_RESTART=0"

:: --- GO ---
if %HAS_GO%==0 (
    echo [INFO] Go nie znaleziony. Instalowanie Go %GO_VERSION%...
    set "GO_URL=https://go.dev/dl/go%GO_VERSION%.windows-amd64.msi"
    set "GO_MSI=%TEMP_DOWNLOAD%\go-installer.msi"

    echo [INFO] Pobieranie Go (moze potrwac kilka minut)...
    powershell -Command "Invoke-WebRequest -Url '%GO_URL%' -OutFile '%GO_MSI%'" 
    if %errorlevel%==0 (
        echo [OK] Pobrano Go.
        echo [INFO] Uruchamianie instalatora Go (okno instalatora sie otworzy)...
        msiexec /i "%GO_MSI%" /qb /norestart
        if %errorlevel%==0 (
            echo [OK] Go zainstalowany.
            set "HAS_GO=1"
            set "NEED_RESTART=1"
        ) else (
            echo [ERROR] Instalacja Go nie powiodla sie.
        )
    ) else (
        echo [ERROR] Nie udalo sie pobrac Go. Pobierz recznie z: https://go.dev/dl/
    )
    echo.
) else (
    echo [INFO] Go juz zainstalowany, pomijam.
)

:: --- NODE.JS + NPM ---
if %HAS_NODE%==0 (
    echo [INFO] Node.js nie znaleziony. Instalowanie Node.js %NODE_VERSION% (z npm)...
    set "NODE_URL=https://nodejs.org/dist/v%NODE_VERSION%/node-v%NODE_VERSION%-x64.msi"
    set "NODE_MSI=%TEMP_DOWNLOAD%\node-installer.msi"

    echo [INFO] Pobieranie Node.js (moze potrwac kilka minut)...
    powershell -Command "Invoke-WebRequest -Url '%NODE_URL%' -OutFile '%NODE_MSI%'"
    if %errorlevel%==0 (
        echo [OK] Pobrano Node.js.
        echo [INFO] Uruchamianie instalatora Node.js (okno instalatora sie otworzy)...
        msiexec /i "%NODE_MSI%" /qb /norestart
        if %errorlevel%==0 (
            echo [OK] Node.js i npm zainstalowane.
            set "HAS_NODE=1"
            set "HAS_NPM=1"
            set "NEED_RESTART=1"
        ) else (
            echo [ERROR] Instalacja Node.js nie powiodla sie.
        )
    ) else (
        echo [ERROR] Nie udalo sie pobrac Node.js. Pobierz recznie z: https://nodejs.org/
    )
    echo.
) else (
    echo [INFO] Node.js juz zainstalowany, pomijam.
)

:: --- EARTHLY ---
if %HAS_EARTHLY%==0 (
    echo [INFO] Earthly nie znaleziony. Instalowanie Earthly %EARTHLY_VERSION%...
    set "EARTHLY_URL=https://github.com/earthly/earthly/releases/download/v%EARTHLY_VERSION%/earthly-windows-amd64.exe"
    set "EARTHLY_EXE=%TEMP_DOWNLOAD%\earthly.exe"

    echo [INFO] Pobieranie Earthly...
    powershell -Command "Invoke-WebRequest -Url '%EARTHLY_URL%' -OutFile '%EARTHLY_EXE%'"
    if %errorlevel%==0 (
        echo [OK] Pobrano Earthly.
        echo [INFO] Kopiowanie Earthly do C:\Windows\ (wymaga uprawnien administracyjnych)...
        copy /y "%EARTHLY_EXE%" "C:\Windows\earthly.exe" >nul 2>&1
        if %errorlevel%==0 (
            echo [OK] Earthly zainstalowany (C:\Windows\earthly.exe).
            set "HAS_EARTHLY=1"
        ) else (
            echo [WARN] Nie udalo sie skopiować do C:\Windows. Proba %USERPROFILE%\bin...
            if not exist "%USERPROFILE%\bin" mkdir "%USERPROFILE%\bin"
            copy /y "%EARTHLY_EXE%" "%USERPROFILE%\bin\earthly.exe" >nul 2>&1
            if %errorlevel%==0 (
                echo [OK] Earthly zainstalowany (%USERPROFILE%\bin\earthly.exe).
                echo [WARN] Dodaj %USERPROFILE%\bin do PATH recznie i zrestartuj konsolę.
                set "HAS_EARTHLY=1"
            ) else (
                echo [ERROR] Instalacja Earthly nie powiodla sie.
            )
        )
    ) else (
        echo [ERROR] Nie udalo sie pobrac Earthly. Pobierz recznie z: https://earthly.dev/get-earthly
    )
    echo.
) else (
    echo [INFO] Earthly juz zainstalowany, pomijam.
)

:: --- DOCKER (tylko informacja, nie instalujemy automatycznie) ---
if %HAS_DOCKER%==0 (
    echo [INFO] Docker nie znaleziony.
    echo        Docker jest wymagany TYLKO do pelnej budowy przez Earthly.
    echo        Zainstaluj recznie z: https://www.docker.com/
    echo        (mozesz pominac i uzyc fallbacku - tylko Go)
    echo.
) else (
    echo [INFO] Docker juz zainstalowany, pomijam.
)

echo.
if %NEED_RESTART%==1 (
    echo [WAZNE] Niektóre narzedzia wymagaja zrestartowania konsoli, aby PATH byl aktualizowany.
    echo        ZAMKNIJ TO OKNO, otworz nowe cmd.exe i uruchom ten skrypt ponownie.
    echo.
    echo ----------------------------------------------------------------
    echo  Nacisnij dowolny klawisz, zeby zamknac...
    echo ----------------------------------------------------------------
    pause
    goto :eof
)

:: ----------------------------------------------------------------------
:: KROK 3: Ponowne sprawdzenie po instalacji
:: ----------------------------------------------------------------------
echo [KROK 3/5] Ponowne sprawdzenie narzedzi po instalacji...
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
:: KROK 4: Budowa
:: ----------------------------------------------------------------------
echo [KROK 4/5] Budowa Portmaster...
echo.

if %HAS_GO%==0 (
    echo [ERROR] Go jest wymagany i nie zostal zainstalowany/znaleziony.
    echo        Zainstaluj Go recznie z: https://go.dev/dl/
    echo        Nastepnie uruchom ten skrypt ponownie.
    echo.
    goto :end
)

:: Tworzenie katalogu wyjsciowego
if not exist "%DIST%" mkdir "%DIST%"

:: Sciezka A: Earthly + Docker (pelna budowa)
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

:: Sciezka B: Tylko Go (fallback, bez Earthly/Docker)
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
    echo  Pelna aplikacja (Tauri + Angular) wymaga Earthly + Docker.
    echo  Pliki i18n: %DIST%\locales\en.json, %DIST%\locales\pl.json
    echo ================================================================
    goto :end
)

:build_error
echo.
echo [ERROR] Budowa nie powiodla sie.
echo         Sprawdz powyzsze komunikaty i sprobuj ponownie.
goto :end

:end
echo.
echo ----------------------------------------------------------------
echo  Nacisnij dowolny klawisz, zeby zamknac to okno konsoli...
echo ----------------------------------------------------------------
pause