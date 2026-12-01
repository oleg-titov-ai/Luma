# Testing

Local hardware: MacBook Pro with M1 Max, built-in EDR display. macOS version and current headroom can vary; the observations below are local, not a compatibility guarantee.

The 1.3 integration run produced 151 completed frames after 30 seconds, no reported GPU errors, zero overlay windows after disabling, and 26 completed frames after enabling again. It reported available EDR 5.3333 and rendering gain 4.2667 (80%). This is not a physical luminance measurement.

For development, `--verify /absolute/path/report.json` writes seven samples over 38 seconds, including overlay teardown and recreation. This option deliberately changes the running brightness state and is intended only for local checks. `--check` reports Metal, login-item registration and EDR availability.

Version 1.5.0: system-language resolution and explicit RU/EN/DE/ES selection were checked locally. The Russian About window was visually inspected: address and QR are fully visible and the copy button changes to its confirmation state. The bundled QR resource matches the address image used in the README.

The integration check now exercises the actual Turn off action (zero overlay windows, menu checkmark, process still running), followed by mode selection to restore the overlay.

Manual checks before a public release:

- Both menu modes select correctly and persist across a restart.
- About opens once and shows the bundle version and correct GitHub link.
- Launch-at-login can be changed; test a real logout/login separately.
- Quit removes the overlay. Sleep/wake and attaching displays recover correctly.
- Check fullscreen applications and HDR video on target hardware.
- Verify the final downloaded archive, not only a local build.

Automated GPU checks do not confirm perceived brightness, color accuracy, battery consumption or physical nits. GitHub CI cannot replace checks on an actual EDR screen.

## 1.6.0 compatibility checks

`./scripts/test.sh` covers SDR and invalid capabilities, a mixed SDR/EDR display set, and 90 potential/current headroom combinations. These are policy tests, not physical tests of 90 screens or all MacBook models.

`--simulate-sdr --verify /absolute/path/report.json` runs the actual menu and overlay lifecycle with capabilities overridden to SDR. It must show no overlay windows, disabled boost choices, no active mode checkmark and a checked Off item. Simulation is explicitly not an M1 Air hardware test.

The universal bundle contains arm64 and x86_64 slices. Intel execution, physical M1 Air behavior, display hotplug and a full model-by-model hardware matrix require those devices and have not been verified here.

Apple references: [M1 Air specifications](https://support.apple.com/en-ie/111883), [EDR capability detection](https://developer.apple.com/documentation/metal/determining-support-for-edr-values).
