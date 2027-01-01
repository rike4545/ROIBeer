# ROIBeer — working notes for Claude

## Repositories
- This repo, `rike4545/ROIBeer`, holds both apps: the native iOS app (`ROIBeer.xcodeproj`, SwiftUI) and the native Android app (`android/`, Kotlin/Compose).
- `rike4545/MugROI` is archived and retired. Do not make changes there or open PRs against it.

## Git & GitHub workflow
- Make small, focused commits: one logical change per commit, with a descriptive message.
- "Merge PRs" means only PRs opened in the current session by Claude or the user. Never bulk-merge third-party or dependency PRs without listing them first and getting an explicit go-ahead.
- Before merging, check that CI passes (or that the local build and tests passed when no CI runs), the PR has no conflicts, and it is marked ready for review.
- Before merging anything, summarize the changes grouped by PR, with risks and anything left unfinished, and wait for the user's go-ahead.

## Android checks
- Run `./gradlew test assembleDebug` in `android/` before committing Android changes.

## Working state and handoff

Read `CONTEXT.md` before starting: current focus, locked decisions, verify commands, open questions.

Standing rules:
- Ads: fixed 320x50 banners and native ad cards (`NativeAds.swift`) only. Do not add interstitial, app-open, rewarded or adaptive/large banner ads.
- Label paid content in plain sight: "Advertisement" above banners, the "Ad" badge on native ads, "Paid link" beside every link that can earn money, "From the developer" on own promotions.
- Never describe the app as free (app copy, README, store text, PR descriptions, code comments).
- Do not request or trigger Codex reviews (e.g. "@codex review") on pull requests.
- Prefer complete, compiling file replacements over fragments; no placeholder or "coming soon" screens.
- Nothing is done until the checks in `CONTEXT.md` pass. Report plainly when UI tests, device-only or network-dependent checks could not run.

## Session handoff
When asked to "wrap up" / "session handoff", or before clearing a long session:
- Update `CONTEXT.md` (focus, decisions, open questions, "Pick up here", date). Keep it short — this repo is public.
- Then reply in chat with a handoff summary: where it started; what shipped (PRs/commits); key files;
  running state (simulators, servers) with how to stop them; verification commands and results;
  deferred items; one-line "pick up here".
