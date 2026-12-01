[English](README.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md)

# Luma

**Mehr Licht. Weniger App.**

Eine kleine native macOS-Menüleisten-App, die den verfügbaren EDR-Spielraum des Displays für zusätzliche Helligkeit nutzt.

![Luma](docs/assets/hero.png)

## Auf das Wesentliche reduziert

- **Zwei Modi:** Moderat und Maximum; die Auswahl wird gespeichert.
- **Ein Sonnensymbol in der Menüleiste**, kein Dock-Symbol.
- **Start bei Anmeldung**, direkt im Menü schaltbar.
- **Keine Konten, Abonnements, Telemetrie oder Bildschirmaufnahme.**
- Beim Beenden wird die Verstärkung entfernt.
- Das Infofenster zeigt Version und GitHub-Link des Autors.

![Illustration des Luma-Menüs](docs/assets/menu-overview.png)

*Die Oberfläche ist derzeit auf Russisch. Die Abbildung ist eine Illustration, kein Helligkeitsvergleich.*

## Voraussetzungen

macOS 13+, Apple Silicon, ein EDR-fähiges Display und Xcode / Command Line Tools. Aus dem Quellcode bauen; die App erhält eine lokale Ad-hoc-Signatur und ist nicht von Apple notarisiert. Fertige Builds: [Releases](https://github.com/oleg-titov-ai/Luma/releases).

„Maximum“ nutzt bewusst 80% der aktuell verfügbaren EDR-Obergrenze. Renderfaktoren sind keine gemessenen Helligkeitswerte. Die tatsächliche Helligkeit wird von macOS begrenzt. Lokal auf einem MacBook Pro mit M1 Max getestet; keine photometrischen Messungen.

Build-Anleitung und technische Details folgen auf Englisch.

## Luma unterstützen

Luma ist kostenlos. Wenn die App hilfreich ist, kannst du freiwillig einen beliebigen Betrag spenden. Es gibt keine kostenpflichtigen Funktionen.

**USDT · TRON (TRC20)**

```text
TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf
```

<img src="docs/assets/donate-tron.png" width="180" alt="QR-Code der TRON-Spendenadresse">

Der QR-Code enthält nur die Adresse. Wähle **USDT im TRON-Netzwerk (TRC20)** und prüfe die Adresse. Vielen Dank!

## Development

```sh
git clone https://github.com/oleg-titov-ai/Luma.git
cd Luma
./scripts/build.sh
open Luma.app
```

Requires macOS 13+, Apple Silicon and Apple Command Line Tools / Xcode. There are no package dependencies. `scripts/build.sh` creates `Luma.app` and `Luma.zip`, and verifies the local ad-hoc signature. GitHub Actions builds the same source on macOS; remote build results are available in the repository’s Actions tab.

## Technical notes

Luma presents a click-through, one-pixel `rgba16Float` Metal surface, stretched over each EDR-capable display, with multiply compositing. It refreshes at 5 fps to keep the HDR surface active. No screen recording, network connection or telemetry is used by the brightness engine. Opening the GitHub link launches your browser.

Moderate requests a linear gain of `min(1.6, potentialEDR)`. Maximum requests `max(1.01, 0.8 × min(currentEDR, potentialEDR))`. “Maximum” therefore includes a deliberate 20% reduction, chosen for comfort. These are rendering coefficients, **not measured nits or guaranteed physical brightness multipliers**. macOS controls the actual display limit. The system brightness setting still affects the result.

The minimum 1.01 request keeps EDR activation possible when reported headroom is near 1. Supported displays are selected by `maximumPotentialExtendedDynamicRangeColorComponentValue > 1`; SDR displays are left alone. HDR/video playback, display presets and OS changes can affect compositing. Energy use and temperature may rise at higher brightness.

Launch at login uses `SMAppService`. On first launch Luma requests registration; macOS may require approval in System Settings. Switch it off in the menu before removing the app. Keep the app in a stable location. Quitting removes the overlay immediately and keeps your selected mode for the next launch.

## Validation

Locally tested on a MacBook Pro with M1 Max and its built-in EDR display: rendering at 5 fps, mode changes, overlay teardown/recreation and login-item registration. No photometer measurements or broad hardware compatibility results are claimed. See [testing notes](docs/TESTING.md).

## Project

- [Contributing](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)
- [MIT license](LICENSE)
- Author: [Oleg Titov](https://github.com/oleg-titov-ai)

Thanks to [BrightIntosh](https://github.com/niklasr22/BrightIntosh) for documenting the EDR multiply-overlay approach. Luma is an independent utility and is not affiliated with Vivid, BrightIntosh or Apple.
