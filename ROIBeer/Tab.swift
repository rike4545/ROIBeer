import Foundation

enum Tab: Hashable {
    case calculator, saved

    var titleKey: String {
        switch self {
        case .calculator: return "title_calculator"
        case .saved: return "title_saved"
        }
    }

    var systemImage: String {
        switch self {
        case .calculator: return "function"
        case .saved: return "tray.full"
        }
    }
}
