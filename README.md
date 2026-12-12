# Fry Day

An independent, free continuation of [Sun Day](https://github.com/jackjackbits/sunday), originally released by jackjackbits and contributors under the [Unlicense](LICENSE).

Fry Day helps you remember an outdoor sun session with a Lock Screen / Dynamic Island Live Activity. Sessions and editable end times are saved on-device. The app also shows timestamped UV forecasts and optional modeled vitamin D estimates.

## Build

Requires Xcode 15 or newer, iOS 17+, and XcodeGen. Development is currently verified with Xcode 26.6.

```sh
xcodegen generate
open FryDay.xcodeproj
```

Choose your development team in Xcode. Register `com.khouryg.fryday`, `com.khouryg.fryday.widget`, and `group.com.khouryg.fryday` with that team before device signing. Set a different identifier prefix throughout the project if you are publishing your own derivative. The configured team is the Fry Day maintainer’s team; choose your own team when building a separate derivative.

```sh
swift test
xcodebuild -project FryDay.xcodeproj -scheme FryDay -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

The Swift package runs deterministic exposure/persistence regression tests on macOS. The same tests also run in the iOS test target. Generated Xcode projects are ignored; `project.yml` owns settings, resources, plists, and versioning. Fry Day uses an original frying-pan/sun-egg icon. Its approved master is `Docs/Branding/fryday-icon-master.png`; `Scripts/render-icon.swift` packages it as an opaque 1024-pixel app icon. `Docs/AppIcon.svg` is an archived earlier concept.

## What changed

- Persistent sessions survive suspension, termination, and midnight; completed history is independent of Health permissions. Incremental in-memory calculations preserve the original estimates while avoiding repeated processing of elapsed exposure.
- Live Activity elapsed timer and End link; optional notification permission enables a best-effort forecast-based exposure warning without blocking tracking.
- Corrected end times recalculate the interval. UV forecast gaps are excluded instead of filled with invented values.
- Timestamped weather requests, bounded cache, explicit offline state, and no moon-service dependency. Fresh forecasts are reused across launches; automatic requests run about every five minutes during an active session or ten minutes while idle, with exponential failure backoff and connectivity recovery.
- The original widget advances UV from forecast timelines every 15 minutes; network refreshes are throttled to roughly three hours, with retry throttling and explicit forecast age.
- Session history remains local and usable without Health access. Optional Health access can read available age and skin type, and with separate opt-in and write permission can export modeled sun-derived estimates to Health's dietary Vitamin D category with the mismatch disclosed and stable sync identifiers.
- Original simple UI and time-of-day gradients retained, with Fry Day branding, a home screen that fits without scrolling, and accurate save/estimate wording.
- Bundled icon/launch resources, privacy manifests, and privacy/support links.

## Estimates and privacy

The inherited exposure formula is **not clinically validated** and does not measure vitamin D production or a safe exposure duration. See [methodology](METHODOLOGY.md).

See the [privacy policy](PRIVACY.md), [attributions](ATTRIBUTIONS.md), and [release checklist](Docs/ReleaseReadiness.md). No analytics, advertising, accounts, or app-operated backend is included.
