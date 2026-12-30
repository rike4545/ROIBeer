import AppTrackingTransparency
import GoogleMobileAds
import SwiftUI
import UIKit
import UserMessagingPlatform

/// Gathers ad consent before any ad is requested: Google's consent form (shown
/// in the EEA, UK and Switzerland, as configured under Privacy & messaging in
/// AdMob), then Apple's tracking prompt, then starts the Mobile Ads SDK.
/// Someone who declines still gets the app, with limited non-personalized ads.
@MainActor
@Observable
final class AdConsentGate {
    static let shared = AdConsentGate()

    /// True once consent allows ad requests and the SDK has started, or has
    /// had `sdkStartTimeout` to do so.
    private(set) var canRequestAds = false {
        didSet {
            if canRequestAds { NativeAdStore.shared.preload() }
        }
    }

    /// True where UMP requires a privacy-options entry point (EEA, UK).
    private(set) var privacyOptionsRequired = false

    /// How long the first ad request waits for the ad networks to start.
    private static let sdkStartTimeout: Duration = .seconds(4)

    private var isRunning = false
    private var finished = false
    private var needsRetry = false

    private init() {}

    /// Runs the whole flow until it succeeds once per launch. Safe to call
    /// repeatedly. If consent could not be determined, for example because the
    /// device was offline, `retryIfNeeded()` runs it again.
    /// Pass `skipAds: true` for someone who bought Remove Ads.
    func gatherConsentAndStartAds(skipAds: Bool = false) async {
        guard !isRunning, !finished else { return }
        isRunning = true
        needsRetry = false
        AdSupportCenter.shared.consentFlowWillStart()
        defer {
            isRunning = false
            finished = !needsRetry
            AdSupportCenter.shared.consentFlowDidFinish()
        }
        guard !skipAds else { return }

        do {
            try await ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters())
            try await ConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
            print("Ad consent flow error: \(error.localizedDescription)")
        }
        privacyOptionsRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required

        // Tracking prompt after the consent form so the two never stack, and
        // before the SDK starts so the first request can use the IDFA.
        await requestTrackingAuthorizationIfNeeded()

        await applyConsentStatus()
        needsRetry = !canRequestAds
    }

    /// Turns ads on or off to match the current consent status.
    private func applyConsentStatus() async {
        guard ConsentInformation.shared.canRequestAds else {
            canRequestAds = false
            return
        }
        guard !canRequestAds else { return }
        await startMobileAds()
        canRequestAds = true
    }

    /// Runs the flow again if the last attempt ended without a consent answer.
    /// Call when the app returns to the foreground. Waits for a later return if
    /// a support prompt is up, so the consent form never covers it.
    func retryIfNeeded(skipAds: Bool) async {
        guard needsRetry, AdSupportCenter.shared.activePrompt == nil else { return }
        await gatherConsentAndStartAds(skipAds: skipAds)
    }

    /// Opens Google's privacy options so the person can change their choice,
    /// and applies the new choice right away.
    func presentPrivacyOptions() async {
        do {
            try await ConsentForm.presentPrivacyOptionsForm(from: nil)
        } catch {
            print("Privacy options error: \(error.localizedDescription)")
        }
        privacyOptionsRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
        await applyConsentStatus()
        if canRequestAds {
            needsRetry = false
            finished = true
        }
        AdSupportCenter.shared.evaluate()
    }

    /// Starts the Mobile Ads SDK and waits for its mediation adapters, but only
    /// up to `sdkStartTimeout`, so one slow network cannot hold back every ad.
    /// Networks that finish later join later requests.
    private func startMobileAds() async {
        let (firstToFinish, continuation) = AsyncStream.makeStream(of: Void.self)
        Task {
            _ = await MobileAds.shared.start()
            continuation.finish()
        }
        let timeout = Task {
            try? await Task.sleep(for: Self.sdkStartTimeout)
            continuation.finish()
        }
        for await _ in firstToFinish {}
        timeout.cancel()
    }

    private func requestTrackingAuthorizationIfNeeded() async {
        // Only apps that declare a tracking purpose may ask.
        guard Bundle.main.object(forInfoDictionaryKey: "NSUserTrackingUsageDescription") != nil,
              ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { return }
        // iOS drops the prompt unless the app is active, so wait briefly.
        for _ in 0..<25 where UIApplication.shared.applicationState != .active {
            try? await Task.sleep(for: .milliseconds(200))
        }
        guard UIApplication.shared.applicationState == .active else { return }
        _ = await ATTrackingManager.requestTrackingAuthorization()
    }
}

/// "Ad privacy choices" row for Settings. Shows only where Google requires it.
@MainActor
struct AdPrivacyChoicesButton: View {
    private var gate = AdConsentGate.shared

    var body: some View {
        if gate.privacyOptionsRequired {
            Button(NSLocalizedString("button_ad_privacy_choices", comment: "")) {
                Task { await gate.presentPrivacyOptions() }
            }
        }
    }
}
