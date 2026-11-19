import SwiftUI

/// Selectable app themes. `classic` preserves the original adaptive light/dark
/// look with the warm gold accent. `cellar` is a fixed dark, amber-accented
/// theme (dark slate surfaces) inspired by modern brewing dashboards.
enum AppThemeKind: String, CaseIterable, Identifiable {
    case classic
    case cellar

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classic: return NSLocalizedString("theme_classic", value: "Classic", comment: "")
        case .cellar:  return NSLocalizedString("theme_cellar", value: "Cellar", comment: "")
        }
    }

    var subtitle: String {
        switch self {
        case .classic:
            return NSLocalizedString("theme_classic_subtitle", value: "Bright & adaptive", comment: "")
        case .cellar:
            return NSLocalizedString("theme_cellar_subtitle", value: "Dark slate & amber", comment: "")
        }
    }

    var symbol: String {
        switch self {
        case .classic: return "sun.max.fill"
        case .cellar:  return "moon.stars.fill"
        }
    }
}

/// Holds the active theme selection and republishes changes so the whole view
/// tree re-reads `AppTheme` colors. Backed by `UserDefaults` for persistence.
final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    static let storageKey = "settings.themeKind"

    @Published var kind: AppThemeKind {
        didSet {
            guard oldValue != kind else { return }
            UserDefaults.standard.set(kind.rawValue, forKey: Self.storageKey)
            // Bars are configured through UIKit appearance proxies, so they
            // need an explicit refresh when the palette changes.
            AppAppearance.configure()
        }
    }

    private init() {
        let raw = UserDefaults.standard.string(forKey: Self.storageKey) ?? ""
        kind = AppThemeKind(rawValue: raw) ?? .classic
    }

    /// Force a color scheme for themes that are not adaptive.
    var preferredColorScheme: ColorScheme? {
        switch kind {
        case .classic: return nil
        case .cellar:  return .dark
        }
    }
}
