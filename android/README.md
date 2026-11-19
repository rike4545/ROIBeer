# ROIBeer Android

Native Android fork of the SwiftUI ROIBeer app, built with Kotlin and Jetpack Compose.

## What is included

- Mug club ROI calculator with the same break-even math as iOS.
- Saved club list with search, duplicate, delete, sample data, and local JSON persistence.
- Detailed ROI breakdown and edit flow.
- Settings for region defaults, unit, currency, tip, and tax.
- Paid, ad-free build: no Google Mobile Ads / AdMob SDK, no ad placements, and no network permission.
- Native Android launcher icon, package manifest, app theme, and Gradle wrapper.
- Unit coverage for the ROI engine, including visit caps, ml-to-oz conversion, merch perks, and sample iOS math parity.

## Build

Open the `android/` folder in Android Studio, or run:

```sh
./gradlew test assembleDebug
```

## Monetization

The Android app is sold as a paid app on Google Play and ships with no advertising SDKs. The iOS
AdMob code in `ROIBeer/` is not used here. Do not add `play-services-ads` or ad placements to this module.

For a Play Store upload, build a signed bundle with `./gradlew bundleRelease` (configure your
upload keystore in Android Studio via Build > Generate Signed App Bundle), and raise `versionCode`
in `app/build.gradle.kts` above the last version you uploaded.

## Parity notes

The Android fork mirrors the iOS data model fields, ROI calculation rules, saved-entry workflow, default region profiles, tip/tax/unit settings (iOS ad placements are intentionally omitted on Android). Android UI strings are currently English-only while iOS has localized `.strings` files.
