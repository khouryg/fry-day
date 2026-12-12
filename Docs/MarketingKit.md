# Fry Day — Marketing & App Store Launch Kit

Ready-to-use copy for App Store Connect, TestFlight, screenshots, Product Hunt, Hacker News, Reddit, social channels, GitHub Releases, and user support. Every line follows Fry Day's positioning and compliance guardrails: **free, open source, private, ad-free, and transparent about unvalidated exposure estimates**.

---

## 1. Brand Positioning & Messaging Guardrails

- **App Store Listing Name:** `Fry Day: Sun & UV Timer` (23/30 chars)
- **Installed Display Name:** `Fry Day`
- **Category:** Weather (Primary) / Health & Fitness (Secondary)
- **Price & Monetization:** Free forever. No ads, no subscriptions, no in-app purchases, no accounts, no analytics SDKs.
- **Provenance:** Independent, open-source continuation of Sun Day (`jackjackbits/sunday`, Unlicense), with weather forecasts by Open-Meteo (CC BY 4.0).

### Messaging Do's & Don'ts
| Always say | Never say |
|---|---|
| "Modeled vitamin D estimates" / "estimated burn limit at current UV" | "Measures your vitamin D" / "tracks vitamin D blood levels" |
| "Best-effort forecast-based exposure warning" | "Prevents sunburn" / "guaranteed safe sun time" |
| "Optional export to Health's dietary Vitamin D category (disclosed)" | "Syncs clinically measured vitamin D to Apple Health" |
| "Independent continuation of the open-source Sun Day app" | "Official Sun Day 2" / "endorsed by Sun Day authors" |
| "Sends coordinates to Open-Meteo for local forecasts; no app-operated backend" | "Location never leaves your device" |

---

## 2. Taglines & Elevator Pitches

### Short Taglines
- **Primary:** *See the UV. Time the sun. Keep it simple.*
- **Playful (matches the sun-egg pan icon):** *Don't get fried. Time your time in the sun.*
- **Utility-focused:** *Live UV forecasts, Lock Screen sun timer, zero clutter.*
- **Privacy-focused:** *Free, open-source UV forecast and sun timer—no ads, no accounts, no tracking.*

### 25-Word Pitch
Fry Day is a free, open-source iPhone UV forecast and outdoor session timer with Lock Screen Live Activities, Home Screen widgets, local history, and optional Apple Health export.

### 75-Word Pitch
Fry Day gives you a calm, single-screen view of your local UV Index, daily peak UV, sunrise/sunset, and current-UV burn-limit estimate. Start a session in one tap to keep an elapsed timer and End button on your Lock Screen and Dynamic Island, with best-effort exposure warnings that adapt to hourly Open-Meteo forecasts. Sessions stay private on your device—with editable end times, manual logging, and optional export of modeled vitamin D estimates to Apple Health. Free, ad-free, and open source.

---

## 3. App Store Connect Copy-Paste Pack

### Core Fields (Character-Verified)
- **Name (23/30):** `Fry Day: Sun & UV Timer`
- **Subtitle — ASO Recommended (27/30):** `Local UV Forecast & Tracker`
  *(Alternative — already saved in ASC, 27/30: `UV forecast & session timer`)*
- **Promotional Text (163/170):**
  > See local UV forecasts, follow your outdoor timer from the Lock Screen, and save modeled vitamin D estimates locally or to Apple Health—free, private, and ad-free.
- **Keywords (96/100 — paired with `Local UV Forecast & Tracker`):**
  ```
  index,outdoors,vitamin d,exposure,live activity,weather,skin,sunscreen,burn,health,spf,widget,log
  ```
  *(If keeping `UV forecast & session timer`, use 97/100: `index,outdoors,vitamin d,exposure,live activity,weather,skin,sunscreen,burn,health,tracker,widget`)*
- **Copyright:** `2026 George Khoury`
- **Support URL:** `https://github.com/khouryg/fry-day/issues`
- **Marketing URL:** `https://github.com/khouryg/fry-day`
- **Privacy Policy URL:** `https://github.com/khouryg/fry-day/blob/main/PRIVACY.md`

### Full App Store Description (2,667 / 4,000 chars)
```text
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
```

### App Store Connect Questionnaire Matrix
| Section | Setting |
|---|---|
| **Pricing & Availability** | Free (`$0.00`). Manual release after approval. Start U.S.-only (add EU later once trader declaration is completed). |
| **App Privacy — Data Collected** | **Precise Location** → *App Functionality* → **Not linked to user identity** → **Not used for tracking**. *(Coordinates are sent to Open-Meteo for forecasts; Apple Health data stays on-device / inside Apple Health and is not collected by the developer.)* |
| **Export Compliance** | `ITSAppUsesNonExemptEncryption = NO` (standard Apple HTTPS/TLS and OS file protection only). |
| **Regulated Medical Device** | **No** (personal weather and outdoor-session timer; unvalidated model limitations explicitly disclosed). |
| **Third-Party Content Rights** | **Yes** — retains upstream Sun Day Unlicense attribution and Open-Meteo CC BY 4.0 attribution. |
| **Age Rating** | Answer questionnaire truthfully (previously calculated 16+; no user-generated content, no ads, no gambling, no web browser). |

### TestFlight "What to Test" — Build 1.0.0 (8)
```text
Build 8 includes the current-UV burn-limit fix plus a full stability and polish pass:

• Launch screen now displays FRY DAY (replacing the legacy SUN DAY label).
• Lock Screen Live Activity text is now legible in both Light Mode and Dark Mode; Dynamic Island compact timer no longer truncates past 1 hour.
• Changing clothing, sunscreen, or skin type after relaunching an active session preserves forecast coverage.
• Ending a session from the Lock Screen or widget works cleanly even when another sheet (like How It Works) is open.
• Session Completion sheet now scrolls on smaller screens and shows the start date on overnight sessions.
• Fixed false "Seasonal UV" banner before weather loads, false offline state on fresh cache launch, and tomorrow labels on cached forecasts.
• Exposure warnings can now schedule normally after refreshing from a limited-coverage notice.
• How It Works always includes a Refresh UV data button and refreshes Apple Health authorization state on return.

Please test on a real iPhone during daylight (UV > 0): start a session, check the Lock Screen Live Activity in Light Mode, tap End from the Lock Screen, adjust the end time and save, test optional Health export from history, and check small/medium Home Screen widgets.
```

---

## 4. App Store Screenshot Assets (Rendered & Verified for Build 8)

> **Ready to upload:** `Docs/AppStoreScreenshots/01-home.png`, `02-live-activity.png`, `03-history.png` (`1284 × 2778`, opaque RGB PNG), and `ipad-13-home.jpg` (`2064 × 2752`, opaque RGB JPEG) have been refreshed from Build 8 (San Diego, bright daylight gradient, accurate `EST. BURN LIMIT`, clean `09:41` status bar) and verified via `sips` (`hasAlpha: no`) and visual inspection. Review the contact sheet at `Docs/AppStoreScreenshots/preview.png` (do not upload `preview.png`).

### Recommended 5-Screenshot Sequence (6.9" / 6.5" iPhone)
| # | Screen to Capture (Build 8) | Headline | Subheadline |
|---|---|---|---|
| **1** | Home screen during daylight (real local UV ~5–7, showing `EST. BURN LIMIT`, `MAX UVI`, `SUNRISE`, `SUNSET`, clean sky gradient) | **Check local UV.**<br>**Time the sun.** | Live forecasts and modeled exposure estimates at a glance. |
| **2** | Lock Screen showing running Live Activity (capture in Light or Dark Mode—both now crisp) | **Your session.**<br>**At a glance.** | Follow your timer and end right from the Lock Screen. |
| **3** | Home Screen with Medium & Small Fry Day widgets | **UV right on**<br>**your Home Screen.** | Gentle forecast timelines that keep advancing offline. |
| **4** | Session Completion sheet (showing editable end time and estimated IU) | **Forgot to stop?**<br>**Fix it in seconds.** | Adjust your end time and recalculate automatically. |
| **5** | Session History (real saved sessions, clean bottom area + optional Apple Health caption above frame) | **Private history.**<br>**Optional Apple Health.** | Stored locally on-device—export estimates only if you opt in. |

*(If keeping the 3-screenshot `render.swift` flow, replace `raw/01-home.png`, `raw/02-live-activity.png`, and `raw/03-history.png` with Build 8 captures, and replace `ipad-13-home.jpg` with a Build 8 capture using a matching local timezone so `EST. BURN LIMIT`, `SUNRISE`, and `SUNSET` look accurate.)*

---

## 5. Launch & Social Marketing Copy

### Show HN / Hacker News
- **Title:** `Show HN: Fry Day – Free, open-source iOS UV forecast and sun timer (Sun Day fork)`
- **Body:**
  > I've been maintaining **Fry Day**, a free, open-source iOS continuation of the Unlicense-licensed Sun Day app (`jackjackbits/sunday`).
  >
  > I wanted a simple single-screen UV forecast and outdoor session timer without accounts, subscriptions, ads, or analytics—while fixing a bunch of real-world bugs I ran into when using it daily:
  >
  > - **Persistent sessions** stored atomically in a single local JSON file (backup-excluded, iOS file-protected) that survive app termination, midnight rollovers, and editable end times without re-writing past segments.
  > - **Automatic Lock Screen & Dynamic Island Live Activities** with an elapsed timer and `fryday://end` deep link.
  > - **Gentle WidgetKit updates** powered by Open-Meteo epoch-timestamp forecasts that step forward every 15 minutes from cache and throttle network refreshes to ~3 hours with retry backoff—no background GPS tracking.
  > - **Best-effort local exposure warnings** that integrate changing hourly UV analytically rather than assuming UV stays flat.
  > - **Optional Apple Health integration**, split cleanly into profile import (age + Fitzpatrick skin type) and an opt-in export of modeled vitamin D estimates to Health's dietary Vitamin D category (with explicit mismatch disclosures and `HKMetadataKeySyncIdentifier` deduplication).
  >
  > One deliberate choice: Fry Day retains Sun Day's inherited vitamin D and current-UV burn-limit formulas for v1.0, and states everywhere—in the UI, methodology doc, and App Store listing—that they are unvalidated modeled estimates, not clinical measurements or safe-exposure guarantees.
  >
  > App Store: [LINK]
  > Source & Methodology (Unlicense): https://github.com/khouryg/fry-day
  >
  > Happy to answer questions about SwiftUI / WidgetKit / ActivityKit / Open-Meteo tradeoffs or the exposure math.

### Product Hunt
- **Name:** `Fry Day: Sun & UV Timer`
- **Tagline (57/60 chars):** `Free, private UV forecast & Lock Screen sun timer for iOS`
- **Description (254/260 chars):** `Check your local UV Index, time outdoor sessions from your Lock Screen and Dynamic Island, and save modeled vitamin D estimates locally or to Apple Health. Battery-friendly Open-Meteo widgets, editable end times, zero ads, no accounts, and open source.`
- **Maker Comment:**
  > Hey Product Hunt! I built **Fry Day** as a free, independent open-source continuation of Sun Day because I wanted a clean, single-screen UV & outdoor timer that respects battery life and privacy.
  >
  > Highlights:
  > - **Single-screen simplicity:** Time-of-day sky gradients, live UV Index, daily peak, sunrise/sunset, cloud cover, and current-UV burn-limit estimate.
  > - **Lock Screen & Dynamic Island Live Activities:** Start once and forget about keeping the app open.
  > - **Editable end times & past-exposure logging:** Forgot to hit End when you walked inside? Roll back the wheel and the interval recalculates cleanly.
  > - **Optional Apple Health + local-first history:** Works 100% locally without Health, or opt in to export modeled estimates with clear labeling.
  > - **Honest about science:** Vitamin D and burn-limit figures are modeled estimates, not medical measurements or burn-prevention guarantees.
  >
  > Free forever, no accounts, no tracking, open source on GitHub: https://github.com/khouryg/fry-day. Would love your feedback!

### Reddit (`r/iosapps` / `r/SideProject`)
- **Title:** `[Free & Open Source] Fry Day: Sun & UV Timer — Local UV forecasts, Lock Screen Live Activities, widgets, and optional Apple Health export (no ads, no accounts)`
- **Body:**
  > I just launched **Fry Day: Sun & UV Timer** for iPhone (iOS 17+)—a free, open-source continuation of Sun Day with zero ads, zero subscriptions, and zero analytics.
  >
  > **What it does:**
  > - Single-screen dashboard with Open-Meteo local UV Index, max UV, sunrise/sunset, clouds, and altitude
  > - Automatic Lock Screen & Dynamic Island Live Activity timer with an End button
  > - Small & medium Home Screen widgets that advance through cached hourly forecasts every 15 minutes (no background GPS)
  > - Editable end times if you forget to stop your session, plus logging past sun exposure from earlier today
  > - Best-effort local exposure warning notifications that adjust for changing hourly UV
  > - Local session history + optional Apple Health import (age/skin type) and opt-in vitamin D estimate export
  >
  > *Quick note on transparency:* Vitamin D and burn-limit numbers use an inherited UV formula and are clearly labeled as unvalidated modeled estimates—not medical advice or guaranteed burn prevention.
  >
  > App Store: [LINK]
  > GitHub (Unlicense): https://github.com/khouryg/fry-day

### Short Social Posts (X / Threads / Bluesky / Mastodon)
- **Launch Post (252 chars):**
  > Fry Day: Sun & UV Timer is live on iPhone 🍳☀️
  >
  > • Local Open-Meteo UV forecasts & offline-friendly widgets
  > • Automatic Lock Screen + Dynamic Island session timer
  > • Editable end times & local history
  > • Optional Apple Health export
  >
  > Free. No ads. No accounts. Open source.
  > [APP STORE LINK]
- **Follow-up / Privacy Post (219 chars):**
  > Why I kept Fry Day completely free and open source: a UV forecast and sun timer shouldn't require an account, a $4.99/mo subscription, or ad trackers. Sessions live in a local file on your iPhone.
  > https://github.com/khouryg/fry-day

### GitHub Release Notes (`v1.0.0`)
```markdown
## Fry Day 1.0.0

First public release of **Fry Day: Sun & UV Timer**—a free, independent continuation of [Sun Day](https://github.com/jackjackbits/sunday) (Unlicense).

### Highlights
- Local UV forecasts from Open-Meteo (CC BY 4.0) with epoch timestamps, hourly cloud cover interpolation, and offline-resilient caching.
- Persistent outdoor sessions stored atomically on-device with editable end times, past-exposure logging, and midnight rollover support.
- Automatic Lock Screen and Dynamic Island Live Activities (readable in both Light and Dark Mode) with elapsed timer and quick `End` deep link.
- Gentle small and medium Home Screen widgets stepping through cached forecasts every 15 minutes with ~3-hour network refresh throttling.
- Optional best-effort local exposure warnings integrating changing hourly UV forecasts.
- Optional Apple Health profile import (age & Fitzpatrick skin type) and separate opt-in export of modeled vitamin D estimates to Health's dietary Vitamin D category using stable `HKMetadataKeySyncIdentifier` deduplication.

### Disclosure
Modeled vitamin D and burn-limit outputs use an inherited formula that has not been clinically validated and must not be relied on as medical advice or guaranteed sunburn prevention. See [METHODOLOGY.md](METHODOLOGY.md) and [PRIVACY.md](PRIVACY.md).
```

---

## 6. Support & FAQ Snippets

- **Why does Apple Health export save to "Dietary Vitamin D"?**
  Apple Health does not provide a separate category for sun-synthesized vitamin D. When you explicitly opt in, Fry Day writes modeled estimates to Health's dietary Vitamin D category (converting `1 IU = 0.025 µg`) with metadata marking them as sun-exposure estimates rather than food or supplements. Health may combine them with food/supplement logs. Export is off by default and never required for local history.
- **Why doesn't choosing sunscreen extend my burn-limit estimate or warning time?**
  Real-world sunscreen protection varies dramatically with application thickness, sweat, water, and reapplication. To avoid giving a false sense of security, neither the current-UV burn-limit display nor the exposure warning extends duration for sunscreen.
- **Why is the Begin button disabled ("No UV available")?**
  Sessions require a fresh local forecast with UV > 0 so exposure math never invents values at night or from missing weather data. Tap the **FRY DAY** header → **Refresh UV data** if your forecast is stale or you just regained connectivity.
- **Does Fry Day track my location in the background?**
  No. Location is only used while the app is active (`When In Use`). Widgets refresh from the last cached coordinates roughly every 3 hours without polling GPS.
