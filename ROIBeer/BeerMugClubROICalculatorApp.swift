import SwiftUI
import GoogleMobileAds

@main
struct BeerMugClubROICalculatorApp: App {
    @UIApplicationDelegateAdaptor(FirebaseAppDelegate.self) private var firebaseDelegate
    @StateObject private var viewModel = ROIViewModel()
    @StateObject private var interstitialAdManager = InterstitialAdManager()
    @StateObject private var themeManager = ThemeManager.shared

    init() {
        AppAppearance.configure()
        AdMobConfig.validateConfiguration()
        AdMobConfig.configureRequestSettings()
        // Mobile Ads SDK start is deferred to AdConsentManager so ads only
        // load after the UMP consent flow allows requests.
    }

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environmentObject(viewModel)
                .environmentObject(interstitialAdManager)
                .environmentObject(themeManager)
                .tint(AppTheme.gold) // global accent
                .preferredColorScheme(themeManager.preferredColorScheme)
                .task {
                    await AdConsentManager.shared.gatherConsentAndStartAds()
                    await interstitialAdManager.start()
                }
        }
    }
}
