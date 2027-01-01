import SwiftUI
import GoogleMobileAds
import UIKit

enum AdMobConfig {
    static let appID = "ca-app-pub-9917450718827221~5254033234"
    static let productionBannerAdUnitID = "ca-app-pub-9917450718827221/7584683105"
    // Google's official fixed-size test banner unit, for safe testing in debug builds.
    static let testBannerAdUnitID = "ca-app-pub-3940256099942544/2934735716"

    static var bannerAdUnitID: String {
#if DEBUG
        return testBannerAdUnitID
#else
        return productionBannerAdUnitID
#endif
    }

    static var isUsingTestAds: Bool {
#if DEBUG
        return true
#else
        return false
#endif
    }

    static func configureRequestSettings() {
#if DEBUG
        let config = MobileAds.shared.requestConfiguration
        config.testDeviceIdentifiers = AdMobTesting.testDeviceIdentifiers
        print("AdMob DEBUG test devices: \(config.testDeviceIdentifiers ?? [])")
#endif
    }

    static func validateConfiguration() {
        let configuredAppID = Bundle.main.object(forInfoDictionaryKey: "GADApplicationIdentifier") as? String
        guard configuredAppID == appID else {
            assertionFailure("GADApplicationIdentifier mismatch. Info.plist=\(configuredAppID ?? "nil"), code=\(appID)")
            return
        }
#if DEBUG
        print("AdMob app config OK. App ID: \(appID), banner unit: \(bannerAdUnitID), test ads: \(isUsingTestAds)")
#endif
    }
}

enum AdMobTesting {
#if DEBUG
    static let adsEnabledKey = "ads.debug.enabled"
    static let showPlaceholderKey = "ads.debug.showPlaceholder"
    static let testDeviceIDsKey = "ads.debug.testDeviceIDs"

    static var testDeviceIdentifiers: [String] {
        let defaultsValue = UserDefaults.standard.string(forKey: testDeviceIDsKey) ?? ""
        let envValue = ProcessInfo.processInfo.environment["ADMOB_TEST_DEVICE_IDS"] ?? ""
        let source = [defaultsValue, envValue]
            .joined(separator: ",")
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var ids = Array(Set(source))
        if !ids.contains("SIMULATOR") {
            ids.insert("SIMULATOR", at: 0)
        }
        return ids
    }
#endif
}

enum AdMobVisibility {
    /// Ads show only after consent allows them, and never after Remove Ads.
    @MainActor
    static var adsEnabled: Bool {
        guard AdConsentGate.shared.canRequestAds, !RemoveAdsStore.shared.isAdFree else {
            return false
        }
#if DEBUG
        return UserDefaults.standard.object(forKey: AdMobTesting.adsEnabledKey) as? Bool ?? true
#else
        return true
#endif
    }

    static var showPlaceholder: Bool {
#if DEBUG
        return UserDefaults.standard.object(forKey: AdMobTesting.showPlaceholderKey) as? Bool ?? true
#else
        return false
#endif
    }
}

struct AdMobBannerPlacementModifier: ViewModifier {
    @State private var isBannerVisible = false

    @ViewBuilder
    func body(content: Content) -> some View {
        if adsEnabled {
            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    bannerInsetContent
                }
                .overlay(alignment: .bottom) {
                    if showPlaceholder && !isBannerVisible {
                        AdMobNoFillPlaceholder()
                            .padding(.horizontal, 10)
                            .padding(.bottom, 8)
                            .allowsHitTesting(false)
                    }
                }
        } else {
            content
        }
    }

    private var bannerInsetContent: some View {
        VStack(spacing: 0) {
            if isBannerVisible {
                Divider()
                Text("Advertisement")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 4)
            }
            FixedBannerView(
                adUnitID: AdMobConfig.bannerAdUnitID,
                onAdLoaded: {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isBannerVisible = true
                    }
                },
                onAdFailed: {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isBannerVisible = false
                    }
                }
            )
            .frame(width: FixedBannerView.width, height: isBannerVisible ? FixedBannerView.height : 0.1)
            .frame(maxWidth: .infinity)
            .opacity(isBannerVisible ? 1 : 0.01)
        }
        .background {
            if isBannerVisible {
                Rectangle().fill(.ultraThinMaterial)
            }
        }
    }

    private var adsEnabled: Bool {
        AdMobVisibility.adsEnabled
    }

    private var showPlaceholder: Bool {
        AdMobVisibility.showPlaceholder
    }
}

extension View {
    func adMobBannerPlacement() -> some View {
        modifier(AdMobBannerPlacementModifier())
    }
}

struct InlineAdMobBanner: View {
    @State private var isBannerVisible = false

    var body: some View {
        if adsEnabled {
            ZStack {
                FixedBannerView(
                    adUnitID: AdMobConfig.bannerAdUnitID,
                    onAdLoaded: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            isBannerVisible = true
                        }
                    },
                    onAdFailed: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            isBannerVisible = false
                        }
                    }
                )
                .frame(width: FixedBannerView.width, height: isBannerVisible ? FixedBannerView.height : 0.1)
                .frame(maxWidth: .infinity)
                .opacity(isBannerVisible ? 1 : 0.01)

                if showPlaceholder && !isBannerVisible {
                    AdMobNoFillPlaceholder()
                }
            }
            .frame(height: isBannerVisible ? FixedBannerView.height : (showPlaceholder ? 34 : 0.1))
        }
    }

    private var adsEnabled: Bool {
        AdMobVisibility.adsEnabled
    }

    private var showPlaceholder: Bool {
        AdMobVisibility.showPlaceholder
    }
}

enum AdMobDebugTools {
    static func openAdInspector() {
#if DEBUG
        guard let presenter = UIApplication.shared.topMostViewController else { return }
        MobileAds.shared.presentAdInspector(from: presenter) { error in
            if let error {
                print("Ad Inspector failed: \(error.localizedDescription)")
            } else {
                print("Ad Inspector closed successfully.")
            }
        }
#endif
    }
}

/// The app's only ad size: Google's fixed 320x50 banner.
private struct FixedBannerView: UIViewRepresentable {
    static let width: CGFloat = 320
    static let height: CGFloat = 50

    let adUnitID: String
    let onAdLoaded: () -> Void
    let onAdFailed: () -> Void

    func makeUIView(context: Context) -> BannerView {
        let bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = adUnitID
        bannerView.delegate = context.coordinator
        context.coordinator.onAdLoaded = onAdLoaded
        context.coordinator.onAdFailed = onAdFailed
        return bannerView
    }

    func updateUIView(_ uiView: BannerView, context: Context) {
        let rootViewController = uiView.nearestViewController() ?? UIApplication.shared.topMostViewController
        context.coordinator.onAdLoaded = onAdLoaded
        context.coordinator.onAdFailed = onAdFailed
        context.coordinator.loadAdIfNeeded(
            in: uiView,
            adUnitID: adUnitID,
            rootViewController: rootViewController
        )
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: BannerView, context: Context) -> CGSize? {
        CGSize(width: Self.width, height: Self.height)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        var onAdLoaded: (() -> Void)?
        var onAdFailed: (() -> Void)?
        private var lastAdUnitID: String = ""
        private var lastRootViewControllerID: ObjectIdentifier?
        /// True once an ad has shown; the SDK then refreshes the banner by itself.
        private var hasLoadedAd = false
        private var failedAttempts = 0
        private var pendingRetry: DispatchWorkItem?

        /// Seconds to wait before asking again after consecutive failures:
        /// 20, 40, 80, 160, then every 5 minutes while the banner is on screen.
        static func retryDelay(afterFailures failures: Int) -> Double {
            guard failures <= 4 else { return 300 }
            return 20 * Double(1 << max(0, failures - 1))
        }

        deinit {
            pendingRetry?.cancel()
        }

        /// Requests an ad once per ad unit and root view controller. After a
        /// failed first load it asks again with a backoff, because a banner that
        /// never showed an ad is not refreshed by the SDK.
        func loadAdIfNeeded(
            in bannerView: BannerView,
            adUnitID: String,
            rootViewController: UIViewController?
        ) {
            guard let rootViewController else { return }

            let rootID = ObjectIdentifier(rootViewController)
            guard adUnitID != lastAdUnitID || rootID != lastRootViewControllerID else { return }

            lastAdUnitID = adUnitID
            lastRootViewControllerID = rootID
            pendingRetry?.cancel()
            failedAttempts = 0
            hasLoadedAd = false
            bannerView.adUnitID = adUnitID
            bannerView.rootViewController = rootViewController
            bannerView.adSize = AdSizeBanner
            bannerView.load(Request())
        }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            hasLoadedAd = true
            failedAttempts = 0
            pendingRetry?.cancel()
            onAdLoaded?()
#if DEBUG
            print("AdMob banner loaded (\(bannerView.bounds.width)x\(bannerView.bounds.height))")
#endif
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
#if DEBUG
            print("AdMob banner failed to load: \(error.localizedDescription)")
#endif
            // A failed auto-refresh keeps the current ad on screen, and the SDK
            // tries again by itself.
            guard !hasLoadedAd else { return }

            onAdFailed?()
            failedAttempts += 1
            scheduleRetry(of: bannerView, after: Self.retryDelay(afterFailures: failedAttempts))
        }

        /// Asks for another ad after the delay. While the banner is off screen
        /// it waits another round instead of spending a request.
        private func scheduleRetry(of bannerView: BannerView, after delay: Double) {
            pendingRetry?.cancel()
            let retry = DispatchWorkItem { [weak self, weak bannerView] in
                guard let self, let bannerView else { return }
                if bannerView.window == nil {
                    scheduleRetry(of: bannerView, after: delay)
                } else {
                    bannerView.load(Request())
                }
            }
            pendingRetry = retry
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: retry)
        }
    }
}

private struct AdMobNoFillPlaceholder: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "antenna.radiowaves.left.and.right.slash")
                .font(.caption2)
            Text("AdMob test: no fill")
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.secondary.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color.secondary.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                )
        )
            }
}

extension UIApplication {
    var topMostViewController: UIViewController? {
        let scene = connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        let root = scene?.windows.first(where: \.isKeyWindow)?.rootViewController
        return root?.topMostViewController()
    }
}

private extension UIViewController {
    func topMostViewController() -> UIViewController {
        if let presentedViewController {
            return presentedViewController.topMostViewController()
        }
        if let navigationController = self as? UINavigationController,
           let visibleViewController = navigationController.visibleViewController {
            return visibleViewController.topMostViewController()
        }
        if let tabBarController = self as? UITabBarController,
           let selectedViewController = tabBarController.selectedViewController {
            return selectedViewController.topMostViewController()
        }
        return self
    }
}

private extension UIView {
    func nearestViewController() -> UIViewController? {
        sequence(first: next, next: { $0?.next })
            .first { $0 is UIViewController } as? UIViewController
    }
}
