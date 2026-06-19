import Foundation

class ThemeManager {
    static let shared = ThemeManager()
    private let key = "activeThemeId"

    var activeTheme: Theme {
        get {
            let id = UserDefaults.standard.string(forKey: key) ?? "light"
            return Theme.all.first { $0.id == id } ?? .light
        }
        set {
            UserDefaults.standard.set(newValue.id, forKey: key)
        }
    }
}
