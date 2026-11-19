//
//  SMTheme.swift
//  Mug Club ROI
//
//  Shared theme + UI helpers (with unlabeled inits and optional `height:` on ChipRow)
//

import SwiftUI
import Foundation

// MARK: - Theme

enum SMTheme {
    // Computed so they follow the active theme (a `static let` would capture the
    // palette once, at first access, and never update when the theme switches).
    static var gold: Color      { AppTheme.gold }
    static var porcelain: Color { AppTheme.mist }
    static var chipBG: Color    { AppTheme.surfaceElevated }
}

// MARK: - Glass Card

struct GlassCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(title)
                .font(.title3.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(20)
        .background(
            LinearGradient(colors: [AppTheme.background, SMTheme.porcelain], startPoint: .top, endPoint: .bottom)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.10), radius: 24, x: 0, y: 12)
                .shadow(color: .black.opacity(0.05), radius: 48, x: 0, y: 24)
        )
    }
}

// MARK: - Icon Pills (unlabeled initializers)

struct IconPillButton: View {
    let text: String
    let action: () -> Void

    /// Unlabeled initializer so you can call `IconPillButton("–") { ... }`
    init(_ text: String, action: @escaping () -> Void) {
        self.text = text
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 18, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(AppTheme.surfaceElevated)
                .foregroundStyle(.primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityLabel(Text(text == "+" ? "Increase" : "Decrease"))
        .hoverEffect(.highlight)
    }
}

struct PillIcon: View {
    let symbol: String
    let action: () -> Void

    /// Unlabeled initializer so you can call `PillIcon("+") { ... }`
    init(_ symbol: String, action: @escaping () -> Void) {
        self.symbol = symbol
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(symbol)
                .font(.system(size: 18, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(AppTheme.surfaceElevated)
                .foregroundStyle(.primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityLabel(Text(symbol == "+" ? "Increase" : "Decrease"))
        .hoverEffect(.highlight)
    }
}

// MARK: - Chips

enum ChipStyle { case currency, percent, number }

struct ChipRow: View {
    let values: [Double]
    let style: ChipStyle
    /// Optional height parameter supported
    var height: CGFloat = 44
    let onPick: (Double) -> Void

    var body: some View {
        HStack(spacing: 10) {
            ForEach(values, id: \.self) { v in
                Button {
                    onPick(v); impact()
                } label: {
                    Text(label(for: v))
                        .font(.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 14)
                        // FIX: use `minHeight:` (or chain `.frame(height:)`) instead of `height:`
                        .frame(minWidth: 72, minHeight: height)
                        .background(SMTheme.chipBG)
                        .foregroundStyle(.primary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(accessibleLabel(for: v)))
            }
            Spacer(minLength: 0)
        }
    }

    private func label(for v: Double) -> String {
        switch style {
        case .currency:
            let code = SettingsStore.currencyCode
            // No cents for presets to avoid wrapping
            return v.formatted(.currency(code: code).precision(.fractionLength(0)))
        case .percent:
            return "\(Int(v.rounded()))%"
        case .number:
            return String(Int(v))
        }
    }

    private func accessibleLabel(for v: Double) -> String {
        switch style {
        case .currency: return "Set to \(label(for: v))"
        case .percent:  return "Set to \(label(for: v)) percent"
        case .number:   return "Set to \(label(for: v))"
        }
    }

    private func impact() {
        appHaptic(.light)
    }
}
