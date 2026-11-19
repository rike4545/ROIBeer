import SwiftUI
import GoogleMobileAds
import UIKit

enum AdMobConfig {
    static let appID = "ca-app-pub-9917450718827221~5254033234"
    static let productionBannerAdUnitID = "ca-app-pub-9917450718827221/7584683105"
    static let productionNativeAdUnitID = "ca-app-pub-9917450718827221/7121109321"
    // Official Google test units are used in Debug to prevent invalid production traffic.
    static let testBannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    static let testNativeAdUnitID = "ca-app-pub-3940256099942544/3986624511"

    static var bannerAdUnitID: String {
#if DEBUG
        return testBannerAdUnitID
#else
        return productionBannerAdUnitID
#endif
    }

    static var nativeAdUnitID: String {
#if DEBUG
        return testNativeAdUnitID
#else
        return productionNativeAdUnitID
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
    static var adsEnabled: Bool {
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
    @EnvironmentObject private var consentManager: AdMobConsentManager
    @State private var bannerHeight: CGFloat = 0
    @State private var isBannerVisible = false

    @ViewBuilder
    func body(content: Content) -> some View {
        if adsEnabled && consentManager.canLoadAds {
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
        GeometryReader { proxy in
            VStack(spacing: 0) {
                if isBannerVisible {
                    Divider()
                }
                AdaptiveBannerView(
                    adUnitID: AdMobConfig.bannerAdUnitID,
                    availableWidth: proxy.size.width,
                    onAdLoaded: { height in
                        withAnimation(.easeOut(duration: 0.2)) {
                            bannerHeight = height
                            isBannerVisible = true
                        }
                    },
                    onAdFailed: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            isBannerVisible = false
                            bannerHeight = 0
                        }
                    }
                )
                .frame(height: isBannerVisible ? max(bannerHeight, 0) : 0.1)
                .frame(maxWidth: .infinity)
                .opacity(isBannerVisible ? 1 : 0.01)
            }
            .background {
                if isBannerVisible {
                    Rectangle().fill(.ultraThinMaterial)
                }
            }
        }
        .frame(height: isBannerVisible ? max(bannerHeight + 1, 0) : 0.1)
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
    @EnvironmentObject private var consentManager: AdMobConsentManager
    @State private var bannerHeight: CGFloat = 0
    @State private var isBannerVisible = false

    var body: some View {
        if adsEnabled && consentManager.canLoadAds {
            GeometryReader { proxy in
                ZStack {
                    AdaptiveBannerView(
                        adUnitID: AdMobConfig.bannerAdUnitID,
                        availableWidth: proxy.size.width,
                        onAdLoaded: { height in
                            withAnimation(.easeOut(duration: 0.2)) {
                                bannerHeight = height
                                isBannerVisible = true
                            }
                        },
                        onAdFailed: {
                            withAnimation(.easeOut(duration: 0.2)) {
                                isBannerVisible = false
                                bannerHeight = 0
                            }
                        }
                    )
                    .frame(height: isBannerVisible ? max(bannerHeight, 0) : 0.1)
                    .opacity(isBannerVisible ? 1 : 0.01)

                    if showPlaceholder && !isBannerVisible {
                        AdMobNoFillPlaceholder().allowsHitTesting(false)
                            .allowsHitTesting(false)
                    }
                }
            }
            .frame(height: isBannerVisible ? max(bannerHeight, 0) : (showPlaceholder ? 34 : 0.1))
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

private struct AdaptiveBannerView: UIViewRepresentable {
    let adUnitID: String
    let availableWidth: CGFloat
    let onAdLoaded: (CGFloat) -> Void
    let onAdFailed: () -> Void

    func makeUIView(context: Context) -> BannerView {
        let bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = adUnitID
        bannerView.delegate = context.coordinator
        context.coordinator.onAdLoaded = onAdLoaded
        context.coordinator.onAdFailed = onAdFailed
        context.coordinator.loadAdIfNeeded(
            in: bannerView,
            width: availableWidth,
            adUnitID: adUnitID,
            rootViewController: nil
        )
        return bannerView
    }

    func updateUIView(_ uiView: BannerView, context: Context) {
        let rootViewController = uiView.nearestViewController()
            ?? uiView.window?.rootViewController?.topMostViewController()
            ?? UIApplication.shared.topMostViewController
        context.coordinator.onAdLoaded = onAdLoaded
        context.coordinator.onAdFailed = onAdFailed
        context.coordinator.loadAdIfNeeded(
            in: uiView,
            width: availableWidth,
            adUnitID: adUnitID,
            rootViewController: rootViewController
        )
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        var onAdLoaded: ((CGFloat) -> Void)?
        var onAdFailed: (() -> Void)?
        private var lastRequestedWidth: CGFloat = 0
        private var lastAdUnitID: String = ""
        private var lastRootViewControllerID: ObjectIdentifier?

        func loadAdIfNeeded(
            in bannerView: BannerView,
            width: CGFloat,
            adUnitID: String,
            rootViewController: UIViewController?
        ) {
            guard let rootViewController else { return }

            let targetWidth = max(width, 1)
            let widthChanged = abs(targetWidth - lastRequestedWidth) > 1
            let adUnitChanged = adUnitID != lastAdUnitID
            let rootID = ObjectIdentifier(rootViewController)
            let rootChanged = rootID != lastRootViewControllerID

            // Update the presentation controller independently of the ad request.
            // Navigating between SwiftUI containers alone shouldn't fetch a new ad.
            if rootChanged {
                bannerView.rootViewController = rootViewController
                lastRootViewControllerID = rootID
            }

            guard widthChanged || adUnitChanged else { return }

            lastRequestedWidth = targetWidth
            lastAdUnitID = adUnitID
            bannerView.adUnitID = adUnitID
            bannerView.adSize = currentOrientationAnchoredAdaptiveBanner(width: targetWidth)
            bannerView.load(Request())
        }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            // The callback can arrive before UIKit updates bounds after initial layout.
            onAdLoaded?(max(bannerView.bounds.height, bannerView.adSize.size.height))
#if DEBUG
            print("AdMob banner loaded (\(bannerView.bounds.width)x\(bannerView.bounds.height))")
#endif
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            onAdFailed?()
#if DEBUG
            print("AdMob banner failed to load: \(error.localizedDescription)")
#endif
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
