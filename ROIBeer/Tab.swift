import Foundation

enum Tab: Hashable {
    case calculator, saved, tools

    var titleKey: String {
        switch self {
        case .calculator: return "title_calculator"
        case .saved: return "title_saved"
        case .tools: return "title_tools"
        }
    }

    /// English fallback used with `NSLocalizedString(value:)` so the label never
    /// shows a raw key in locales that have not been translated yet.
    var titleFallback: String {
        switch self {
        case .calculator: return "Calculator"
        case .saved: return "Saved"
        case .tools: return "Advanced"
        }
    }

    var systemImage: String {
        switch self {
        case .calculator: return "function"
        case .saved: return "tray.full"
        case .tools: return "wrench.and.screwdriver.fill"
        }
    }
}
