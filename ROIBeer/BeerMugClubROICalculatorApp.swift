import SwiftUI

@main
struct BeerMugClubROICalculatorApp: App {
    @UIApplicationDelegateAdaptor(FirebaseAppDelegate.self) private var firebaseDelegate
    @StateObject private var viewModel = ROIViewModel()
    @StateObject private var interstitialAdManager = InterstitialAdManager()
    @StateObject private var consentManager = AdMobConsentManager()

    init() {
        AppAppearance.configure()
        AdMobConfig.validateConfiguration()
        AdMobConfig.configureRequestSettings()
    }

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environmentObject(viewModel)
                .environmentObject(interstitialAdManager)
                .environmentObject(consentManager)
                .tint(AppTheme.gold)
                .task {
                    await consentManager.start()
                }
                .onChange(of: consentManager.canLoadAds) { _, canLoadAds in
                    guard canLoadAds else { return }
                    Task {
                        await interstitialAdManager.start()
                    }
                }
        }
    }
}
