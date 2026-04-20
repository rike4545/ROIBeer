import SwiftUI
import Foundation

// Simple glassy card wrapper for grouped sections.
struct LabeledCard<Content: View>: View {
    let titleKey: String
    @ViewBuilder var content: Content

    init(_ titleKey: String, @ViewBuilder content: () -> Content) {
        self.titleKey = titleKey
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(NSLocalizedString(titleKey, comment: ""))
                    .font(.headline)
                Spacer()
            }
            .padding(.bottom, 2)
            content
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.white.opacity(0.2))
        )
    }
}

// A friendlier numeric row with label, stepper-like +/- buttons, and a number field.
struct NumericFieldRow: View {
    enum Kind { case currency, percent, number }
    let titleKey: String
    @Binding var value: Double
    var kind: Kind = .number
    var step: Double = 1
    var range: ClosedRange<Double>? = nil
    var accessibilityID: String? = nil

    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(NSLocalizedString(titleKey, comment: ""))
                .font(.body)

            Spacer()

            HStack(spacing: 0) {
                Button { decrement() } label: {
                    Image(systemName: "minus.circle.fill")
                        .imageScale(.large)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 8)
                .foregroundStyle(AppTheme.gold)
                .accessibilityLabel(Text("Decrease"))

                field

                Button { increment() } label: {
                    Image(systemName: "plus.circle.fill")
                        .imageScale(.large)
                }
                .buttonStyle(.plain)
                .padding(.leading, 8)
                .foregroundStyle(AppTheme.gold)
                .accessibilityLabel(Text("Increase"))
            }
        }
        .font(.callout)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(NSLocalizedString("button_done", comment: "")) { focused = false }
            }
        }
    }

    private var numberFormatter: NumberFormatter {
        let nf = NumberFormatter()
        nf.locale = .current
        nf.minimumFractionDigits = 0
        nf.maximumFractionDigits = 2
        switch kind {
        case .currency:
            nf.numberStyle = .currency
            nf.currencyCode = SettingsStore.currencyCode
        case .percent:
            // Use plain decimal; entering "15" means 15% (not 0.15)
            nf.numberStyle = .decimal
        case .number:
            nf.numberStyle = .decimal
        }
        return nf
    }

    @ViewBuilder
    private var field: some View {
        let textField = TextField("0", value: $value, formatter: numberFormatter)
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .frame(minWidth: 72, alignment: .trailing)
            .focused($focused)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(AppTheme.fieldFill)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

        if let accessibilityID {
            textField.accessibilityIdentifier(accessibilityID)
        } else {
            textField
        }
    }

    private func increment() {
        var new = value + step
        if let r = range { new = min(new, r.upperBound) }
        value = new
    }

    private func decrement() {
        var new = value - step
        if let r = range { new = max(new, r.lowerBound) }
        value = max(new, 0)
    }
}
