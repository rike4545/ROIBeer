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

Unit tests run on the JVM and cover the ROI engine, number-input parsing (`1,200` is 1200, `12,5` is 12.5),
and decoding of saved clubs, including older saves with missing or null fields. Compose screens are not
covered by automated tests yet.

## Monetization

The Android app is sold as a paid app on Google Play and ships with no advertising SDKs. The iOS
AdMob code in `ROIBeer/` is not used here. Do not add `play-services-ads` or ad placements to this module.

## Release build

`./gradlew assembleRelease` produces a minified (R8) build. Saved clubs are stored as Gson JSON keyed
by the Kotlin property names, so `app/proguard-rules.pro` keeps `MugClubEntry` intact. Do not remove
those rules, or saved data will stop loading after an update.

To produce a signed bundle, keep the keystore outside the repository and add these to
`~/.gradle/gradle.properties`:

```properties
ROIBEER_UPLOAD_STORE_FILE=/absolute/path/to/upload.jks
ROIBEER_UPLOAD_STORE_PASSWORD=...
ROIBEER_UPLOAD_KEY_ALIAS=...
ROIBEER_UPLOAD_KEY_PASSWORD=...
```

Then run `./gradlew bundleRelease`. Without those properties the release build is left unsigned.
Raise `versionCode` in `app/build.gradle.kts` above the last version you uploaded.

## Parity notes

The Android fork mirrors the iOS data model fields, ROI calculation rules, saved-entry workflow, default region profiles, and tip/tax/unit settings. iOS ad placements are intentionally omitted on Android.

Known differences from iOS:

- **Included merch.** When "Included merch" is on, Android counts the full annual merch spend as a perk.
  The iOS calculator only applies the merch discount percentage and ignores the toggle, so the two
  platforms give different results for entries with this toggle on. Decide which rule is correct and
  align the other platform.
- **Language.** Android UI strings are English-only. iOS ships localized `.strings` files.
