import SwiftUI

@main
struct BeerMugClubROICalculatorApp: App {
    @UIApplicationDelegateAdaptor(FirebaseAppDelegate.self) private var firebaseDelegate
    @StateObject private var viewModel = ROIViewModel()
    @StateObject private var consentManager = AdMobConsentManager()
    @StateObject private var themeManager = ThemeManager.shared

    init() {
        AppAppearance.configure()
        AdMobConfig.validateConfiguration()
        AdMobConfig.configureRequestSettings()
    }

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environmentObject(viewModel)
                .environmentObject(consentManager)
                .environmentObject(themeManager)
                .tint(AppTheme.gold)
                .preferredColorScheme(themeManager.preferredColorScheme)
                .task {
                    await consentManager.start()
                }
        }
    }
}
