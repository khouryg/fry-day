# Release readiness

Build 7 contains the current-UV burn-limit correction, is installed on the owner’s iPhone, and is Testing in Fry Day Internal. Build 6 received an App Review information request requiring a physical-device demonstration and additional notes. These checks do not guarantee App Review approval.

- [x] Registered app and widget identifiers plus App Group under team `5G2JU987CA`; signed archive succeeded September 20, 2026. App and widget both verified as 1.0.0 (3).
- [x] Installed the approved frying-pan/sun-egg icon as an opaque 1024 × 1024 asset.
- [x] Re-ran all 32 macOS tests and 34 iOS simulator tests successfully.
- [x] Verified bundled icons, privacy manifests, shared App Group entitlement, and matching archive versions.
- [x] Owner decision: keep the inherited vitamin D estimates for the first release and defer further scientific review. Their unvalidated status remains explicit in the app, methodology, and listing. The owner subsequently authorized optional export of sun-derived estimates to Health’s dietary Vitamin D category, with the mismatch disclosed. This decision does not establish scientific validation or Apple approval.
- [x] Checked Open-Meteo's current non-commercial terms and limits; see `AppStoreSubmission.md`. The app is free with no advertising or subscriptions. Capacity must be reassessed before a large rollout.
- [x] Apple accepted the owner-approved listing name “Fry Day: Sun & UV Timer” (app ID `6814111734`). Installed app name remains Fry Day. Name acceptance is not trademark clearance.
- [x] Published privacy/methodology/support documents on the default branch and verified their links (PR #1 merged).
- [x] Uploaded the corrected signed build 1.0.0 (3); processing completed and the Fry Day Internal group shows Testing. Owner is its sole tester. Build 3 processing and Testing status were verified September 20, 2026.
- [ ] Real-device functional checks: Lock Screen/Dynamic Island, End link, disabled permissions, travel, offline recovery, force-quit recovery, and battery. Direct installation currently reports that the paired iPhone is locked; use TestFlight or retry while it stays awake.
- [ ] VoiceOver, Dynamic Type, and small-screen checks.
- [ ] Store screenshots, privacy answers, age rating, support/review contact, free pricing, territories, and any required trader-status declaration.
- [ ] Final listing and device-test review before public App Store submission.

See [submission copy](AppStoreSubmission.md), [TestFlight workflow](TestFlightRelease.md), and [device beta checklist](DeviceTestChecklist.md).

## Build 4 status — September 20, 2026

- 39 iOS simulator tests passed; signed archive and upload succeeded.
- App Store Connect completed processing and the existing Fry Day Internal group shows 1.0.0 (4) as Testing, with the owner as its sole tester. Build ID: `9a88bb88-215b-4b5d-a0cb-832a44dc093e`.
- TestFlight testing notes and the draft App Store description/review notes include the best-effort warning and limitations.
- Owner previously approved build 3 appearance; build 4 physical notification checks remain.
- Three approved screenshot assets are prepared locally, but the App Store version still has zero screenshots and no selected release build. Privacy publication, age rating, pricing/availability, and any applicable trader declaration remain to finish. Review contact was previously saved; no public review submission made.

## Build 5 status — September 20, 2026

- 43 iOS simulator tests passed, including Health sample conversion and stable export identifiers.
- Signed archive and upload succeeded; app and widget both verified as 1.0.0 (5), with correct identifiers, privacy manifests, icon, App Group, and Health entitlement.
- Build `b0d89f0e-dfd9-4878-b133-b588cfdc8e78` is Testing in Fry Day Internal (one owner tester); testing notes saved.
- Three approved screenshots uploaded in home, Live Activity, history order. Draft description and review notes disclose optional Health export and its dietary-category mismatch.
- Age questionnaire saved: calculated 16+ (regional and older OS ratings vary).
- Physical Health export/duplicate/denied-permission and notification checks remain, along with final store declarations and public review submission.

## Final preparation — September 20, 2026

- Owner authorized App Review submission after the restored burn-limit display; 43 simulator tests passed and the original-height UV card was visually checked. Physical checks are not independently verified.
- Free U.S.-only availability saved; approved screenshots and review contact saved.
- Owner declared the app not a regulated medical device, verified in App Store Connect.
- Privacy label published with the owner’s explicit accuracy/compliance agreement: precise location for app functionality, not linked to identity, no tracking.
- EU trader declaration is account-wide and deferred because this release is U.S.-only.
- Keep manual release after approval.

## App Review submitted — September 20, 2026, 9:12 PM PDT

Version 1.0.0 (6), build `8c626f5b-fe26-47b1-930e-82852bc8d0ef`, completed processing and is Testing in Fry Day Internal with the owner as sole tester. Added the required 2064 × 2752 iPad screenshot, captured from the verified simulator build using the public test location Sydney. Apple confirmed “1 Item Submitted.” Submission ID: `afcb8e96-78f3-485d-ab52-3f3a8e9b6cba`. Manual release remains enabled; submission is not approval or public availability.

## Build 7 preparation — September 25, 2026

- Burn-limit card restored to the inherited current-UV calculation; notification forecasting remains separate.
- All 45 iOS simulator tests passed on iPhone 17 Pro / iOS 26.5. Signed Release archive succeeded; app and widget verified as 1.0.0 (7), including signatures, identifiers, App Group, Health entitlement, privacy manifests, and icon.
- Direct installation on the paired iPhone succeeded and the installed build number was verified as 7. Automatic launch was blocked because the phone was locked; functional device checks are not established by installation.
- Apple completed processing for build `5b9612f5-9af3-454f-b92b-9c1fdea14ba7`; testing notes saved and Fry Day Internal shows 1.0.0 (7) as Testing with the owner as its sole tester. Public App Review submission was not changed.

## Build 8 preparation — December 12, 2026

- Resolved all 35 codebase-review findings across models, services, UI, WidgetKit/Live Activity, LaunchScreen (`FRY DAY`), tests, and documentation; restored `Tests/HealthExportTests.swift` and added regression tests.
- All 47 macOS Swift package tests passed (`swift test`); `FryDay`, `FryDayWidget`, and `FryDayTests` compiled cleanly with 0 warnings (iOS Simulator host execution blocked by `DTServiceHubClient` in headless terminal—run `⌘U` in Xcode to execute the 13 iOS-hosted tests).
- Regenerated `FryDay.xcodeproj` from `project.yml` at `1.0.0 (8)` and built signed Release archive `/tmp/FryDay-1.0.0-8.xcarchive` with 0 warnings. Verified matching `1.0.0 (8)` versions, `com.khouryg.fryday` / `.widget` identifiers, `group.com.khouryg.fryday` App Group, HealthKit entitlement, both `PrivacyInfo.xcprivacy` manifests, `FryDayIcon`, and compiled `LaunchScreen.storyboardc` (`FRY DAY`).
- Uploaded Build `1.0.0 (8)` to App Store Connect (`method=app-store-connect`, `destination=upload`, `manageAppVersionAndBuildNumber=false`); upload succeeded and Apple reported the package is processing. (Upload completion does not establish processing completion, TestFlight availability, or physical-device validation.)
- Updated [AppStoreSubmission.md](AppStoreSubmission.md), [AppReviewInformationResponse.md](AppReviewInformationResponse.md), and created [MarketingKit.md](MarketingKit.md).
- Re-captured and rendered Build `1.0.0 (8)` App Store screenshots (`Docs/AppStoreScreenshots/01-home.png`, `02-live-activity.png`, `03-history.png` at `1284 × 2778` opaque RGB PNG; `ipad-13-home.jpg` at `2064 × 2752` opaque RGB JPEG), replacing the stale Build 3 home and buggy Build 6 iPad captures.
- Pending before App Review submission: verify processing completes in App Store Connect and assign Build `1.0.0 (8)` to `Fry Day Internal` (with TestFlight notes from `MarketingKit.md`), run physical-device checks + record the 90-second real-iPhone screen recording for Apple's Guideline 2.1 request, upload the refreshed Build 8 screenshots to App Store Connect, merge updated docs (`README.md`, `METHODOLOGY.md`, `PRIVACY.md`) into `main`, update App Store Connect listing copy/keywords, and submit Build `1.0.0 (8)` + completed Guideline 2.1 reply in App Store Connect.
