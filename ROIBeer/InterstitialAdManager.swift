import Foundation
import GoogleMobileAds

@MainActor
final class InterstitialAdManager: NSObject, ObservableObject {
    static let productionAdUnitID = "ca-app-pub-9917450718827221/4742168397"
    static let testAdUnitID = "ca-app-pub-3940256099942544/4411468910"

    private var interstitialAd: InterstitialAd?
    private var pendingAction: (() -> Void)?
    private var hasStarted = false
    private var transitionCount = 0
    private var lastPresentationDate: Date?

    private let minimumSecondsBetweenAds: TimeInterval = 120

    var adUnitID: String {
#if DEBUG
        Self.testAdUnitID
#else
        Self.productionAdUnitID
#endif
    }

    func start() async {
        guard !hasStarted else { return }
        hasStarted = true
        await loadAd()
    }

    func showBreakdownInterstitialIfAppropriate(after action: @escaping () -> Void) {
        transitionCount += 1

        guard shouldShowInterstitial else {
            action()
            Task { await loadAdIfNeeded() }
            return
        }

        guard let interstitialAd else {
            action()
            Task { await loadAd() }
            return
        }

        pendingAction = action
        interstitialAd.present(from: nil)
    }

    private var shouldShowInterstitial: Bool {
        guard AdMobVisibility.adsEnabled,
              AdConsentManager.shared.canRequestAds else {
            return false
        }

        guard transitionCount >= 2 else { return false }
        guard transitionCount.isMultiple(of: 3) else { return false }

        if let lastPresentationDate,
           Date().timeIntervalSince(lastPresentationDate) < minimumSecondsBetweenAds {
            return false
        }

        return true
    }

    private func loadAdIfNeeded() async {
        guard interstitialAd == nil else { return }
        await loadAd()
    }

    private func loadAd() async {
        guard AdMobVisibility.adsEnabled,
              AdConsentManager.shared.canRequestAds else {
            interstitialAd = nil
            return
        }

        do {
            let ad = try await InterstitialAd.load(with: adUnitID, request: Request())
            ad.fullScreenContentDelegate = self
            interstitialAd = ad
#if DEBUG
            print("Interstitial loaded for unit: \(adUnitID)")
#endif
        } catch {
            interstitialAd = nil
#if DEBUG
            print("Interstitial failed to load: \(error.localizedDescription)")
#endif
        }
    }

    private func finishPendingAction() {
        let action = pendingAction
        pendingAction = nil
        action?()
    }
}

extension InterstitialAdManager: FullScreenContentDelegate {
    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        lastPresentationDate = Date()
    }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        interstitialAd = nil
        finishPendingAction()
        Task { await loadAd() }
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        interstitialAd = nil
#if DEBUG
        print("Interstitial failed to present: \(error.localizedDescription)")
#endif
        finishPendingAction()
        Task { await loadAd() }
    }
}
