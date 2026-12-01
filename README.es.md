[English](README.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md)

# Luma

**Más luz. Menos aplicación.**

Una pequeña utilidad nativa para la barra de menús de macOS que aprovecha el margen EDR disponible de la pantalla.

![Luma](docs/assets/hero.png)

## Solo lo necesario

- **Dos modos:** Moderado y Máximo; la selección se guarda.
- **Un sol en la barra de menús**, sin icono en el Dock.
- **Inicio de sesión automático**, configurable desde el menú.
- **Sin cuentas, suscripciones, telemetría ni captura de pantalla.**
- Al salir se elimina la amplificación de brillo.
- La ventana de información muestra la versión y el GitHub del autor.

![Ilustración del menú de Luma](docs/assets/menu-overview.png)

*La interfaz está actualmente en ruso. Esta imagen es una ilustración, no una comparación del brillo medido.*

## Requisitos

macOS 13+, Apple Silicon, una pantalla compatible con EDR y Xcode / Command Line Tools. Compila el código con las instrucciones siguientes. La firma es local; la aplicación no está notarizada por Apple. Descargas: [Releases](https://github.com/oleg-titov-ai/Luma/releases).

El modo Máximo usa el 80% del límite EDR disponible en ese momento. Los factores de renderizado no equivalen a un brillo físico medido. macOS determina el límite real. Probado localmente en un MacBook Pro con M1 Max; sin mediciones fotométricas.

Las instrucciones de compilación y los detalles técnicos continúan en inglés.

## Apoya Luma

Luma es gratuita. Si te resulta útil, puedes donar la cantidad que quieras. Es totalmente opcional y no hay funciones de pago.

**USDT · TRON (TRC20)**

```text
TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf
```

<img src="docs/assets/donate-tron.png" width="180" alt="QR de la dirección TRON para donaciones">

El QR contiene solo la dirección. Selecciona **USDT en la red TRON (TRC20)** y comprueba la dirección. ¡Gracias!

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
