import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// Centralized design system for colors, typography, and shared surfaces.
// Colors are computed from the active `ThemeManager.shared.kind` so switching
// themes re-tints the whole app once an ancestor view re-renders.
enum AppTheme {
    private static var kind: AppThemeKind { ThemeManager.shared.kind }

    // Accent — warm gold in Classic, brighter amber in Cellar.
    static var gold: Color {
        switch kind {
        case .classic: return Color(red: 232/255, green: 186/255, blue: 64/255)
        case .cellar:  return Color(red: 255/255, green: 191/255, blue: 0/255)
        }
    }

    static var amber: Color {
        switch kind {
        case .classic: return Color(red: 246/255, green: 204/255, blue: 94/255)
        case .cellar:  return Color(red: 255/255, green: 209/255, blue: 74/255)
        }
    }

    /// Secondary "hop" green accent used for visual variety alongside the gold.
    static var hop: Color {
        switch kind {
        case .classic: return Color(red: 120/255, green: 160/255, blue: 74/255)
        case .cellar:  return Color(red: 133/255, green: 187/255, blue: 89/255)
        }
    }

    // Dark ink reads well on top of both accent tints.
    static let ink = Color(red: 21/255, green: 21/255, blue: 24/255)
    static let mist = Color(red: 243/255, green: 245/255, blue: 247/255)

    static var background: Color {
        switch kind {
        case .classic:
            #if canImport(UIKit)
            return Color(uiColor: .systemBackground)
            #else
            return Color.white
            #endif
        case .cellar:
            return Color(red: 13/255, green: 14/255, blue: 18/255)
        }
    }

    static var surface: Color {
        switch kind {
        case .classic:
            #if canImport(UIKit)
            return Color(uiColor: .secondarySystemBackground)
            #else
            return Color.secondary.opacity(0.12)
            #endif
        case .cellar:
            return Color(red: 30/255, green: 32/255, blue: 40/255)
        }
    }

    static var surfaceElevated: Color {
        switch kind {
        case .classic:
            #if canImport(UIKit)
            return Color(uiColor: .tertiarySystemBackground)
            #else
            return Color.secondary.opacity(0.16)
            #endif
        case .cellar:
            return Color(red: 48/255, green: 50/255, blue: 61/255)
        }
    }

    static var fieldFill: Color {
        switch kind {
        case .classic:
            #if canImport(UIKit)
            return Color(uiColor: .tertiarySystemFill)
            #else
            return Color.primary.opacity(0.10)
            #endif
        case .cellar:
            return Color.white.opacity(0.07)
        }
    }

    static var barBackground: Color {
        switch kind {
        case .classic:
            #if canImport(UIKit)
            return Color(uiColor: .secondarySystemBackground)
            #else
            return Color.secondary.opacity(0.14)
            #endif
        case .cellar:
            return Color(red: 17/255, green: 18/255, blue: 24/255)
        }
    }

    static var outline: Color {
        switch kind {
        case .classic:
            #if canImport(UIKit)
            return Color(uiColor: .separator)
            #else
            return Color.black.opacity(0.08)
            #endif
        case .cellar:
            return Color.white.opacity(0.10)
        }
    }

    static var heroGradient: LinearGradient {
        switch kind {
        case .classic:
            return LinearGradient(
                colors: [
                    Color(red: 1.00, green: 0.97, blue: 0.86),
                    Color(red: 0.99, green: 0.93, blue: 0.70),
                    Color(red: 0.99, green: 0.90, blue: 0.56)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .cellar:
            return LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.13, blue: 0.05),
                    Color(red: 0.11, green: 0.10, blue: 0.06),
                    Color(red: 0.05, green: 0.05, blue: 0.07)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    static var glowGradient: RadialGradient {
        RadialGradient(
            colors: [
                gold.opacity(0.45),
                gold.opacity(0.12),
                .clear
            ],
            center: .top,
            startRadius: 20,
            endRadius: 220
        )
    }

    enum Fonts {
        static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
            Font.custom("Avenir Next", size: size).weight(weight)
        }

        static func title(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
            Font.custom("Avenir Next", size: size).weight(weight)
        }

        static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            Font.custom("Avenir Next", size: size).weight(weight)
        }
    }
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            AppTheme.heroGradient
                .opacity(0.18)
                .blur(radius: 18)
                .ignoresSafeArea()
            AppTheme.glowGradient
                .opacity(0.45)
                .blendMode(.plusLighter)
                .ignoresSafeArea()
        }
    }
}

struct AppCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String?
    @ViewBuilder var content: Content

    init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let title {
                Text(title)
                    .font(AppTheme.Fonts.title(18, weight: .semibold))
                    .foregroundStyle(.primary)
                    .accessibilityAddTraits(.isHeader)
            }
            content
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(
                            scheme == .dark ? Color.white.opacity(0.08)
                            : Color.black.opacity(0.06)
                        )
                )
                .shadow(color: .black.opacity(scheme == .dark ? 0.35 : 0.10),
                        radius: 12, x: 0, y: 6)
        )
    }
}

struct AppIconBadge: View {
    let systemName: String
    var color: Color = AppTheme.gold
    var size: CGFloat = 42

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.42, weight: .bold))
            .foregroundStyle(color == AppTheme.gold ? AppTheme.ink : color)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(color.opacity(color == AppTheme.gold ? 0.95 : 0.15))
                    .overlay(
                        Circle()
                            .strokeBorder(.white.opacity(0.24), lineWidth: 1)
                    )
            )
    }
}

struct AppProgressMeter: View {
    let title: String
    let valueText: String
    let progress: Double
    var tint: Color = AppTheme.gold

    private var clampedProgress: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 12)
                Text(valueText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.fieldFill)

                    Capsule()
                        .fill(tint)
                        .frame(width: max(proxy.size.width * clampedProgress, clampedProgress > 0 ? 8 : 0))
                }
            }
            .frame(height: 8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(title))
            .accessibilityValue(Text(valueText))
        }
    }
}

struct MetricPill: View {
    let title: String
    let value: String
    var accent: Color = AppTheme.gold

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(AppTheme.Fonts.body(12, weight: .semibold))
                .foregroundStyle(.secondary)

            Text(value)
                .font(AppTheme.Fonts.title(18, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppTheme.surfaceElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(accent.opacity(0.25))
                )
        )
    }
}

func appHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
    #if canImport(UIKit)
    UIImpactFeedbackGenerator(style: style).impactOccurred()
    #endif
}
