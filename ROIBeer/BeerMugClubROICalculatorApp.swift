import SwiftUI
import GoogleMobileAds

@main
struct BeerMugClubROICalculatorApp: App {
    @UIApplicationDelegateAdaptor(FirebaseAppDelegate.self) private var firebaseDelegate
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = ROIViewModel()

    init() {
        AppAppearance.configure()
        AdMobConfig.validateConfiguration()
        AdMobConfig.configureRequestSettings()
        // Mobile Ads starts inside AdConsentGate, after Google's consent form
        // and the tracking prompt, so no ad is requested before consent.
    }

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environmentObject(viewModel)
                .tint(AppTheme.gold) // global accent
                .removeAdsSupportPrompts()
                .task {
                    await RemoveAdsStore.shared.load()
                    await AdConsentGate.shared.gatherConsentAndStartAds(
                        skipAds: RemoveAdsStore.shared.isAdFree
                    )
                }
                .onChange(of: scenePhase) { _, phase in
                    guard phase == .active else { return }
                    Task {
                        await AdConsentGate.shared.retryIfNeeded(
                            skipAds: RemoveAdsStore.shared.isAdFree
                        )
                    }
                }
        }
    }
}
