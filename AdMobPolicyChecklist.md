# AdMob Policy Review (ROIBeer)

Date reviewed: 2026-02-11 (consent flow added 2026-07-01)

Implementation scope:
- App ID: `ca-app-pub-9917450718827221~5254033234`
- Banner ad unit: `ca-app-pub-9917450718827221/7584683105`
- Placement: persistent bottom banner across app views
- Ad type/size: banner using adaptive anchored sizing

Compliance checks completed:
- Banner is separated from content with a divider and bottom inset to reduce accidental clicks.
- No automatic clicking, click encouragement, or misleading UI labels around the ad placement.
- Ad is not overlaid on interactive controls.
- App content remains accessible without requiring ad interaction.
- App uses official Google Mobile Ads SDK package and standard request/load flow.
- UMP consent flow implemented (AdConsentManager): consent gathered at launch, ads
  SDK started and ad requests made only when `canRequestAds` is true, and an
  "Ad privacy settings" entry appears in Settings when the user's region requires
  a privacy-options form (EEA/UK).
- Banner is anchored at the navigation-stack level, so it does not reload between
  screen pushes and never overlaps pushed content.

Manual checks still required before release:
- Configure the GDPR consent message in the AdMob console (Privacy & messaging)
  so the UMP form has content to show for EEA/UK users.
- Verify age/content rating setup in AdMob for your audience.
- Verify US state privacy law requirements (also under Privacy & messaging).
- Validate the ad does not overlap with system gestures or important controls on smaller devices.
- Test with production build and confirm no policy-violating placements were introduced by future UI changes.
