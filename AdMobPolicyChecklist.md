# AdMob Policy and Device-Adaptation Checklist — ROIBeer

Last implementation review: 2026-10-27

## Configured AdMob identifiers

- App ID: `ca-app-pub-9917450718827221~5254033234`
- Banner ad unit: `ca-app-pub-9917450718827221/7584683105`
- Native ad unit: `ca-app-pub-9917450718827221/7121109321`
- The interstitial unit remains in the codebase for diagnostics/future opt-in, but the current app flow does not initialize or present full-screen interstitial ads.

## Implemented

- Google Mobile Ads starts only after UMP refreshes privacy state and reports that ad requests are permitted.
- UMP consent information is refreshed on every app launch, and required consent forms are presented before ad requests.
- The iOS App Tracking Transparency prompt is requested when its status is undetermined and UMP permits ad requests. The usage description explains the purpose. Denying ATT alone does not block contextual ad requests.
- A Privacy choices control appears in Settings only if UMP reports that a privacy-options form is required.
- Debug builds use Google-provided banner and native test units; Release builds use the supplied production unit IDs.
- Adaptive anchored banners resize to the available width, live in a separate bottom safe-area inset, and avoid covering primary controls.
- The native card uses SDK-registered asset views, a visible `Ad` attribution label, a Google `MediaView`, and space for SDK-managed AdChoices. Click and impression handling are left to the SDK.
- Banner and native ad requests are gated by UMP's permission state and SDK initialization. Full-screen interstitials are not requested by the current app flow.
- The calculator switches between compact vertical and regular-width side-by-side layouts using SwiftUI size classes. Standard `TabView` and `NavigationStack` remain in use for adaptive system navigation.

## Release checks still required

1. In AdMob **Privacy & messaging**, configure and publish the consent messages required for the app's target regions. Code alone cannot create or publish account-side messages.
2. Test a fresh install and accepted, declined, restricted, offline, and previously saved-consent states. Verify forms and that core calculator features stay usable.
3. In Debug, verify banner and native test ads on simulator and a registered test device. Never click production ads during development.
4. In Release, confirm production units are active in AdMob and inspect adapter status / Ad Inspector.
5. Verify the native ad disclosure and AdChoices are visible, the ad is visually separate from controls, the banner avoids system gestures, and no placement encourages accidental clicks.
6. Test iPhone Duo outer display, unfolded inner display, resized/partial-fold window, portrait and landscape, Dynamic Type, and accessibility labels.
7. Recheck current [AdMob policies](https://support.google.com/admob/answer/6128543?hl=en-US) and native implementation guidance before release.

## Apple iPhone Duo adaptation

Keep the current iOS 17.6 minimum deployment target. Build using the iOS 27 SDK and use standard SwiftUI navigation, safe areas, and horizontal size classes instead of fixed device dimensions. See [Apple's iPhone Duo HIG](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo).
