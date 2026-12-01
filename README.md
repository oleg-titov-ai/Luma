[English](README.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md)

# Luma

**More light. Less app.**

A small native macOS menu bar app that uses your display’s EDR headroom for everyday brightness.

![Luma — More light. Less app.](docs/assets/hero.png)

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-151e28) ![Apple Silicon](https://img.shields.io/badge/Apple-Silicon-75dfcb) ![Native Swift](https://img.shields.io/badge/Native-Swift-f08052) ![MIT](https://img.shields.io/badge/License-MIT-75dfcb)

## Small by design

- **Two modes:** Moderate and Maximum, remembered between launches.
- **Always within reach:** a sun icon in the menu bar, with no Dock icon.
- **Launch at login:** enable or disable it in the same menu.
- **No accounts, subscriptions or background screen capture.**
- **Simple exit:** “Turn off and quit” removes brightness amplification.

![Illustrated overview of the Luma menu](docs/assets/menu-overview.png)

*Menu illustration, not a display-brightness comparison. The app interface is currently Russian.*

## Getting started

Download [Luma 1.4.0](https://github.com/oleg-titov-ai/Luma/releases/tag/v1.4.0) or build from source using the commands below. The generated app is locally signed, not notarized by Apple. Download the latest archive from [Releases](https://github.com/oleg-titov-ai/Luma/releases).

Launch Luma and choose **Умеренный** (Moderate) or **Максимум** (Maximum). To return to the standard display output, choose **Выключить и выйти** (Turn off and quit). “О программе…” opens the version and author’s GitHub link.

## Support Luma

Luma is free. If it makes your day a little brighter, you can send any amount you feel like. Donations are entirely optional — the app has no paid features.

**USDT · TRON (TRC20)**

```text
TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf
```

<img src="docs/assets/donate-tron.png" width="180" alt="TRON donation address QR code">

The QR code contains the address only. Select **USDT on the TRON (TRC20) network** in your wallet and double-check the address. Thank you for supporting an independent project.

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
