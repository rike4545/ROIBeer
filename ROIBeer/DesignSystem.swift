import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// Centralized design system for colors, typography, and shared surfaces.
enum AppTheme {
    static let gold = Color(red: 232/255, green: 186/255, blue: 64/255)
    static let amber = Color(red: 246/255, green: 204/255, blue: 94/255)
    static let ink = Color(red: 21/255, green: 21/255, blue: 24/255)
    static let mist = Color(red: 243/255, green: 245/255, blue: 247/255)

    static var background: Color {
        #if canImport(UIKit)
        return Color(uiColor: .systemBackground)
        #else
        return Color.white
        #endif
    }

    static var surface: Color {
        #if canImport(UIKit)
        return Color(uiColor: .secondarySystemBackground)
        #else
        return Color.secondary.opacity(0.12)
        #endif
    }

    static var surfaceElevated: Color {
        #if canImport(UIKit)
        return Color(uiColor: .tertiarySystemBackground)
        #else
        return Color.secondary.opacity(0.16)
        #endif
    }

    static var fieldFill: Color {
        #if canImport(UIKit)
        return Color(uiColor: .tertiarySystemFill)
        #else
        return Color.primary.opacity(0.10)
        #endif
    }

    static var barBackground: Color {
        #if canImport(UIKit)
        return Color(uiColor: .secondarySystemBackground)
        #else
        return Color.secondary.opacity(0.14)
        #endif
    }

    static var outline: Color {
        #if canImport(UIKit)
        return Color(uiColor: .separator)
        #else
        return Color.black.opacity(0.08)
        #endif
    }

    static let heroGradient = LinearGradient(
        colors: [
            Color(red: 1.00, green: 0.97, blue: 0.86),
            Color(red: 0.99, green: 0.93, blue: 0.70),
            Color(red: 0.99, green: 0.90, blue: 0.56)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let glowGradient = RadialGradient(
        colors: [
            gold.opacity(0.45),
            gold.opacity(0.12),
            .clear
        ],
        center: .top,
        startRadius: 20,
        endRadius: 220
    )

    // Custom fonts scale with Dynamic Type when anchored to a text style.
    // `size` is the point size at the default text size for that style.
    enum Fonts {
        static func display(_ size: CGFloat,
                            weight: Font.Weight = .semibold,
                            relativeTo style: Font.TextStyle = .largeTitle) -> Font {
            Font.custom("Avenir Next", size: size, relativeTo: style).weight(weight)
        }

        static func title(_ size: CGFloat,
                          weight: Font.Weight = .semibold,
                          relativeTo style: Font.TextStyle = .title3) -> Font {
            Font.custom("Avenir Next", size: size, relativeTo: style).weight(weight)
        }

        static func body(_ size: CGFloat,
                         weight: Font.Weight = .regular,
                         relativeTo style: Font.TextStyle = .body) -> Font {
            Font.custom("Avenir Next", size: size, relativeTo: style).weight(weight)
        }
    }
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            AppTheme.heroGradient
                .opacity(0.30)
                .blur(radius: 24)
                .ignoresSafeArea()
            AppTheme.glowGradient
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
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(AppTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(
                            scheme == .dark ? Color.white.opacity(0.08)
                            : Color.black.opacity(0.06)
                        )
                )
                .shadow(color: .black.opacity(scheme == .dark ? 0.35 : 0.10),
                        radius: 18, x: 0, y: 10)
        )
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
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.surfaceElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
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
