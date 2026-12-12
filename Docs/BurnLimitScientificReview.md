# Burn-limit scientific review

Reviewed September 25, 2026. Scope: the burn-limit card and exposure warning in build 7, not the vitamin D model. This is a source and literature review, not clinical validation. No application behavior was changed.

## Assessment

The inverse relationship between UV intensity and time to a fixed dose is physically sound. The inherited six skin-type constants are not adequately substantiated as individual burn thresholds. Several imply substantially greater doses than a published reference table. Matching Sun Day verifies implementation consistency, not scientific accuracy.

## Implementation and units

`Sources/Models/ExposureSession.swift` uses K = [150, 250, 425, 600, 850, 1100] minutes at UVI 1 for types I–VI. The card computes K/UVI using unrounded current forecast UV. It assumes unchanged UV throughout the resulting duration and does not subtract prior exposure. Sunscreen, clothing, and age do not affect this burn-time calculation.

The CIE definition gives UVI = 40 × erythemally weighted irradiance in W/m². Thus irradiance = 0.025 × UVI, and one minute supplies 1.5 × UVI J/m². For a reference dose D, the correct dimensional equation is:

`time_minutes = D_J_per_m2 / (1.5 × UVI)`

For changing UV, modeled ambient dose is `0.025 × integral(UVI(t) dt_seconds)`. One standard erythema dose (SED) is 100 J/m². These are erythemally weighted quantities, not unweighted UVB or UVA energy. [CIE UVI definition](https://cie.co.at/eilvterm/17-26-073), [CIE SED definition](https://cie.co.at/eilv/1255).

The app is therefore equivalent to choosing D = 1.5 × K. Its units are internally consistent if K really is minutes at UVI 1; the code is not demonstrably missing a conversion factor. Changing to another table would be a change of assumptions, not merely a units fix.

| Skin type | Current K (min at UVI 1) | Implied dose (J/m²) | Implied SED | Reference dose (J/m²) |
|---|---:|---:|---:|---:|
| I | 150 | 225 | 2.25 | 200 |
| II | 250 | 375 | 3.75 | 250 |
| III | 425 | 637.5 | 6.375 | 350 |
| IV | 600 | 900 | 9 | 450 |
| V | 850 | 1275 | 12.75 | 800 |
| VI | 1100 | 1650 | 16.5 | >1000 |

Comparison source: [German UV Protection Ordinance, Annex 1](https://www.gesetze-im-internet.de/uvsv/anlage_1.html). This is a reference table in the artificial-UV context, not a universally correct outdoor dose prescription. Its own text cautions that skin-type assessment is approximate. The open-ended type-VI value cannot establish a precise overestimate ratio.

At UVI 5, the current app yields 50 minutes for type II and 85 for type III. Using the comparison doses yields 33.3 and 46.7 minutes. The current values are 50% and approximately 82% longer, respectively. That is a meaningful difference, although it does not establish either person's actual burn time.

## Evidence and uncertainties

The original repository's methodology describes the constants as real-world values adjusted for cooling and movement, but does not identify a study deriving this six-value table. Cooling is not a demonstrated justification for these multipliers; movement may alter dose to specific skin sites, but the app does not measure that. WHO distinguishes UV injury from the sun's heating effect. [WHO/WMO/UNEP/ICNIRP guide, printed p. 10](https://www.temis.nl/uvradiation/info/guides/UVIGuide.pdf).

MED is an observed biological endpoint, not a universal physical unit. CIE identifies dependence on skin site, pigmentation, previous exposure, experimental conditions, and assessment. A skin-type lookup cannot resolve those variables. [CIE MED/SED review](https://www.cie.co.at/publications/standard-erythema-dose-review).

A 2024 study of 14 subjects measured visual MED averaging 300.14 ± 84.16 J/m². Its small sample and measurement protocol do not establish replacement values for six phototypes, but illustrate variability that a single precise time conceals. [Lee et al., 2024](https://pubmed.ncbi.nlm.nih.gov/39595110/). Do not mix raw energy values from narrowband phototherapy, UVA, or unweighted UVB experiments with erythemally weighted solar doses.

At low UV near sunset, extrapolating the instantaneous rate for many hours is especially unrepresentative of future conditions. NIWA identifies this constant-UV assumption and uncertain skin response as reasons to prefer the UV Index. [NIWA](https://niwa.co.nz/atmosphere/uv-and-ozone/uv-index-information).

WHO's guide explicitly discourages reporting burn times because they can imply a safe exposure allowance. A redness endpoint is not a threshold below which all UV injury is absent. [WHO guide, printed p. 6](https://www.temis.nl/uvradiation/info/guides/UVIGuide.pdf).

## Notification-specific findings

The warning integrates changing forecast UV against these same assumed thresholds and triggers at a normalized dose of 1.0. The upstream code used 0.8 for its cumulative-exposure warning. Fry Day therefore has no advance margin relative to its own assumed threshold. Even restoring 0.8 would be a product precaution, not a scientifically validated prevention guarantee.

The warning preserves exposure inside one tracked session but does not carry completed-session exposure into the next session's warning budget. Ending and restarting tracking is not a biological reset. Neither the card nor warning measures actual dose on a person's exposed skin, and unknown exposure remains unknown. These limitations matter independently of coefficient choice.

## Recommended direction

Keep the original interface dimensions. Prefer UV conditions and accumulated modeled ambient dose over a claim of time until personal sunburn. If retaining a duration, describe it explicitly as a reference-dose estimate at current UV, give its assumptions in How It Works, and avoid minute-level certainty or multi-hour safe-time implications. Any threshold replacement should use an explicit, cited dose table in J/m² with uncertainty, rather than undocumented real-world inflation.

Treat exposure warnings as earlier prompts to check protection, not alarms at a supposed burn boundary. Review how recorded same-day sessions contribute without inventing a validated biological recovery model. Do not encourage deliberate burning to calibrate the app.

These are proposed changes for discussion; no model constants, notifications, UI, vitamin D calculations, or distributed build were changed by this review.
