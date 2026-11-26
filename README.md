# Get Peace of Mind <br> with [Easy Privacy](https://safing.io/)

Portmaster is a free and open-source application firewall that does the heavy lifting for you.
Restore privacy and take back control over all your computer's network activity.

With great defaults your privacy improves without any effort. And if you want to configure and control everything down to the last detail - Portmaster has you covered too. Developed in the EU 🇪🇺, Austria.

---

## 🇵🇱 Język / Language (EN / PL)

Portmaster obsługuje tłumaczenia interfejsu z zewnętrznych plików JSON w folderze `locales/` obok programu. Pliki są odczytywane z dysku nawet po zbudowaniu aplikacji — nie trzeba jej przebudowywać, aby zmienić język.

**Wspierane języki / Supported languages:**
- `en` — English (`locales/en.json`)
- `pl` — Polski (`locales/pl.json`)

**Jak zmienić język:** Ustawienia → Język → English / Polski. Zmiana natychmiastowa, bez restartu.
**Jak dodać nowy język:** skopiuj `locales/en.json` jako `locales/<kod>.json`, przetłumacz wartości, umieść obok `portmaster.exe` i wybierz w ustawieniach.

Pełna dokumentacja i18n znajduje się w sekcji **Language support / i18n (EN / PL)** niżej oraz w pliku `agnets.md`.

__[Download for Free](https://safing.io/download/)__

__[About Us](https://safing.io/about/)__

![Portmaster User Interface](https://safing.io/assets/img/page-specific/landing/portmaster-thumbnail.png?)

_seen on:_  

[<img src="https://safing.io/assets/img/external/heise_online.svg" height="35">](https://www.heise.de/tests/Datenschutz-Firewall-Portmaster-im-Test-9611687.html)
&nbsp;&nbsp;&nbsp;
[![ghacks.net](https://safing.io/assets/img/external/ghacks.png)](https://www.ghacks.net/2022/11/08/portmaster-1-0-released-open-source-application-firewall/)
&nbsp;&nbsp;&nbsp;
[![Techlore](https://safing.io/assets/img/external/techlore.png)](https://www.youtube.com/watch?v=E8cTRhGtmcM)
&nbsp;&nbsp;&nbsp;
[![Lifehacker](https://safing.io/assets/img/external/logos/lifehacker.webp)](https://lifehacker.com/the-lesser-known-apps-everyone-should-install-on-a-new-1850223434)

## [Features](https://safing.io/features/)

1. Monitor All Network Activity
2. Full Control: Block Anything
3. Automatically Block Trackers & Malware
4. Set Global & Per‑App Settings
5. Secure DNS (Doh/DoT)
6. Record and Search Network Activity ([$](https://safing.io/pricing/))
7. Per-App Bandwidth Usage ([$](https://safing.io/pricing/))
8. [SPN, our Next-Gen Privacy Network](https://safing.io/spn/) ([$$](https://safing.io/pricing/))

# Technical Introduction

Portmaster is a privacy suite for your Windows and Linux desktop.

### Base Technology

- Portmaster integrates into network stack using nfqueue on Linux and a kernel driver (WFP) on Windows.
- Packets are intercepted at the raw packet level - every packet is seen and can be stopped.
- Ownership of connections is found using eBPF and `/proc` on Linux and a kernel driver and the IP Helper API (`iphlpapi.dll`) on Windows.
- Most settings can be defined per app, which can be matched in different ways.
- Support for special processes with weird or concealed paths/actors:
  - Snap, AppImage and Script support on Linux
  - Windows Store apps and svchost.exe system services support on Windows
- Everything is 100% local on your device. (except the SPN, naturally)
  - Updates are fully signed and downloaded automatically.
  - Intelligence data (block lists, geoip) is downloaded and applied automatically.
- The Portmaster Core Service runs as a system service, the UI elements (App, Notifier) run in user context.
- The main UI still uses electron as a wrapper :/ - but this will change in the future. You can also open the UI in the browser

### Feature: Secure DNS

- Portmaster intercepts "astray" DNS queries and reroutes them to itself for seamless integration.
- DNS queries are resolved by the default or configured DoT/DoH resolvers.
- Full support for split horizon and horizon validation to defend against rebinding attacks.

### Feature: Privacy Filter

- Define allowed network scopes: Localhost, LAN, Internet, P2P, Inbound.
- Easy rules based on Internet entities: Domain, IP, Country and more.
- Filter Lists block common malware, ad, tracker domains etc.

### Feature: Network History ($)

- Record connections and their details in a local database and search all of it later
- Auto-delete old history or delete on demand

### Feature: Bandwidth Visibility ($)

- Monitor bandwidth usage per connection and app

### Feature: SPN - Safing Privacy Network ($$)

- A Privacy Network aimed at use cases "between" VPN and Tor.
- Uses onion encryption over multiple hops just like Tor.
- Routes are chosen to cover most distance within the network to increase privacy.
- Exits are chosen near the destination server. This automatically geo-unblocks in many cases.
- Exclude apps and domains/entities from using SPN.
- Change routing algorithm and focus per app.
- Nodes are hosted by Safing (company behind Portmaster) and the community.
- Speeds are pretty decent (>100MBit/s).
- Further Reading: [SPN Whitepaper](https://safing.io/files/whitepaper/Gate17.pdf)

## Documentation

All details and guides in the dedicated [wiki](https://wiki.safing.io/)

- [Getting Started](https://wiki.safing.io/en/Portmaster/App)
- Install
  - [on Windows](https://wiki.safing.io/en/Portmaster/Install/Windows)
  - [on Linux](https://wiki.safing.io/en/Portmaster/Install/Linux)
- [Contribute](https://wiki.safing.io/en/Contribute)
- [VPN Compatibility](https://wiki.safing.io/en/Portmaster/App/Compatibility#vpn-compatibly)
- [Software Compatibility](https://wiki.safing.io/en/Portmaster/App/Compatibility)
- [Architecture](https://wiki.safing.io/en/Portmaster/Architecture)
- [Settings Handbook](https://docs.safing.io/portmaster/settings)
- [Portmaster Developer API](https://docs.safing.io/portmaster/api)

# Build Portmaster Yourself (WIP)

1. [Install Earthly CLI](https://earthly.dev/get-earthly)
2. [Install Docker Engine](https://docs.docker.com/engine/install/)
3. Run `earthly +release`
4. Find artifacts in `./dist`

## 🌐 Language support / i18n (EN / PL)

Portmaster supports interface translations through external JSON files located in the
`locales/` folder next to the program. Translations are read from disk even after the
program is built, so you can add or update a language without rebuilding the application.

### Supported languages

| Code | Language | File |
|------|----------|------|
| `en` | English | `locales/en.json` |
| `pl` | Polski (Polish) | `locales/pl.json` |

### How to change the language

1. Open Portmaster **Settings** (Ustawienia).
2. Choose **Language** (Język) — **English** or **Polski**.
3. The interface switches immediately, no restart required.
4. Your choice is saved and remembered for the next launch.

### How to add a new language

1. Copy `locales/en.json` to `locales/<code>.json` (e.g. `de.json`).
2. Translate the values, keeping the keys unchanged.
3. Place the file next to `portmaster.exe` (Windows) or in the app's `locales/` folder.
4. Select it in the Settings language dropdown.

### For developers

Translation source files live in:

- `locales/` — external JSON files read at runtime from the folder next to the built program
- `desktop/angular/src/assets/i18n/` — bundled fallback copies shipped inside the app package
- `desktop/angular/src/app/shared/i18n/translation.service.ts` — Angular service that loads
  translations (external file → bundled file → built-in English fallback)
- `desktop/tauri/src-tauri/src/commands/locale.rs` — Tauri command `read_locale_file` that
  reads `<program folder>/locales/<lang>.json` from disk

## Windows build helpers

The repository includes batch scripts for Windows (run from the repository root):

- `build-windows.bat` — build Portmaster for Windows (Earthly/Docker or plain Go fallback)
- `run-windows.bat` — run the built Portmaster application
- `dev-windows.bat` — start the development mode (Angular `ng serve` + Tauri dev)

The build script copies the `locales/` folder next to `portmaster.exe`, so translations are
available immediately after building.
