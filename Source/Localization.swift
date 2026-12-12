import Foundation

enum AppLanguage: String, CaseIterable {
    case system, ru, en, de, es
    var name: String {
        switch self {
        case .system: return L.text("system")
        case .ru: return "Русский"
        case .en: return "English"
        case .de: return "Deutsch"
        case .es: return "Español"
        }
    }
}

enum L {
    static var selection: AppLanguage {
        AppLanguage(rawValue: UserDefaults.standard.string(forKey: "language") ?? "system") ?? .system
    }
    static var resolved: AppLanguage {
        if selection != .system { return selection }
        for preferred in Locale.preferredLanguages {
            let code = preferred.split(separator: "-").first.map(String.init) ?? "en"
            if let language = AppLanguage(rawValue: code), language != .system { return language }
        }
        return .en
    }
    static func text(_ key: String) -> String {
        let index: Int
        switch resolved {
        case .ru: index = 0
        case .de: index = 2
        case .es: index = 3
        default: index = 1
        }
        return values[key]?[index] ?? key
    }
    private static let values: [String: [String]] = [
        "shortcuts": ["Горячие клавиши", "Keyboard shortcuts", "Tastenkürzel", "Atajos de teclado"],
        "keyError": ["Клавиши заняты или недоступны", "Shortcuts in use or unavailable", "Tastenkürzel belegt oder nicht verfügbar", "Atajos ocupados o no disponibles"],
        "updates": ["Проверить обновления…", "Check for updates…", "Nach Updates suchen…", "Buscar actualizaciones…"],
        "checking": ["Проверяю обновления…", "Checking for updates…", "Suche nach Updates…", "Buscando actualizaciones…"],
        "available": ["Доступна новая версия Luma", "A new version of Luma is available", "Eine neue Luma-Version ist verfügbar", "Hay una nueva versión de Luma"],
        "current": ["Обновлений нет", "No updates available", "Keine Updates verfügbar", "No hay actualizaciones"],
        "updateError": ["Не удалось проверить обновления", "Could not check for updates", "Suche nach Updates fehlgeschlagen", "No se pudieron buscar actualizaciones"],
        "release": ["Открыть на GitHub", "Open on GitHub", "Auf GitHub öffnen", "Abrir en GitHub"],
        "close": ["Закрыть", "Close", "Schließen", "Cerrar"],
        "compatibility": ["Совместимость экранов…", "Display compatibility…", "Display-Kompatibilität…", "Compatibilidad de pantallas…"],
        "boostSupported": ["усиление EDR поддерживается", "EDR boost supported", "EDR-Verstärkung unterstützt", "amplificación EDR disponible"],
        "boostUnavailable": ["запаса EDR нет", "no EDR headroom", "kein EDR-Spielraum", "sin margen EDR"],
        "compatibilityHelp": ["Luma усиливает яркость только при наличии запаса EDR. Обычный SDR-дисплей (например, встроенный экран M1 Air) нельзя сделать ярче аппаратного предела. Подключённые экраны проверяются отдельно. Режимы отключены, если нет подходящего экрана.", "Luma boosts brightness only when the display provides EDR headroom. A standard SDR panel (such as the built-in M1 Air display) cannot exceed its hardware limit. Connected displays are checked individually. Modes are disabled when no eligible display is available.", "Luma benötigt EDR-Spielraum. Ein SDR-Panel wie das interne Display des M1 Air kann seine Hardwaregrenze nicht überschreiten. Angeschlossene Displays werden einzeln geprüft. Ohne geeignetes Display sind die Modi deaktiviert.", "Luma necesita margen EDR. Un panel SDR, como la pantalla integrada del M1 Air, no puede superar su límite físico. Cada pantalla conectada se comprueba por separado. Los modos se desactivan si no hay una pantalla compatible."],

        "moderate": ["Умеренный", "Moderate", "Moderat", "Moderado"],
        "maximum": ["Максимум", "Maximum", "Maximum", "Máximo"],
        "off": ["Выключить", "Turn off", "Ausschalten", "Apagar"],
        "login": ["Запускать при входе", "Launch at login", "Bei Anmeldung starten", "Abrir al iniciar sesión"],
        "approval": ["Разрешить автозапуск в настройках…", "Allow launch at login in Settings…", "Autostart in Einstellungen erlauben…", "Permitir inicio automático en Ajustes…"],
        "language": ["Язык", "Language", "Sprache", "Idioma"],
        "system": ["Язык системы", "System language", "Systemsprache", "Idioma del sistema"],
        "about": ["О программе…", "About…", "Über Luma…", "Acerca de…"],
        "aboutTitle": ["О программе Luma", "About Luma", "Über Luma", "Acerca de Luma"],
        "version": ["Версия", "Version", "Version", "Versión"],
        "subtitle": ["Больше света. Ничего лишнего.", "More light. Less app.", "Mehr Licht. Weniger App.", "Más luz. Menos aplicación."],
        "donate": ["Нравится Luma? Поддержи автора —\nзакинь сколько не жалко 🙂", "Enjoying Luma? Support the author —\nany amount is welcome 🙂", "Gefällt dir Luma? Unterstütze den Autor —\njeder freiwillige Betrag hilft 🙂", "¿Te gusta Luma? Apoya al autor —\ncualquier aportación es bienvenida 🙂"],
        "copy": ["Скопировать адрес", "Copy address", "Adresse kopieren", "Copiar dirección"],
        "copied": ["Адрес скопирован", "Address copied", "Adresse kopiert", "Dirección copiada"],
        "network": ["USDT · сеть TRON (TRC20)", "USDT · TRON network (TRC20)", "USDT · TRON-Netzwerk (TRC20)", "USDT · red TRON (TRC20)"],
        "quit": ["Выключить и выйти", "Turn off and quit", "Ausschalten und beenden", "Apagar y salir"],
        "noDisplay": ["Дополнительная яркость недоступна на этом экране", "Extra brightness is unavailable on this display", "Zusätzliche Helligkeit auf diesem Display nicht verfügbar", "Brillo adicional no disponible en esta pantalla"],
        "metal": ["Metal недоступен", "Metal unavailable", "Metal nicht verfügbar", "Metal no disponible"],
        "loginError": ["Не удалось изменить автозапуск", "Could not change launch at login", "Autostart konnte nicht geändert werden", "No se pudo cambiar el inicio automático"],
        "author": ["Олег Титов · GitHub ↗", "Oleg Titov · GitHub ↗", "Oleg Titov · GitHub ↗", "Oleg Titov · GitHub ↗"],
        "credit": ["© 2026 Олег Титов · Открытый код", "© 2026 Oleg Titov · Open source", "© 2026 Oleg Titov · Open Source", "© 2026 Oleg Titov · Código abierto"],
    ]
}
