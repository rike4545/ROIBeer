# AdMob Policy Review (ROIBeer)

Date reviewed: 2026-02-11

Implementation scope:
- App ID: `ca-app-pub-9917450718827221~5254033234`
- Banner ad unit: `ca-app-pub-9917450718827221/7584683105`
- Placement: persistent bottom banner across app views
- Ad type/size: fixed 320x50 banner (AdSizeBanner), centered
- Native ad unit: `ca-app-pub-9917450718827221/2620256335`, one card after the saved clubs, marked "Ad"

Compliance checks completed:
- Banner is separated from content with a divider and bottom inset to reduce accidental clicks.
- No automatic clicking, click encouragement, or misleading UI labels around the ad placement.
- Ad is not overlaid on interactive controls.
- App content remains accessible without requiring ad interaction.
- App uses official Google Mobile Ads SDK package and standard request/load flow.

Manual checks still required before release:
- Verify age/content rating setup in AdMob for your audience.
- Verify privacy/consent requirements for your target regions (GDPR/US state privacy laws) and add consent flow if needed.
- Validate the ad does not overlap with system gestures or important controls on smaller devices.
- Test with production build and confirm no policy-violating placements were introduced by future UI changes.
