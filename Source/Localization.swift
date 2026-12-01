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
        "noDisplay": ["Нет экрана с поддержкой HDR/EDR", "No HDR/EDR-capable display", "Kein HDR/EDR-fähiges Display", "No hay pantalla compatible con HDR/EDR"],
        "metal": ["Metal недоступен", "Metal unavailable", "Metal nicht verfügbar", "Metal no disponible"],
        "loginError": ["Не удалось изменить автозапуск", "Could not change launch at login", "Autostart konnte nicht geändert werden", "No se pudo cambiar el inicio automático"],
        "author": ["Олег Титов · GitHub ↗", "Oleg Titov · GitHub ↗", "Oleg Titov · GitHub ↗", "Oleg Titov · GitHub ↗"],
        "credit": ["© 2026 Олег Титов · Открытый код", "© 2026 Oleg Titov · Open source", "© 2026 Oleg Titov · Open Source", "© 2026 Oleg Titov · Código abierto"],
    ]
}
