# Guideline 2.1 — information response

Draft updated for version `1.0.0 (8)` (replacing submitted build `1.0.0 (6)`). Do not send until the physical-device screen recording and testing details below are completed. Paste the completed numbered response into both the App Review reply and App Store Connect → App Review Information → Notes.

---

## Response draft

Thank you for reviewing Fry Day: Sun & UV Timer. Please find the requested information below.

1. **Physical-device demonstration and testing**

   Recording: [ADD ACCESSIBLE RECORDING LINK OR ATTACHMENT NAME]. Recorded on [DEVICE, e.g., iPhone 16 Pro], running [iOS VERSION, e.g., iOS 26.5], using version `1.0.0 (8)`. The recording begins from the Home Screen, launches Fry Day, and demonstrates its typical user flow including UV loading, starting an outdoor session with its automatic Live Activity, ending and saving the session with an adjusted end time, viewing session history, and optional Apple Health settings. Physical-device testing performed: [ADD ACTUAL DEVICES, OS VERSIONS, AND RESULTS].

2. **Purpose and audience**

   Fry Day is a free UV forecast and outdoor-session timer for iPhone users who want to check local UV conditions and keep a personal log of time outdoors. It offers a single-screen UV dashboard, an automatic Lock Screen / Dynamic Island Live Activity timer, Home Screen widgets, local session history with editable end times, manual past-exposure logging, best-effort exposure warnings, and optional Apple Health integration. It has no user accounts, advertising, subscriptions, in-app purchases, or user-generated content sharing.

   Vitamin D and current-UV burn-limit figures are inherited model estimates, not clinical measurements or validated medical predictions. The app is not intended to diagnose, treat, or prevent any medical condition or determine a safe duration of sun exposure. Best-effort exposure warnings are forecast-based estimates and do not guarantee sunburn prevention. These limitations are disclosed prominently inside the app, in our public methodology document, and in the App Store listing.

3. **Setup and access**

   No credentials, login, sample data, or payment are required. Launch Fry Day, allow When-In-Use location permission, and connect to the internet to fetch the local UV forecast. Select clothing, sunscreen, and Fitzpatrick skin type on the main screen. Tap **Begin** during daylight (when local forecast UV is greater than zero) to start a session, then **End** (in-app or via the Lock Screen Live Activity) to review, optionally adjust the end time, and save. There is no simulated review mode; forecasts and timers use live data.

   Tap the **FRY DAY** header to open **How It Works**, which contains forecast update time, manual **Refresh UV data**, **Saved sessions** history, methodology/privacy links, and optional Apple Health controls. Local session history works independently without Health access. Health profile import (age and skin type) and optional dietary Vitamin D export request separate permissions; the dietary-category mismatch and potential aggregation with food/supplements are explicitly disclosed in the permission prompt, UI, and listing.

   Starting a session automatically creates a Live Activity when supported and permitted, and requests optional notification permission for the local best-effort exposure warning (declining notifications does not block tracking). Small and medium Home Screen widgets can be added via the standard iOS widget gallery.

4. **External services and platforms**

   Open-Meteo (`https://api.open-meteo.com/v1/forecast`) supplies hourly UV and cloud-cover forecasts using the device's coordinates. Apple Core Location provides location and reverse-geocoded place names. Optional Apple HealthKit reads age/skin type and exports completed session estimates when opted in. Apple WidgetKit, ActivityKit, and local `UNUserNotificationCenter` notifications power widgets, Live Activities, and local warnings. GitHub hosts the open-source repository, support issues, privacy policy, and methodology links. Fry Day uses no developer-operated backend, authentication service, payment processor, analytics SDK, ad network, or AI service.

5. **Regional behavior**

   Fry Day does not intentionally restrict or vary functionality by region. Forecasts, seasonal UV notices, and sunrise/sunset times naturally vary by user location, time, and weather. The interface is in English. Initial App Store release is U.S.-only; forecast coverage and platform features depend on Open-Meteo availability and iOS capabilities.

6. **Third-party material and intended use**

   Fry Day is a free, independent continuation of the open-source Sun Day project (`jackjackbits/sunday`) and retains its Unlicense dedication and attribution:
   - License: https://github.com/khouryg/fry-day/blob/main/LICENSE
   - Attribution: https://github.com/khouryg/fry-day/blob/main/ATTRIBUTIONS.md
   - Original project: https://github.com/jackjackbits/sunday
   - Methodology & limitations: https://github.com/khouryg/fry-day/blob/main/METHODOLOGY.md

   Open-Meteo forecast data is attributed in the app, widgets, and Live Activity under CC BY 4.0. Fry Day is a personal weather and outdoor-session utility, not a regulated medical device.

---

## 90-Second Physical-Device Demo Recording Script (Not part of the reply)

Apple specifically requested a **real physical iPhone screen recording** (not a simulator capture). Record during daylight when local forecast UV > 0:

1. **0:00–0:10 — Launch from Home Screen:** Start iOS Screen Recording on the Home Screen (ideally with a Fry Day widget visible). Tap the **Fry Day** frying-pan/sun-egg icon to show the `FRY DAY` launch screen and main dashboard loading local UV, `EST. BURN LIMIT`, `MAX UVI`, `SUNRISE`, `SUNSET`, clouds, and location.
2. **0:10–0:20 — Controls:** Tap **Clothing**, **Sunscreen**, or **Skin Type** to show immediate recalculation of `POTENTIAL` and `EST. BURN LIMIT`.
3. **0:20–0:35 — Start Session & Live Activity:** Tap **Begin** (accept notification prompt if shown). Lock the iPhone (or swipe down Notification Center) to clearly show the **Fry Day** Lock Screen Live Activity ticking with the orange **End** button.
4. **0:35–0:55 — End via Live Activity & Save:** Tap **End** on the Lock Screen Live Activity to jump straight into the **Session Complete** sheet. Nudge the End Time wheel slightly, then tap **Save Session** and show `TODAY` updating on the main screen.
5. **0:55–1:15 — How It Works, History & Health:** Tap the **FRY DAY** header to open **How It Works**, scroll slowly past the limitations/disclosures and **Refresh UV data**, tap **Saved sessions** to show the newly saved local session, then return and show the optional **Apple Health** toggle (without exposing unrelated personal Health records).
6. **1:15–1:25 — Optional Manual Log:** Return to the main screen, briefly open the clock button (**Log Past Exposure**) to show the time pickers and Cancel out cleanly.

Upload the `.mp4`/`.mov` directly as an attachment in App Store Connect Resolution Center (or via an unrestricted public link requiring no sign-in), replace the three `[BRACKETED]` placeholders above, and paste into both the Resolution Center reply and App Review Information → Notes.
