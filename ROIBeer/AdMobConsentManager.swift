import AppTrackingTransparency
import Combine
import Foundation
import GoogleMobileAds
import UserMessagingPlatform

@MainActor
final class AdMobConsentManager: ObservableObject {
    @Published private(set) var canRequestAds = false
    @Published private(set) var canLoadAds = false
    @Published private(set) var isReady = false
    @Published private(set) var isPrivacyOptionsRequired = false
    @Published private(set) var trackingAuthorizationStatus = ATTrackingManager.trackingAuthorizationStatus
    @Published private(set) var lastConsentError: String?

    /// Shared request gate for ad managers that are not directly driven by SwiftUI.
    private(set) static var sharedCanRequestAds = false

    private var hasStartedStartup = false
    private var hasStartedMobileAds = false
    private var isMobileAdsStarted = false

    var trackingAuthorizationStatusText: String {
        switch trackingAuthorizationStatus {
        case .authorized: return "Allowed"
        case .denied: return "Not allowed"
        case .restricted: return "Restricted"
        case .notDetermined: return "Not requested"
        @unknown default: return "Unavailable"
        }
    }

    /// UMP consent information must be refreshed at every app launch.
    func start() async {
        guard !hasStartedStartup else { return }
        hasStartedStartup = true

        let parameters = RequestParameters()
#if DEBUG
        let configuredTestDevices = AdMobTesting.testDeviceIdentifiers.filter { $0 != "SIMULATOR" }
        if !configuredTestDevices.isEmpty {
            let debugSettings = DebugSettings()
            debugSettings.testDeviceIdentifiers = configuredTestDevices
            parameters.debugSettings = debugSettings
        }
#endif

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            ConsentInformation.shared.requestConsentInfoUpdate(with: parameters) { [weak self] error in
                Task { @MainActor in
                    if let error {
                        self?.lastConsentError = error.localizedDescription
                    }
                    continuation.resume()
                }
            }
        }

        do {
            try await ConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
            lastConsentError = error.localizedDescription
        }

        // ATT is a separate Apple permission. A denial never disables contextual ads.
        if ConsentInformation.shared.canRequestAds {
            await requestTrackingAuthorizationIfNeeded()
        }

        refreshConsentState()
        isReady = true
        initializeMobileAdsIfAllowed()
    }

    func presentPrivacyOptions() async {
        guard isPrivacyOptionsRequired else { return }

        do {
            try await ConsentForm.presentPrivacyOptionsForm(from: nil)
        } catch {
            lastConsentError = error.localizedDescription
        }

        refreshConsentState()
        initializeMobileAdsIfAllowed()
    }

    private func requestTrackingAuthorizationIfNeeded() async {
        guard ATTrackingManager.trackingAuthorizationStatus == .notDetermined else {
            trackingAuthorizationStatus = ATTrackingManager.trackingAuthorizationStatus
            return
        }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            ATTrackingManager.requestTrackingAuthorization { [weak self] status in
                Task { @MainActor in
                    self?.trackingAuthorizationStatus = status
                    continuation.resume()
                }
            }
        }
    }

    private func refreshConsentState() {
        isPrivacyOptionsRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
        canRequestAds = ConsentInformation.shared.canRequestAds
        trackingAuthorizationStatus = ATTrackingManager.trackingAuthorizationStatus

        // A changed privacy choice must immediately close the request gate.
        canLoadAds = canRequestAds && isMobileAdsStarted
        Self.sharedCanRequestAds = canLoadAds
    }

    private func initializeMobileAdsIfAllowed() {
        guard canRequestAds, !hasStartedMobileAds else { return }
        hasStartedMobileAds = true

        MobileAds.shared.start { [weak self] status in
            Task { @MainActor in
                guard let self else { return }
                self.isMobileAdsStarted = true
                self.canLoadAds = self.canRequestAds
                Self.sharedCanRequestAds = self.canLoadAds
#if DEBUG
                let states = status.adapterStatusesByClassName
                    .map { "\(\$0.key)=\(\$0.value.state.rawValue)" }
                    .sorted()
                    .joined(separator: ", ")
                print("AdMob started after privacy checks. Adapter states: [\(states)]")
#endif
            }
        }
    }
}
