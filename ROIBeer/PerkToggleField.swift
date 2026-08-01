import SwiftUI

struct PerkToggleField: View {
    let title: String
    @Binding var isOn: Bool
    var caption: String? = nil

    init(titleKey: String, isOn: Binding<Bool>, captionKey: String? = nil) {
        self.title = NSLocalizedString(titleKey, comment: "")
        self._isOn = isOn
        self.caption = captionKey.map { NSLocalizedString($0, comment: "") }
    }

    init(title: String, isOn: Binding<Bool>, caption: String? = nil) {
        self.title = title
        self._isOn = isOn
        self.caption = caption
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(title, isOn: $isOn)
                .toggleStyle(.switch)
                .tint(AppTheme.gold)
            if let caption {
                Text(caption)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

extension PerkToggleField {
    /// The per-visit discount perk, labeled with the currency-scaled amount
    /// (e.g. "$1 off per visit", "¥100 off per visit").
    static func visitDiscount(isOn: Binding<Bool>) -> PerkToggleField {
        PerkToggleField(
            title: String(
                format: NSLocalizedString("perk_visit_discount_fmt", comment: "%@ off per visit"),
                SettingsStore.PricePresets.visitDiscountText()
            ),
            isOn: isOn,
            caption: NSLocalizedString("perk_one_off_caption", comment: "")
        )
    }
}
