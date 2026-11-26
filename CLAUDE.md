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
