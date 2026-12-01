[English](README.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md)

# Luma

**Больше света. Ничего лишнего.**

Небольшая нативная утилита для macOS: дополнительная яркость через доступный HDR/EDR-диапазон экрана.

![Luma](docs/assets/hero.png)

## Только нужное

- **Два режима:** «Умеренный» и «Максимум». Выбор запоминается.
- **Солнце в строке меню**, без значка в Dock и лишних окон.
- **Автозапуск** включается и выключается в меню.
- **Без аккаунтов, подписок, телеметрии и захвата экрана.**
- **«Выключить и выйти»** возвращает обычную яркость и закрывает приложение.
- **«О программе…»** — версия и ссылка на GitHub автора.

![Иллюстрация меню Luma](docs/assets/menu-overview.png)

*Это иллюстрация интерфейса, а не сравнение измеренной яркости.*

## Установка и ограничения

Соберите приложение командами ниже. Нужны macOS 13+, Apple Silicon, экран с EDR и инструменты Xcode / Command Line Tools. Приложение подписывается локально; нотариализации Apple нет. Готовая сборка доступна в [Releases](https://github.com/oleg-titov-ai/Luma/releases).

«Умеренный» использует усиление 1,6. «Максимум» использует 80% доступного сейчас потолка EDR — с учётом запрошенного снижения на 20%. Коэффициенты не равны измеренной яркости в нитах. Реальный предел устанавливает macOS; системная настройка яркости тоже влияет на результат.

Автозапуск регистрируется при первом запуске. Если macOS просит подтверждение, разрешите его в системных настройках. Перед удалением снимите «Запускать при входе». Выход из приложения сохраняет автозапуск и выбранный режим.

Протестировано локально на MacBook Pro с M1 Max и встроенным экраном. Физическая яркость не измерялась. Подробности реализации, сборки и проверки приведены ниже на английском.

## Поддержать Luma

Luma бесплатна. Если приложение оказалось полезным, можно закинуть **сколько не жалко 🙂**. Только по желанию: платных функций и обязательных платежей нет.

**USDT · сеть TRON (TRC20)**

```text
TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf
```

<img src="docs/assets/donate-tron.png" width="180" alt="QR-код TRON-адреса для донатов">

QR-код содержит только адрес. В кошельке выберите **USDT и сеть TRON (TRC20)**, затем проверьте адрес. Спасибо за поддержку!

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
