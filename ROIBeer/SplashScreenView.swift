import SwiftUI

struct SplashScreenView: View {
    @State private var go = false
    @State private var animate = false
    @State private var hasStartedTransition = false

    var body: some View {
        ZStack {
            if go {
                RootTabView()
            } else {
                AppBackground()
                    .ignoresSafeArea()
                VStack(spacing: 16) {
                    Text("🍺")
                        .font(.system(size: 64))
                        .scaleEffect(animate ? 1.0 : 0.9)
                        .opacity(animate ? 1.0 : 0.6)
                        .accessibilityHidden(true)

                    Text(NSLocalizedString("app_title", comment: ""))
                        .font(AppTheme.Fonts.display(32, weight: .bold))
                        .foregroundStyle(.primary)

                    Text(NSLocalizedString("app_tagline", comment: ""))
                        .font(AppTheme.Fonts.body(16, weight: .medium))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .transition(.opacity)
            }
        }
        .task {
            guard !hasStartedTransition else { return }
            hasStartedTransition = true
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                go = true
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
        .onChange(of: go) { _, isReady in
            if isReady {
                withAnimation(.none) {
                    animate = false
                }
            }
        }
    }
}
