[English](README.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md)

# Luma

**Mehr Licht. Weniger App.**

Eine kleine native macOS-Menüleisten-App für zusätzliche Helligkeit über den verfügbaren EDR-Spielraum des Displays.

![Luma](docs/assets/hero.png)

Bei geringem EDR-Spielraum fordert Maximum nie weniger Verstärkung als Moderat an.

## Herunterladen und installieren

Für die Nutzung sind **weder Terminal noch Xcode nötig**.

1. [Luma.zip herunterladen](https://github.com/oleg-titov-ai/Luma/releases/latest/download/Luma.zip).
2. Die ZIP-Datei per Doppelklick entpacken: **Luma.app** erscheint.
3. **Luma.app** in den Ordner **Programme** ziehen.
4. Luma aus Programme öffnen. Es gibt kein Hauptfenster und kein Dock-Symbol.
5. Das **Sonnensymbol rechts oben in der Menüleiste** anklicken.
6. **Moderat** oder **Maximum** wählen. Das Menü schließt sich, Luma läuft weiter.
7. **Ausschalten** stellt die normale Helligkeit wieder her; die App bleibt geöffnet. **Ausschalten und beenden** schließt sie vollständig.
8. **Bei Anmeldung starten** für den Autostart aktiviert lassen. Falls ein Menüpunkt zur Freigabe in den Einstellungen erscheint, diesen öffnen und bestätigen.

**Sprache:** Beim ersten Start gilt die Systemsprache. Unter **Sprache** stehen Deutsch, Englisch, Russisch, Spanisch und **Systemsprache** zur Wahl. Sprache, Modus und ausgeschalteter Zustand werden gespeichert.

**Update:** Luma über das Menü beenden, die neue ZIP laden, Luma.app in Programme ersetzen und erneut öffnen. Die Einstellungen bleiben erhalten.

**Deinstallation:** Autostart deaktivieren, Luma beenden und Luma.app in den Papierkorb verschieben.

![Illustration des Luma-Menüs](docs/assets/menu-overview.png)

*Menüillustration auf Englisch, kein gemessener Helligkeitsvergleich.*

## Funktionen und Voraussetzungen

- Moderat: feste lineare Verstärkung von 1,6.
- Maximum: 80% der aktuell verfügbaren EDR-Obergrenze, bewusst um 20% reduziert.
- Ausschalten ohne Beenden; Autostart und vier Sprachen.
- **👉 Über Luma…** mit Version, GitHub, Spendenadresse und QR-Code.
- Keine Konten, Abonnements, Telemetrie, Bildschirmaufnahme oder Paketabhängigkeiten in der App.

**macOS 13+, Intel oder Apple Silicon und ein EDR-fähiges Display.**

Das interne Display des MacBook Air M1 ist kein XDR-Display. Luma kann dessen Hardwaregrenze nicht überschreiten. Ohne EDR-Display sind die Verstärkungsmodi deaktiviert. Details stehen unter Display-Kompatibilität; externe Monitore werden einzeln geprüft. Der Name MacBook Pro allein garantiert keine EDR-Unterstützung. Auf reinen SDR-Displays entsteht kein zusätzlicher Spielraum. Die Systemhelligkeit beeinflusst das Ergebnis. macOS bestimmt die reale Grenze; Renderfaktoren sind keine gemessenen Nits. Lokal auf einem MacBook Pro mit M1 Max getestet, ohne photometrische Messungen.

## Den Autor unterstützen

Luma ist kostenlos. Freiwillige Spenden in beliebiger Höhe sind willkommen 🙂. Es gibt keine kostenpflichtigen Funktionen.

**USDT · TRON-Netzwerk (TRC20)**

```text
TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf
```

<img src="docs/assets/donate-tron.png" width="180" alt="QR-Code der TRC20-Spendenadresse">

Der QR-Code enthält nur die Adresse. **USDT im TRON-Netzwerk (TRC20)** wählen und die Adresse prüfen. Unter **👉 Über Luma…** lässt sie sich auch kopieren.

## Aus dem Quellcode bauen

Für Entwickler: Xcode / Command Line Tools, keine Paketabhängigkeiten.

```sh
git clone https://github.com/oleg-titov-ai/Luma.git
cd Luma
./scripts/build.sh
open Luma.app
```

Das Skript erstellt Luma.app und Luma.zip und prüft die lokale Ad-hoc-Signatur. Die App ist nicht von Apple notarisiert. [GitHub-Builds](https://github.com/oleg-titov-ai/Luma/actions).

[Tests](docs/TESTING.md) · [Änderungen](CHANGELOG.md) · [Mitwirken](CONTRIBUTING.md) · [MIT-Lizenz](LICENSE)

Von [Oleg Titov](https://github.com/oleg-titov-ai). Danke an [BrightIntosh](https://github.com/niklasr22/BrightIntosh) für die Dokumentation des EDR-Multiply-Overlay-Verfahrens. Luma ist unabhängig und nicht mit Vivid, BrightIntosh oder Apple verbunden.
