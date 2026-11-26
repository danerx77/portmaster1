# Portmaster — dokładna budowa programu (agnets.md)

Ten plik opisuje architekturę i proces budowania programu Portmaster
na podstawie repozytorium `danerx77/portmaster1` (gałąź
`arena/5cf7315d-portmaster1`, commit bazowy
`f6d4471bbb13d886e4dcdcd01e38e94f25b4518f`).

> Uwaga: nazwa pliku `agnets.md` została zachowana zgodnie z życzeniem
> użytkownika (prawdopodobnie chodzi o "agents.md" / dokumentację budowy).

---

## 1. Co to jest Portmaster

Portmaster to darmowa, otwarta aplikacja firewall / ochrona prywatności
stworzona przez firmę Safing (Austria, UE). Kontroluje całą aktywność
sieciową komputera, blokuje śledzenie i złośliwe oprogramowanie, oferuje
szybki DNS (DoH/DoT) oraz sieć SPN.

Aplikacja składa się z dwóch części działających oddzielnie:

* **Portmaster Core (usługa tła)** — napisana w Go, przechwytuje pakiety
  na poziomie sieciowym (nfqueue na Linuxie, sterownik WFP na Windows),
  realizuje reguły, DNS i SPN. Uruchamia się jako usługa systemowa.
* **Portmaster App (interfejs użytkownika)** — napisana w Angularze,
  pakowana przez Tauri (Rust), uruchamia się w kontekście użytkownika i
  komunikuje się z Core przez WebSocket/HTTP.

---

## 2. Struktura repozytorium (drzewo katalogów)

```
portmaster1/                          <- katalog główny projektu
├── agnets.md                          <- ten plik (dokumentacja budowy)
├── build-windows.bat                  <- budowa pod Windows (składany)
├── run-windows.bat                    <- uruchomienie programu na Windows
├── dev-windows.bat                    <- tryb deweloperski na Windows
├── locales/                           <- ZEWNĘTRZNE pliki i18n (JSON)
│   ├── en.json                        <- język angielski (źródło)
│   └── pl.json                        <- język polski (przetłumaczony)
│                                       (odczytywane z folderu nawet po buildzie)
├── Earthfile                          <- definicja budowy Earthly
├── go.mod / go.sum                    <- moduł i zależności Go
├── README.md                          <- opis projektu i instrukcja budowy
├── TESTING.md                         <- testy
├── CODE_OF_CONDUCT.md, LICENSE, ...
├── assets/                            <- zasoby graficzne (ikony, logo, czcionki)
│   └── data/                          -> symlinkowane do desktop/angular/assets
├── base/                              <- biblioteka wspólna w Go (config, db, log, info, ...)
├── cmds/                              <- punkty wejścia binariów Go
│   ├── cmdbase/
│   ├── hub                            <- usługa hub (SPN)
│   ├── portmaster-core                <- główny binary Core
│   ├── portmaster-start               <- starter/launcher (usługa + UI)
│   ├── hub, observation-hub, trafficgen, updatemgr, testsuite, winkext-test
├── service/                           <- kod usługi Core w Go
│   ├── core, firewall, network, process, profile, resolver,
│   ├── nameserver, netquery, updates, ui, intel, detection, sync, ...
├── desktop/                           <- aplikacja desktopowa (UI)
│   ├── angular/                       <- frontend Angular 16
│   │   ├── src/                       <- kod źródłowy UI
│   │   ├── projects/                  <- biblioteki @safing/ui i @safing/portmaster-api
│   │   ├── angular.json               <- konfiguracja budowy Angulara
│   │   └── package.json               <- zależności npm (Node 18)
│   └── tauri/                         <- opakowanie Tauri 2 (Rust)
│       └── src-tauri/
│           ├── tauri.conf.json5       <- konfiguracja pakowania
│           ├── Cargo.toml             <- zależności Rust
│           ├── src/main.rs            <- punkt wejścia aplikacji
│           ├── src/commands/          <- komendy wywoływane z UI
│           └── templates/             <- szablony instalatorów NSIS / WiX (Windows)
├── packaging/                         <- pakiety dystrybucyjne
│   ├── windows/                       <- skrypty PowerShell (instalatory, podpisywanie)
│   │   ├── generate_windows_installers.ps1
│   │   └── sign_binaries_in_dist.ps1
│   └── linux/                         <- deb, rpm, systemd, autostart
├── spn/                               <- sieć Safing Privacy Network (Go)
├── windows_core_dll/                  <- DLL Core dla Windows
└── windows_kext/                      <- sterownik jądra (WFP) dla Windows
```

---

## 3. System budowania — Earthly

Cała budowa jest opisana w pliku `Earthfile` (narzędzie **Earthly**).
Earthly uruchamia każdy etap w kontenerze (Docker), co gwarantuje
powtarzalność budowy na różnych maszynach.

### Kluczowe cele (targety) w Earthfile

| Cel | Co robi |
|-----|---------|
| `+build` | Buduje **wszystko**: Go binaria, Angular UI, Tauri, zasoby |
| `+go-build` | Kompiluje binaria Go (`go build ./cmds/...`) dla podanego `GOOS`/`GOARCH` |
| `+angular-release` | Buduje Angular (biblioteki + projekty `portmaster` i `tauri-builtin`) |
| `+tauri-build` | Buduje aplikację Tauri (`cargo tauri build`) dla wskazanego celu Rust |
| `+release-prep` | Łączy artefakty: binaria, `portmaster.zip`, `assets.zip`, dane intel |
| `+installer-linux` | Buduje instalatory `.deb` i `.rpm` (Linux) |
| `+go-test` | Uruchamia testy Go |
| `+go-lint` | Uruchamia `golangci-lint` |

### Wymagane narzędzia do budowy

* **Earthly CLI** — https://earthly.dev/get-earthly
* **Docker Engine** — https://docs.docker.com/engine/install/
* **Go 1.26** (w kontenerze budowlanym)
* **Node.js 18** (w kontenerze budowlanym)
* **Rust 1.89** + Tauri CLI 2.2.x (w kontenerze budowlanym)

### Przykład budowy (wszystkie platformy)

```sh
# Z katalogu głównego repozytorium:
earthly +release
```

Artefakty lądują w katalogu `./dist`:

```
./dist/
├── all/
│   ├── portmaster-ui.zip          <- spakowany frontend Angular
│   └── assets.zip                 <- zasoby (intel, geobaza, itp.)
├── linux_amd64/
│   ├── portmaster                 <- aplikacja Tauri (Linux)
│   ├── portmaster-core            <- Core (Linux)
│   ├── portmaster-start           <- starter (Linux)
│   ├── Portmaster_*.deb           <- instalator deb
│   └── Portmaster_*.rpm           <- instalator rpm
├── windows_amd64/
│   ├── portmaster.exe             <- aplikacja Tauri (Windows)
│   ├── portmaster-core.exe        <- Core (Windows)
│   ├── portmaster-start.exe       <- starter (Windows, bez konsoli -H windowsgui)
│   └── WebView2Loader.dll         <- wymagana przez WebView2 na Windows
├── intel/                         <- dane wywiadowcze (block listy, geoip)
└── downloaded/                    <- KEXT i core DLL z wydania stabilnego
```

---

## 4. Budowa poszczególnych części

### 4.1 Backend / Core (Go)

Kod źródłowy w `service/` i punkty wejścia w `cmds/`. Kompilacja przez
Earthly cel `+go-build`:

* `GOOS=linux / windows`, `GOARCH=amd64 / arm64`
* Na Windows `portmaster-start` kompilowany z `CGO_ENABLED=1` i
  linkerem `-H windowsgui` (brak dodatkowego okna konsoli).
* Wersja wbudowywana przez flagi linkerowe `-X`:
  * `base/info.version`
  * `base/info.buildSource`
  * `base/info.buildTime`

Moduł Go: `github.com/safing/portmaster` (plik `go.mod`).

### 4.2 Frontend (Angular 16)

Katalog `desktop/angular/`. Zależności w `package.json`.
Biblioteki udostępniane jako pakiety Angulara:

* `@safing/ui` — `desktop/angular/projects/safing/ui/`
* `@safing/portmaster-api` — `desktop/angular/projects/safing/portmaster-api/`

Projekty aplikacji (w `angular.json`):

* `portmaster` — główne okno aplikacji (`--base-href /ui/modules/portmaster/`)
* `tauri-builtin` — frontend osadzony w Tauri (`--base-href /`)
* `portmaster-chrome-extension` — rozszerzenie Chrome

Skrypty npm:

* `npm run build` — budowa wersji produkcyjnej
* `npm run build-tauri` — budowa pod Tauri
* `npm run serve` — serwer deweloperski

### 4.3 Pakowanie desktopowe (Tauri 2, Rust)

Katalog `desktop/tauri/`. Konfiguracja w `src-tauri/tauri.conf.json5`.

* Frontend: `../../angular/dist/tauri-builtin`
* Produkty: `portmaster` / `portmaster.exe` (+ `WebView2Loader.dll` na Windows)
* Instalatory (bundle):
  * Linux: `.deb`, `.rpm`
  * Windows: `nsis` (i opcjonalnie `msi` w szablonach WiX)

Pliki instalatora Windows szukaj w `desktop/tauri/src-tauri/templates/`.

---

## 5. Budowa i uruchomienie na Windows (pliki .bat)

W katalogu głównym repozytorium dodano skrypty batch dla Windows:

| Plik | Przeznaczenie |
|------|---------------|
| `build-windows.bat` | Buduje program pod Windows (Earthly, jeśli dostępne; w przeciwnym razie bezpośrednia kompilacja Go binariów Core) |
| `run-windows.bat` | Uruchamia zbudowaną aplikację Portmaster |
| `dev-windows.bat` | Uruchamia tryb deweloperski (Angular `ng serve` + Tauri dev) |

Wszystkie skrypty zakładają uruchomienie z katalogu głównego repozytorium
(`C:\...\portmaster1>`).

---

## 6. i18n — wsparcie wielojęzyczne (zewnętrzne pliki JSON)

Portmaster nie miał wcześniej tłumaczeń interfejsu (tylko ustawienia
locale Angulara do formatowania dat/liczb). Dodano system i18n spełniający
wymaganie "nawet po zbudowaniu programu pliki JSON są odczytywane z
folderu".

### Jak to działa

1. Pliki tłumaczeń znajdują się w katalogu `locales/` w głównym katalogu
   repozytorium:
   * `locales/en.json` — angielski (źródło)
   * `locales/pl.json` — polski

2. Podczas budowy Windows plik `build-windows.bat` kopiuje katalog
   `locales/` obok zbudowanego pliku `portmaster.exe` (do `dist/windows_amd64/locales/`).

3. Usługa Angulara `TranslationService` (`desktop/angular/src/app/shared/i18n/`)
   ładuje tłumaczenia w tej kolejności (z fallbackiem):
   1. przez komendę Tauri `read_locale_file` — czytanie **zewnętrznego**
      pliku `<katalog z programem>/locales/<jezyk>.json` z dysku
      (działa już po zbudowaniu, bez przebudowy aplikacji);
   2. przez HTTP z zasobów wbudowanych (`assets/i18n/<jezyk>.json`);
   3. z wbudowanych ciągów domyślnych (język angielski).

4. Wybrany język jest zapamiętywany w `localStorage` (`portmaster-lang`).
   Zmiana języka działa natychmiast, bez przeładowania strony.

5. W interfejsie używa się rury `translate` lub usługi `TranslationService`,
   np. `{{ 'settings.title' | translate }}` lub `this.t('settings.title')`.

### Jak dodać nowy język

1. Skopiuj `locales/en.json` do `locales/<kod>.json` (np. `de.json`).
2. Przetłumacz wartości (klucze zostaw bez zmian).
3. Dodaj nowy język do selektora w `desktop/angular/src/app/pages/settings/settings.html`.
4. Skopiuj plik też do `desktop/angular/src/assets/i18n/` (fallback wbudowany).

---

## 7. Szybka ściągawka komend

```sh
# Buduj wszystko (wymaga Earthly + Docker)
earthly +release

# Tylko binaria Go dla Windows (amd64)
earthly +go-build --GOOS="windows" --GOARCH="amd64"

# Tylko frontend Angular
earthly +angular-release

# Tylko Tauri dla Windows
earthly +tauri-build --target="x86_64-pc-windows-gnu"

# Testy Go
earthly +go-test

# Windows: budowa i uruchomienie (w PowerShell / cmd)
.\build-windows.bat
.\run-windows.bat
```

---

## 8. Autorzy i licencja

Portmaster jest rozwijany przez **Safing Limited Inc** (Austria, EU).
Kod na licencji open-source (patrz `LICENSE`). Szczegóły w `README.md`
oraz na wiki: https://wiki.safing.io/

---
*Dokumentacja wygenerowana na potrzeby gałęzi `arena/5cf7315d-portmaster1` (2026-11-26).*