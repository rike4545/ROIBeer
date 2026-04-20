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
        MobileAds.shared.start { status in
#if DEBUG
            let states = status.adapterStatusesByClassName
                .map { "\($0.key)=\($0.value.state.rawValue)" }
                .sorted()
                .joined(separator: ", ")
            print("AdMob started. Adapter states: [\(states)]")
#endif
        }
    }

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environmentObject(viewModel)
                .environmentObject(interstitialAdManager)
                .tint(AppTheme.gold) // global accent
                .task {
                    await interstitialAdManager.start()
                }
        }
    }
}
