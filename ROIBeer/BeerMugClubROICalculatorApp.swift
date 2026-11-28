import SwiftUI
import GoogleMobileAds

@main
struct BeerMugClubROICalculatorApp: App {
    @UIApplicationDelegateAdaptor(FirebaseAppDelegate.self) private var firebaseDelegate
    @StateObject private var viewModel = ROIViewModel()
    @StateObject private var interstitialAdManager = InterstitialAdManager()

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
                .environmentObject(interstitialAdManager)
                .tint(AppTheme.gold) // global accent
                .removeAdsSupportPrompts()
                .task {
                    await RemoveAdsStore.shared.load()
                    await AdConsentGate.shared.gatherConsentAndStartAds(
                        skipAds: RemoveAdsStore.shared.isAdFree
                    )
                    await interstitialAdManager.start()
                }
        }
    }
}
