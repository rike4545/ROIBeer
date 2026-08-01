import Foundation
import GoogleMobileAds
import UserMessagingPlatform

/// Runs the Google UMP consent flow required by AdMob policy (GDPR/EEA, UK, etc.)
/// and starts the Mobile Ads SDK only once ads may legally be requested.
@MainActor
final class AdConsentManager: ObservableObject {
    static let shared = AdConsentManager()

    @Published private(set) var canRequestAds = false
    @Published private(set) var isPrivacyOptionsRequired = false

    private var hasStartedAdsSDK = false

    private init() {}

    /// Gather consent at launch, presenting the consent form if the user's
    /// region requires one, then start the ads SDK when allowed.
    func gatherConsentAndStartAds() async {
        // Consent from a previous session lets ads start without waiting
        // for the network round-trip (and keeps ads working offline).
        syncState()
        startAdsSDKIfAllowed()

        let parameters = RequestParameters()
        parameters.isTaggedForUnderAgeOfConsent = false

        do {
            try await ConsentInformation.shared.requestConsentInfoUpdate(with: parameters)
            try await ConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
#if DEBUG
            print("UMP consent flow error: \(error.localizedDescription)")
#endif
        }

        syncState()
        startAdsSDKIfAllowed()
    }

    /// Re-opens the consent form so EEA users can change their choice
    /// (required by Google policy; exposed from Settings).
    func presentPrivacyOptions() async {
        do {
            try await ConsentForm.presentPrivacyOptionsForm(from: nil)
        } catch {
#if DEBUG
            print("UMP privacy options error: \(error.localizedDescription)")
#endif
        }
        syncState()
    }

    private func syncState() {
        canRequestAds = ConsentInformation.shared.canRequestAds
        isPrivacyOptionsRequired =
            ConsentInformation.shared.privacyOptionsRequirementStatus == .required
    }

    private func startAdsSDKIfAllowed() {
        guard canRequestAds, !hasStartedAdsSDK else { return }
        hasStartedAdsSDK = true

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
}
