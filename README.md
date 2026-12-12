[English](README.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md)

# Luma

**More light. Less app.**

A tiny native macOS menu bar app that uses your display’s available EDR headroom for extra brightness.

![Luma — More light. Less app.](docs/assets/hero.png)

At limited EDR headroom, Maximum never requests less gain than Moderate.

## Download and install

**No Terminal or Xcode required** to use the app.

1. [Download Luma.zip](https://github.com/oleg-titov-ai/Luma/releases/latest/download/Luma.zip).
2. Double-click the ZIP to extract **Luma.app**.
3. Drag **Luma.app** into **Applications**.
4. Open **Luma** from Applications. There is no main window or Dock icon — that is expected.
5. Click the **sun icon at the top right of the menu bar**.
6. Choose **Moderate** or **Maximum**. The menu closes; Luma keeps running.
7. Choose **Turn off** to restore standard brightness while keeping the app open. **Turn off and quit** exits completely.
8. Keep **Launch at login** checked for automatic startup. If the menu offers a settings approval action, open it and approve launch at login.

**Language:** Luma follows the system language on first launch. Use **Language** to choose English, Russian, German or Spanish, or return to **System language**. Language, mode and the off state are remembered.

**Update:** quit the old Luma from its menu, download the new ZIP, replace Luma.app in Applications and reopen it. Preferences are kept.

**Uninstall:** uncheck Launch at login, quit Luma and move Luma.app to Trash.

### If macOS prevents Luma from opening

This build is locally signed and not notarized by Apple. On first launch, macOS may say the developer cannot be verified or Apple could not check the app for malicious software. If you trust your downloaded copy of Luma, allow this specific app:

1. First try to open **Luma.app** from Applications, then dismiss the warning.
2. Open ** → System Settings → Privacy & Security**.
3. Scroll to the security section and click **Open Anyway** beside the message about Luma.
4. Use Touch ID or your Mac user password if requested, then click **Open** in the confirmation dialog.
5. Look for the sun in the menu bar — Luma has no main window.

If Open Anyway is missing, try opening Luma.app again and return to Settings. Do not disable macOS security globally. These steps apply to an unverified developer; a warning that malware was detected requires separate investigation.

[Apple instructions](https://support.apple.com/en-us/102445).

![Illustration of the Luma menu](docs/assets/menu-overview.png)

*UI illustration, not a measured brightness comparison.*

## Keyboard shortcuts and updates

⌃⌥⌘1 — Moderate, ⌃⌥⌘2 — Maximum, ⌃⌥⌘0 — Turn off. Hold Control, Option and Command and press a top-row number. The shortcuts work across apps while Luma is running. Disable them under Keyboard shortcuts. If unavailable, free the combinations and enable them again.

Check for updates… contacts GitHub only on request. If a newer release is available, open its page and download Luma.zip. Install it manually.

## Small by design

- **Moderate:** fixed 1.6 linear gain.
- **Maximum:** enhanced brightness within the display’s capabilities.
- **Turn off:** standard brightness, with Luma still available in the menu bar.
- Launch at login, four interface languages, and **👉 About…** with version, GitHub, optional donations and QR code.
- No accounts, subscriptions, telemetry, screen recording or app package dependencies.

## Compatibility

**macOS 13+ · Intel or Apple Silicon · an EDR-capable display.**

**The built-in M1 MacBook Air panel is not an XDR display.** Luma cannot raise its physical luminance beyond its hardware limit. Boost modes are disabled when no eligible EDR screen is present; see Display compatibility in the menu. External monitors are checked independently. MacBook Pro 14/16 models with Liquid Retina XDR have hardware HDR headroom; a standard 13-inch Pro is not automatically compatible because of its name. Luma checks EDR support automatically. It cannot add brightness headroom to an SDR-only display.

System brightness controls still affect the result. macOS controls the actual limit; render factors are not measured nits or guaranteed physical brightness multipliers. Locally tested on an M1 Max MacBook Pro; no photometer measurements are claimed.

## Support the author

Luma is free. If it helps, send **any amount you feel like 🙂**. Donations are optional; there are no paid features.

**USDT · TRON network (TRC20)**

```text
TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf
```

<img src="docs/assets/donate-tron.png" width="180" alt="USDT TRC20 donation address QR code">

The QR contains only the address. Select **USDT on TRON (TRC20)** and check the address in your wallet. It is also available in **👉 About…**, with a copy button.

## Build from source

For developers: Xcode / Command Line Tools; no package dependencies.

```sh
git clone https://github.com/oleg-titov-ai/Luma.git
cd Luma
./scripts/build.sh
open Luma.app
```

The script produces Luma.app and Luma.zip, applies a local ad-hoc signature and verifies it. The app is not notarized by Apple. [GitHub builds](https://github.com/oleg-titov-ai/Luma/actions).

The engine presents a stretched, click-through 1×1-pixel HDR Metal surface using multiply compositing, refreshed at 2 fps after transitions. Quitting removes it. Login registration uses SMAppService.

[Testing](docs/TESTING.md) · [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [MIT license](LICENSE)

By [Oleg Titov](https://github.com/oleg-titov-ai). Thanks to [BrightIntosh](https://github.com/niklasr22/BrightIntosh) for documenting the EDR multiply-overlay approach. Luma is independent and is not affiliated with Vivid, BrightIntosh or Apple.
