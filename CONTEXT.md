# CONTEXT

Short working state for the next session (person or AI). Read this first (there is no README yet; `CLAUDE.md` has the standing rules).
Keep it under ~40 lines. Update it at the end of every working session. This repo is public: keep this file technical — no credentials, business plans or private notes.

## Current focus
- BeerROI / ROIBeer: brewery Mug Club break-even and ROI calculator, iOS plus Android in `android/`.

## Decisions locked
- Native ads are back alongside the 320x50 banner (owner decision, December 30, 2026). They load right after consent, a card shows only once its ad is ready, and an unused ad is replaced after 55 minutes (`NativeAds.swift`).
- Fixed 320x50 banner (PRs #19, #20) — `AdaptiveBannerView` is only a struct name.
- Never described as free (PR #17).
- Android targets API 36 (PR #11).

## Verify (run before calling anything done)
```bash
# Build (no signing)
xcodebuild -project "ROIBeer.xcodeproj" -scheme "ROIBeer" \
  -sdk iphonesimulator -destination "generic/platform=iOS Simulator" \
  CODE_SIGNING_ALLOWED=NO build
# Unit tests — pick a simulator id from: xcrun simctl list devices available | grep iPhone
xcodebuild -project "ROIBeer.xcodeproj" -scheme "ROIBeer" \
  -destination "platform=iOS Simulator,id=<UDID>" \
  CODE_SIGNING_ALLOWED=NO -only-testing:"ROIBeerTests" test
# Android (android/)
cd android && ./gradlew testDebugUnitTest assembleDebug   # needs JDK 17 + Android SDK
```
Expected: `** BUILD SUCCEEDED **` and `** TEST SUCCEEDED **`. UI tests are not part of this check — say so rather than implying they passed. Simulator ads are Google test ads; production serving needs a release-like device build checked with Ad Inspector. Expected: `BUILD SUCCESSFUL`.

## Open questions / deferred
- Open PR #1 (iPhone Duo layouts + consent-gated AdMob): check it against banner-only before merging.
- Stray `Untitled.swift` at the repo root — keep or delete?

## Pick up here
Resolve PR #1.

_Last updated: 2026-12-06_
