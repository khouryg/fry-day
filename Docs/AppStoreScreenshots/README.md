# App Store screenshots

Three portrait PNGs at 1284 × 2778 (RGB, no alpha) for the 6.5-inch iPhone screenshot slot, plus one 13-inch iPad JPEG at 2064 × 2752 (RGB, no alpha):

1. `01-home.png` — Build 8 local UV overview (captured on iPhone 17 Pro / iOS 26.5 in San Diego with `EST. BURN LIMIT`, `MAX UVI`, `SUNRISE`, `SUNSET`, clouds, and location).
2. `02-live-activity.png` — running session on the Lock Screen (`Fry Day` Live Activity timer and `End` pill).
3. `03-history.png` — locally saved session history with optional Apple Health export callout in the unused lower area.
4. `ipad-13-home.jpg` — Build 8 13-inch iPad Pro (M5) home screen in San Diego (`2064 × 2752`, replacing the superseded Build 6 Sydney capture).

`preview.png` is a contact sheet for review, not an upload asset. `raw/` contains unchanged simulator captures (`1206 × 2622`) with clean `09:41` status bars and simulated public locations (`San Diego` for Build 8 home/iPad; simulator test records for history/Live Activity). Promotional copy sits outside the app screen (except the Apple Health promotional overlay in the empty dark bottom region of `03-history.png`).

Regenerate framed iPhone PNGs on macOS using:

```sh
swift Docs/AppStoreScreenshots/render.swift "/Users/gk/Documents/ChatGPT/Fry Day/Docs/AppStoreScreenshots"
```

The renderer uses AppKit and CoreText with no external packages and outputs opaque RGB PNGs (`hasAlpha: no`). Updated December 12, 2026 for Build `1.0.0 (8)`.
