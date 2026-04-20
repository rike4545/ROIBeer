import SwiftUI

struct PerkToggleField: View {
    let titleKey: String
    @Binding var isOn: Bool
    var captionKey: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(NSLocalizedString(titleKey, comment: ""), isOn: $isOn)
                .toggleStyle(.switch)
                .tint(AppTheme.gold)
            if let captionKey {
                Text(NSLocalizedString(captionKey, comment: ""))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
