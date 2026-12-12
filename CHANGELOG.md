# Changelog

## 1.7.1

- Increase Maximum on displays with sufficient EDR headroom. Moderate and the transition behavior are unchanged.

## 1.7.0

- Recover missing login registration and refresh the approval status when the menu opens.
- Reduce settled rendering from 5 to 2 fps and collect frame statistics only during diagnostics.
- Add optional global shortcuts for Moderate (⌃⌥⌘1), Maximum (⌃⌥⌘2) and Turn off (⌃⌥⌘0).
- Check GitHub for stable releases on demand. Installation remains manual.

## 1.6.1

- Hold the boost multiplier steady while hardware brightness changes.
- Sample EDR once after activation instead of compensating at every frame.
- Reuse the HDR window for mode changes and smoothly transition its gain.

## 1.6.0

- Disable boost selection when no screen provides EDR headroom; no misleading active checkmark.
- Add localized Display compatibility diagnostics for each screen.
- Ensure Maximum is never dimmer than Moderate at limited headroom.
- Re-evaluate capability changes and mixed-display setups.
- Build a universal arm64/x86_64 app for macOS 13+.
- Add capability regression tests; hardware testing remains limited to the local M1 Max display.

## 1.5.0

- Add Turn off without exiting; remember the off state.
- Follow the system language by default; add English, Russian, German and Spanish selection.
- Add a pointing-hand About menu cue, donation address, QR and copy button.
- Add step-by-step installation, update and removal instructions.
- Localize Russian README artwork.

## 1.4.0

- Simplify the menu to Moderate and Maximum.
- Remove the separate brightness toggle and normal-status row.
- Start with the selected mode whenever the app launches.
- Add a compact About window with version and author GitHub link.
- Add the app icon, multilingual documentation and build workflow.

## 1.3

- Tune Maximum brightness to the available display headroom.

## 1.2

- Add a remembered Maximum mode.

## 1.1

- Keep the HDR surface active with a 5 fps rendering loop.

## 1.0

- Initial local menu bar utility with launch at login.
