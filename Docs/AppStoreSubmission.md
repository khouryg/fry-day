# Fry Day 1.0.0 — submission preparation

## Identity

- App Store name (23/30 chars): `Fry Day: Sun & UV Timer`
- Installed app name: `Fry Day`
- Subtitle (27/30 chars, ASO-optimized): `Local UV Forecast & Tracker` (previously saved: `UV forecast & session timer`)
- Promotional text (163/170 chars): `See local UV forecasts, follow your outdoor timer from the Lock Screen, and save modeled vitamin D estimates locally or to Apple Health—free, private, and ad-free.`
- Primary language: English (U.S.)
- Primary category: Weather
- Secondary category: Health & Fitness
- Price: Free; no ads, purchases, subscriptions, or accounts.
- Bundle: `com.khouryg.fryday`; widget: `com.khouryg.fryday.widget`.
- App Group: `group.com.khouryg.fryday`; development team: `5G2JU987CA`.
- Copyright: `2026 George Khoury`

## Description

Keep track of your time in the sun with Fry Day—a simple, free UV forecast and outdoor session timer built for iPhone.

Check your local UV Index at a glance, start a session with a single tap, and follow your elapsed timer right from your Lock Screen, Dynamic Island, or Home Screen widgets. No accounts, no subscriptions, no ads, and no tracking.

WHAT FRY DAY DOES
• Live local UV forecasts: See current UV Index, daily max UV, sunrise/sunset times, cloud cover, and altitude—powered by Open-Meteo with on-device caching so forecasts keep advancing even offline.
• Automatic Live Activities: Starting a session puts an elapsed timer and quick End link on your Lock Screen and Dynamic Island.
• Home Screen widgets: Small and medium widgets step through your cached UV forecast every 15 minutes with gentle, battery-friendly refreshes.
• Flexible session logging: Save outdoor sessions locally on your device, adjust the end time if you forgot to stop when heading inside, or log past outdoor time from earlier today.
• Best-effort exposure warnings: With optional notification permission, Fry Day schedules a local forecast-based warning that adapts to changing hourly UV during your session.
• Personalized exposure estimates: Select your clothing level, sunscreen SPF, Fitzpatrick skin type, and optional age to view modeled vitamin D and current-UV burn-limit estimates.
• Optional Apple Health integration: Import available age and skin type, and separately opt in to export completed session estimates to Health’s dietary Vitamin D category with duplicate-safe sync IDs.

FREE, PRIVATE & OPEN SOURCE
Fry Day is a free, independent continuation of the open-source Sun Day app (Unlicense). There are no accounts, no analytics SDKs, no ads, and no developer-operated servers. Your session history stays on your device in a local, backup-excluded file.

IMPORTANT LIMITATIONS
Vitamin D and burn-limit values are modeled estimates from an inherited formula, not measurements or clinically validated predictions. They do not measure vitamin D blood levels or establish a safe duration of sun exposure. Optional Apple Health export writes sun-derived estimates to Health’s dietary Vitamin D category, where Health may combine them with food and supplement intake. Exposure warnings are best-effort forecast estimates and do not guarantee sunburn prevention; sunscreen does not extend warning times, and iOS or Focus settings may delay delivery. Always use sun protection and consult a healthcare professional for medical advice.

Weather forecasts are provided by Open-Meteo (CC BY 4.0). Actual widget and Live Activity timing depends on iOS settings and scheduling.

## URLs

- Support: https://github.com/khouryg/fry-day/issues
- Privacy: https://github.com/khouryg/fry-day/blob/main/PRIVACY.md
- Marketing/source: https://github.com/khouryg/fry-day
- Methodology: https://github.com/khouryg/fry-day/blob/main/METHODOLOGY.md

Keywords (96/100 chars — zero duplicates with App Name or Subtitle):
`index,outdoors,vitamin d,exposure,live activity,weather,skin,sunscreen,burn,health,spf,widget,log`

(If keeping the original subtitle `UV forecast & session timer`, swap `spf,log` to `local,tracker`:
`index,outdoors,vitamin d,exposure,live activity,weather,skin,sunscreen,burn,health,tracker,widget` — 97/100 chars.)

## Review notes

Fry Day is a free, independent continuation of jackjackbits/sunday (Unlicense). Original license and attribution are retained in the public repository; Open-Meteo weather data is attributed under CC BY 4.0.

No login, account, or payment is required. Launch the app, allow location access, and connect to the internet to load the local UV forecast. Begin is enabled when the current local forecast UV is above zero; End remains available for a running session. To review the timer and Live Activity, test at a location and time with nonzero forecast UV (there is no fabricated review mode). Tap the FRY DAY header to open How It Works, which includes forecast refresh, Saved Sessions history, methodology/privacy links, and optional Apple Health settings.

Apple Health integration is completely optional and split into two separate permissions:
1. Profile import reads available age and Fitzpatrick skin type on-device.
2. Export (opt-in toggle) requests dietary Vitamin D write permission and saves completed session estimates there with metadata explicitly marking them as unvalidated sun-exposure estimates (not food or supplements) and stable sync identifiers (`HKMetadataKeySyncIdentifier`). The dietary-category mismatch and potential aggregation with food/supplements are disclosed in the app, permission prompt, and listing. Local saves never depend on Health.

Notifications are optional and schedule a local, best-effort exposure warning during a running session. The inherited vitamin D and current-UV burn-limit formulas are not clinically validated and are explicitly disclosed as modeled estimates, not medical advice or guaranteed burn prevention.

Build 1.0.0 (8) fixes the current-UV burn-limit calculation, updates the launch screen to FRY DAY, improves Lock Screen Live Activity readability in Light Mode and Dynamic Island compact timer layout, resolves sheet/notification/cache edge cases, and restores HealthKit unit tests.

## Screenshot status — ready for Build 8 upload

- `Docs/AppStoreScreenshots/01-home.png` (`1284 × 2778`, opaque RGB PNG): Re-captured from Build 8 on iPhone 17 Pro (iOS 26.5, San Diego) showing `EST. BURN LIMIT`, `MAX UVI`, `SUNRISE`, `SUNSET`, cloud cover, and location.
- `Docs/AppStoreScreenshots/02-live-activity.png` (`1284 × 2778`, opaque RGB PNG): Lock Screen Live Activity timer and `End` button.
- `Docs/AppStoreScreenshots/03-history.png` (`1284 × 2778`, opaque RGB PNG): Local session history with optional Apple Health export callout.
- `Docs/AppStoreScreenshots/ipad-13-home.jpg` (`2064 × 2752`, opaque RGB JPEG): Re-captured from Build 8 on iPad Pro 13-inch (M5, San Diego), replacing the superseded Build 6 Sydney capture.
- Upload the three iPhone PNGs (`01-home.png`, `02-live-activity.png`, `03-history.png`) and `ipad-13-home.jpg` in App Store Connect before submitting Build `1.0.0 (8)`. (`preview.png` is a contact sheet for review only.)

## Export compliance

Fry Day uses Apple's URLSession/TLS for HTTPS and Apple's operating-system data protection. No custom cryptography or bundled cryptographic library is present. `ITSAppUsesNonExemptEncryption` is false on that basis. Do not copy the separate Mumblers app's encryption or territory answers into Fry Day.

## Privacy disclosure preparation

The app sends coordinates to Open-Meteo for weather and uses Apple's geocoder for a place name. Open-Meteo's policy permits troubleshooting request logs retained for 90 days; do not claim that no location leaves the device. Session history and optional imported Health profile values remain in a backup-excluded local file. If users enable export, session estimates and timestamps are also written to their Apple Health store and follow their Health synchronization and sharing settings. No tracking, ads, analytics SDK, advertising identifier, or app-operated account/backend is included. Verify App Store Connect answers against the bundled manifest and PRIVACY.md before publication.

## Remaining external checks

App Store name acceptance is not a trademark clearance. A preliminary search found an unrelated Android task app named FryDay; no legal exclusivity is claimed. Physical-device battery, travel, accessibility, Lock Screen/Dynamic Island, and real widget-scheduling checks remain distinct from automated tests and build success. Territory selection and any required trader-status declaration must reflect the owner's actual circumstances.

## Weather service check — September 20, 2026

The current free app has no advertising, subscriptions, paid features, or promotional commercial use. This matches Open-Meteo's stated non-commercial examples. Its free tier is limited to fewer than 10,000 calls per day, 5,000 per hour, 600 per minute, and the displayed monthly limit is 300,000. These are service limits, not a guaranteed allowance for each installed copy. Reassess service capacity before a large rollout or any monetization; never embed a paid service secret in the public client. Source: https://open-meteo.com/en/terms

The weather source and CC BY 4.0 attribution appear in the app; widget and Live Activity UV labels name Open-Meteo. The methodology describes interpolation.

## App Store Connect preparation — September 20, 2026

Apple app ID: `6814111734`. Approved name, subtitle, Weather / Health & Fitness categories, version 1.0.0 description, keywords, support/marketing URLs, copyright, review notes, and manual release selection are saved. The public privacy policy URL is saved. The privacy questionnaire is prepared as precise location for App Functionality, not linked to identity, with no tracking; publication awaits the owner's approval of Apple's final attestation. No review contact, age rating, pricing/territory selection, or trader declaration has been invented.

TestFlight internal group: `Fry Day Internal` (`50519082-fc5c-49df-a3dd-0bb96e09b94b`), with the owner as its only tester and automatic distribution disabled. The corrected 1.0.0 (1) upload succeeded and processing completed. Build ID: `5de4f643-2c53-4420-9454-5eb4d16aaad7`. The build is assigned to the internal group and What to Test instructions are saved. Group build status is `Testing`; owner tester status is `Invited` (September 20, 2026, 1:30 AM PDT). This does not establish physical installation or a completed device test.

Build 2 removes notification scheduling and reminder controls at the owner's request, and restores a non-scrolling home screen with compact spacing on shorter devices. The description, keywords, review notes, and subtitle in App Store Connect now reflect build 2. Owner-provided review contact details were entered directly in App Store Connect, not copied into the public repository.

TestFlight 1.0.0 (2) completed processing and shows Testing in Fry Day Internal. Build ID: `9776da65-1f2e-44cd-ad47-09122c4835a9`. Testing notes describe the single-page layout and automatic Live Activity without notifications.

TestFlight 1.0.0 (3) restores the original Sun Day card proportions and moves added footer details into How It Works. Upload and processing completed, release notes are saved, and Testing status is verified in the existing Fry Day Internal group. Build ID: `7c96f4ae-3e59-4a4a-8fbf-4d12af2bdc38`. No public App Store submission was made.

TestFlight 1.0.0 (4) completed processing and shows Testing in Fry Day Internal. Build ID: `9a88bb88-215b-4b5d-a0cb-832a44dc093e`. Notes explain the best-effort exposure warning, forecast changes, notification permissions, cancellation, and device checks. Draft App Store description and review notes were saved with these changes. No public review submission was made.

## Build 5 Health export update

The owner authorized optional export to dietary Vitamin D after build 4. Build 5 is now Testing in Fry Day Internal, with saved testing notes (build ID `b0d89f0e-dfd9-4878-b133-b588cfdc8e78`). The App Store description and review notes now disclose optional export and the dietary-category mismatch. Three approved screenshots are uploaded in home, Live Activity, history order. The age rating questionnaire calculates 16+ with regional and older-OS variations. Third-party content rights are declared based on the retained upstream license and attributed weather data. Privacy publication, free price setup, territories/trader information, medical-device declaration, physical checks, and public review submission remain.

TestFlight 1.0.0 (7) completed processing September 25, 2026. The burn-limit correction testing notes are saved, and Fry Day Internal shows Testing with one owner tester. Build ID: `5b9612f5-9af3-454f-b92b-9c1fdea14ba7`. No App Review reply or replacement submission was made.

## Build 8 upload — December 12, 2026

Uploaded Build `1.0.0 (8)` from `/tmp/FryDay-1.0.0-8.xcarchive` to App Store Connect (`method=app-store-connect`, `destination=upload`, `manageAppVersionAndBuildNumber=false`). Upload succeeded with zero ITMS errors (non-blocking iOS 27 SDK April 2027 reminder only) and entered Apple processing. Processing completion, `Fry Day Internal` group assignment, Build 8 screenshot replacement, physical-device recording/checks, and App Review submission remain to complete in App Store Connect.
