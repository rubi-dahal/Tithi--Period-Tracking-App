# 🌙 Tithi: Period & Cycle Tracker

> A calm, privacy-first, AI-assisted period and cycle tracker for Android.
> Your data stays on your phone, encrypted. No account, no ads, no trackers.

| | |
|---|---|
| **App name** | Tithi |
| **Store title** | Tithi: Period & Cycle Tracker |
| **Package ID** | `com.tithi.periodtracker` |
| **Platform** | Android first (code kept iOS-ready) |
| **Status** | Phases 0–7 done: data layer, cycle engine, core UI (onboarding, Today, calendar, daily log, pain map, settings) and extended tracking (31 symptoms plus your own, wellbeing, fertility signs, products, medications, PMS/PMDD, condition and life-stage modes). Phase 5 adds insights with confidence levels, an irregular-cycle alert, reminders (period, fertile window, medication, product change) with discreet mode, a home-screen widget and a cycle-synced planner. Phase 6 adds on-device AI: a 7 KB personal prediction model (TFLite, with safe fallback), unusual-cycle detection, symptom and sleep/mood patterns, a mood and energy forecast and the opt-in "Ask Tithi" assistant. Phase 7 adds a doctor report PDF, encrypted backup and restore (Argon2id + AES-256-GCM), CSV export and a partner share by QR code or message, with only the fields you pick. On-device checks (encryption, 60 fps, notifications after reboot and time zone change, the widget) are waiting for the phone test. |
| **Version target** | v1.0, offline app with on-device AI |

> ⚠️ **Medical disclaimer.** Tithi is for information and self-tracking only. It does not diagnose, treat or prevent any condition. It is **not a method of contraception** and must not be used to prevent pregnancy. Always talk to a qualified health professional about your health.

---

## Contents

1. [What is Tithi?](#1-what-is-tithi)
2. [Features](#2-features)
3. [Privacy and security](#3-privacy-and-security)
4. [How the AI works](#4-how-the-ai-works)
5. [Design: the moon theme](#5-design-the-moon-theme)
6. [Tech stack](#6-tech-stack)
7. [Architecture](#7-architecture)
8. [Project structure](#8-project-structure)
9. [Data model](#9-data-model)
10. [Getting started (developers)](#10-getting-started-developers)
11. [Testing and quality](#11-testing-and-quality)
12. [Android permissions](#12-android-permissions)
13. [Google Play compliance](#13-google-play-compliance)
14. [Roadmap and build phases](#14-roadmap-and-build-phases)
15. [Optional cloud layer (v1.1+)](#15-optional-cloud-layer-v11)
16. [Key decisions](#16-key-decisions)
17. [Documentation index](#17-documentation-index)

---

## 1. What is Tithi?

*Tithi* (तिथि) means a **lunar day**. It is the unit of the traditional lunar calendar. The app uses the moon's phases as a gentle visual language for the phases of the menstrual cycle.

Tithi is made for women and **anyone who menstruates**, including people with irregular cycles, people with health conditions like PCOS or endometriosis, and people who are trying to conceive, pregnant, postpartum, or going through perimenopause or menopause.

It is built on three promises:

1. **The whole picture.** Not just period dates: symptoms, mood, energy, sleep, stress, medications, temperature and health conditions.
2. **It learns from *you*.** Predictions and insights come from your own history, on your own phone, and always explain *why*.
3. **Private by default.** Everything is stored on the device and encrypted. Nothing is sent anywhere unless you explicitly turn on an optional feature.

---

## 2. Features

### 2.1 Core tracking

| Feature | Details |
|---|---|
| Period | Start and end dates, flow intensity (spotting → very heavy) |
| Cycle prediction | Next period and fertile window shown as a **date range with a confidence level**, never a single "certain" date |
| Symptoms | Cramps, headache, bloating, acne, breast tenderness, nausea and more, plus **your own custom symptoms** |
| Wellbeing | Mood, energy, sleep (hours and quality), stress, libido |
| Fertility signs | Discharge / cervical mucus, basal body temperature (BBT), ovulation test results |
| Medications | Medications, supplements and birth control (pill, patch, ring, injection) with reminders |
| Notes | Free-text notes for any day |

### 2.2 Smart features

- **The Today card.** One card under the greeting shows your cycle day, the phase (a moon and its name) and **one next step**, chosen in this order:
  1. confirm a late period;
  2. log today, if you haven't;
  3. a medication due today ("Mark as taken");
  4. the phase tip.

  New users get a friendly "Add a period" start, and discreet mode uses neutral words.
- **"Is your period here?"** When a period is past its predicted range, Today asks, with four answers: *Yes, it started today*, *It started earlier*, *Not yet* (asks again in 2 days) and *Remind me tomorrow*.
  - **When it asks:** after the predicted range ends, plus your condition mode's grace days, plus a margin that widens with uncertainty (high confidence 0 days, medium 2, low or irregular 4).
  - **The calm info card:** at 7 days past the expected date (10 when unsure), with reasons a cycle can be late, a pregnancy-test and doctor suggestion, and a link to Ask Tithi.
  - **Never asked in** pregnancy, postpartum or menopause, or with a hormonal patch, ring or injection.
  - **The notification is optional** (off by default), at most once a day, and neutral in discreet mode.
- **Phase-based daily tips** for movement, food, focus and social energy, matched to your current phase.
- **Pattern detection.** For example: *"Your headaches usually start 2 days before your period (based on your last 6 cycles, confidence: Medium)."*
- **PMS / PMDD tracker** with severity scoring and a printable report.
- **Condition modes:** PCOS, endometriosis, fibroids, perimenopause and menopause, each with its own symptoms, tips and irregularity limits.
- **Life-stage modes:** tracking, trying to conceive, pregnancy, postpartum and perimenopause. During pregnancy and postpartum, predictions pause automatically.
- **Irregularity alerts** for missed periods, very heavy flow, and unusually short or long cycles, always with a gentle *"consider talking to a doctor"* note and **never a diagnosis**.
- **Pain map.** Tap a body diagram to log where it hurts and how much.
- **Product tracking.** Pad, tampon, cup, disc and period underwear counts, plus a change reminder.
- **Mood and energy forecast** that predicts your likely good and low days.
- **Cycle-synced planner** for scheduling workouts, meetings and events around your phases. The planner list shows only your plans. Inside the Add plan form, a soft note says when a day *may* fall in a predicted period or the fertile window; it never blocks saving.
- **Import period history (CSV).** Bring in past periods from another app's CSV export or from Tithi's own spreadsheet.
  - **Picking the file:** you choose it in Android's system file picker, so no storage permission is needed.
  - **Columns:** you say which column holds which date (Tithi's own export is set up automatically).
  - **Dates:** when a date like 03/04/2025 can be read two ways, Tithi asks, with a live preview.
  - **Before saving:** you see what will be added and which rows are skipped, and why.
  - **Safe merging:** existing periods are never changed; duplicates and overlaps are skipped.
  - **Undo:** *Undo last import* removes exactly what the import added; anything you edited since stays.
  - **Limits:** files up to 5 MB and 50,000 rows, read on the phone, never uploaded.
- **Doctor report.** A clean PDF of cycle history, symptoms, PMS/PMDD scores and irregularities.
- **Partner sharing (optional).** You choose exactly which fields to share, and the export is encrypted.
- **On-device assistant (optional).** Ask questions like *"Why is my cycle late?"* and get answers built from your own summarized data.

### 2.3 Everyday comfort

- Gentle, customizable reminders: period start, ovulation, pill time and product change.
- Home screen widget showing cycle day and phase. It shows neutral text in discreet mode.
- Dark mode, selectable color themes, large text, high contrast and screen reader (TalkBack) support.
- English and Nepali (more languages can be added later).
- Inclusive language throughout, which works for irregular cycles and non-binary users.
- **Logging a day takes under 10 seconds:** open the app, tap a flow chip, then save.
- **Gentle haptics and motion.** A light tap when you save a log, add a period, confirm "it started" or flip a switch (Settings → *Gentle vibrations* turns it off). The moon eases into today's shape, and screens fade in 250 ms. With Android's *Remove animations* or battery saver on, motion stops.

---

## 3. Privacy and security

Privacy is the core of the product, not an afterthought.

| Promise | How it is delivered |
|---|---|
| **Data stays on the device** | No server in v1.0. The app has no feature that needs the internet, and fonts and AI models are bundled. |
| **Encrypted at rest** | The database is encrypted with **SQLCipher (AES-256)**. The key is a random 256-bit value protected by the **Android Keystore**. |
| **No account** | Anonymous by design: no email, phone number or sign-up. |
| **No ads, no trackers** | No analytics SDKs, no advertising ID and no data selling, ever. |
| **App lock** | PIN and/or fingerprint/face unlock, with auto-lock after a chosen time. |
| **Discreet mode** | Neutral app icon option, neutral notification text and a neutral widget. |
| **Hidden in recents** | When the lock is on, the app's preview in the task switcher is hidden. Full screenshot blocking is an extra opt-in setting. |
| **One-tap delete** | Deletes the database, the encryption keys, backups and cached files. |
| **Your own backups** | Encrypted, password-protected backup file that you control (no cloud needed). |
| **Where files go** | Your logs live only in the encrypted database inside the app's private storage. A report, CSV or backup is saved where *you* choose in Android's own Save screen (for example Downloads), or handed to the share sheet. Tithi has no storage permission and keeps no copy. |

Android's automatic cloud backup is **turned off** for Tithi's data. A database restored to a new phone without its key could not be read, so you move data with Tithi's own encrypted backup instead.

---

## 4. How the AI works

Tithi's intelligence is built in **layers**. Each layer must match or beat the simple baseline, or the app quietly uses the baseline instead. All AI runs **on the phone**.

| Layer | What it does | How |
|---|---|---|
| **A. Baseline predictor** | Next period and fertile window as a date range | Weighted moving average of recent cycles, with a window that widens when your cycles vary more |
| **B. Personalized predictor** | Better accuracy for irregular cycles | A 7 KB on-device model (TensorFlow Lite) using your cycle history and the ovulation tests and temperature rises you log; symptoms, sleep and wearable data are planned for v1.1 |
| **C. Anomaly detection** | Flags unusual cycles or flow worth a doctor visit | Statistical thresholds (z-score / IQR) |
| **D. Pattern engine** | *"Symptom X tends to appear N days before your period"* | Lagged correlation and conditional frequency, with minimum-data rules |
| **E. Mood and energy forecast** | Predicts good and low days | Phase-aware regression on your past mood and energy logs |
| **F. Assistant** | Answers questions about your own data | On-device templates and rules (an optional cloud model comes later, opt-in only) |

### The rules every insight follows

- **Cold start is honest.** With fewer than 3 logged cycles, only the baseline is used, and the app says so.
- **Uncertainty is shown.** Predictions are ranges with a confidence label (**Low / Medium / High**).
- **Every insight explains itself**, e.g. *"Based on your last 6 cycles."*
- **Safe fallback.** If the model is missing, fails or isn't confident, the baseline answers instead.
- **No medical claims.** Insights are informational, never a diagnosis and never contraception.
- **Fairness is tested.** Models are evaluated separately on regular, irregular, PCOS-like, perimenopausal and short/long cycle profiles, not just "average 28-day" cycles.
- **Measured, not assumed.** Accuracy is reported as Mean Absolute Error (days) against the baseline for each profile.
- **Training uses synthetic data only.** No real user data is ever collected for training.

---

## 5. Design: the moon theme

### Cycle phases as moon phases

The whole app uses **one hue family** (tints and shades of a single colour) plus warm neutrals, so phases never rely on colour alone. Each phase has its own moon glyph and its name:

| Cycle phase | Moon |
|---|---|
| Menstrual | 🌑 New moon |
| Follicular | 🌒 Waxing crescent |
| Ovulatory | 🌕 Full moon |
| Luteal | 🌘 Waning crescent |

On the calendar, shape tells the days apart: a logged period day is a **filled disc**, a predicted period day a **dashed ring**, the fertile window a **dotted ring**, and today a **solid ring**. A grayscale test picture checks this. The moon on the home screen is drawn in code, so it stays sharp at any size and follows the theme. Its light grows and fades with your cycle day.

### Palettes

Three palettes, each in light and dark mode, chosen in **Settings → Appearance**:

| Palette | Primary (light) | Primary (dark) |
|---|---|---|
| **Dusty Rose** (default) | `#924756` | `#FFB2BE` |
| **Plum** | `#854A79` | `#F5B2E4` |
| **Lavender** | `#65568D` | `#D0BDFB` |

All three share warm neutrals: background `#FFF8F4` and cards `#FFFFFF` in light mode, background `#19120E` and text `#EAE1DC` in dark mode.

- Every colour, radius, spacing step, font and motion value is a design token in `lib/core/theme/tithi_tokens.dart`. The tonal ramps are generated by `tool/gen_tokens.py`, which also writes the Android colours, icons and widget layouts.
- A test checks that no screen uses a colour literal outside the theme.
- Another test checks every text and background pair in all six variants for at least **4.5:1 contrast** (WCAG AA), and borders and calendar markers for at least 3:1.
- Cards and sheets have 20–28 dp rounded corners and soft, low shadows.
- The home-screen widget follows the chosen palette. The launcher icon, splash screen and notification accent always use Dusty Rose, the brand colour.

### Logo

**Crescent Bloom:** a crescent moon ("Tithi" means lunar day) cradling a four-petal flower with a heart-shaped centre. It ships as an Android adaptive icon (background, foreground and monochrome layers for themed icons), the splash screen, the notification icon, the in-app header mark and a 512×512 Play Store icon (`docs/brand/`).

### Typography

- **Fraunces** (soft serif) for headings and the big cycle-day number.
- **Nunito** (soft, rounded) for all body and UI text.
- **Noto Sans Devanagari** for Nepali.

All fonts are bundled inside the app and never downloaded. Text is tested at 200% font size.

### UX principles

- Big tap targets (48dp or more), no long forms.
- Short onboarding you can skip: last period date, typical cycle length, then your goal.
- Material 3, smooth animations, clear empty states.

---

## 6. Tech stack

| Area | Choice |
|---|---|
| Language / UI | Flutter 3.50 (Dart 3.14, null-safe), Material 3 via the `material_ui` package |
| State management | Riverpod |
| Navigation | go_router |
| Database | Drift + SQLCipher. SQLCipher comes from `package:sqlite3` build hooks (`source: sqlcipher` in `pubspec.yaml`) |
| Key storage | flutter_secure_storage (Android Keystore) |
| Notifications | flutter_local_notifications |
| App lock | local_auth (biometrics) + PIN |
| Reports | pdf + printing |
| Home widget | home_widget |
| On-device ML | TensorFlow Lite |
| ML training | Python (scikit-learn / TensorFlow), synthetic data only |
| Testing | flutter_test, integration_test, mocktail |
| CI | GitHub Actions (analyze → test → build) |
| Localization | Flutter `gen-l10n` (ARB files): English and Nepali |

---

## 7. Architecture

Clean architecture, organized **by feature**. The core logic (cycle engine, AI and scoring) is **pure Dart**, with no Flutter in it. That makes it fast, fully testable and deterministic: the same data always gives the same prediction.

```
 PRESENTATION   Flutter screens & widgets · theme · translations · accessibility
      │
 STATE          Riverpod providers (today, current phase, prediction, logs)
      │
 DOMAIN         Pure Dart: CycleEngine (Layer A) · PredictionService (B → fallback A)
                Anomaly (C) · Patterns (D) · Forecast (E) · Assistant (F)
                PMS scoring · condition & life-stage rules · repository interfaces
      │                                   │
 DATA           Drift tables, DAOs,      PLATFORM   notifications · biometrics · widget
                migrations, repositories            PDF · TFLite · secure key storage
      │
 tithi.db  (SQLCipher-encrypted)  ◄── key protected by Android Keystore
```

**Design rules**

- **Dates, not timestamps.** Logs are stored by calendar day, so timezone and daylight-saving changes can never move a period by a day.
- **One prediction interface.** Every prediction returns `{date range, confidence, source, explanation}`. Screens don't need to know which AI layer produced it.
- **Facts are stored; conclusions are computed.** Only what you log is saved. Predictions and insights are recalculated from it.
- **A fake clock in tests**, so every date-based test is repeatable.

---

## 8. Project structure

```
tithi/
├── android/                  # Android host: widget provider, discreet-icon alias
├── assets/
│   ├── fonts/                # Fraunces, Nunito, Noto Sans Devanagari
│   ├── models/               # On-device AI model + metadata
│   └── images/               # Body diagram, onboarding art
├── lib/
│   ├── main.dart
│   ├── app/                  # App widget, startup, routing
│   ├── core/                 # Database, theme, translations, time, shared widgets, logging
│   └── features/
│       ├── onboarding/       ├── home/            ├── calendar/
│       ├── daily_log/        ├── cycle_engine/    ├── tracking/
│       ├── medications/      ├── modes/           ├── insights/
│       ├── ml/               ├── reminders/       ├── planner/
│       ├── reports/          ├── wearables/       ├── security/
│       └── settings/
├── test/                     # Unit & widget tests (mirrors lib/), cycle-profile fixtures
├── integration_test/         # End-to-end flows
├── ml/                       # Python: synthetic data, training, evaluation, export
├── docs/                     # Plans, privacy policy, Data Safety, test matrix
└── .github/workflows/        # CI
```

Each feature folder is split into `data/` (storage), `domain/` (logic) and `presentation/` (screens) as needed.

---

## 9. Data model

| Table | What it stores |
|---|---|
| `cycles` | Each period start (and end). Cycles can be excluded from stats (e.g. illness, after stopping the pill). |
| `day_logs` | One row per day: flow, mood, energy, stress, libido, sleep, discharge, BBT, ovulation test, notes. |
| `symptom_types` | Built-in and custom symptoms. Custom ones are archived, never deleted, so old logs keep their meaning. |
| `symptom_logs` | Which symptoms you had each day, with severity (1–3). |
| `pain_logs` | Pain map: body area and intensity (0–10). |
| `medications` / `medication_logs` | Medications and birth control, their schedules, and whether each dose was taken. |
| `product_logs` | Period product counts and last change time. |
| `life_stage_periods` | Pregnancy, postpartum and other stages with dates, which pause predictions. |
| `planner_events` | Your cycle-synced plans. |
| `reminders` | Reminder types, times and on/off state (including the optional "Is your period here?" notification). |
| `import_batches` | One row per CSV import (date, file name, counts). Imported periods and flow days carry its id, so *Undo last import* removes exactly them. |
| `settings` | Onboarding answers, modes, palette, discreet mode, haptics, lock, language and the late-question snooze date. |
| `health_samples` | *(v1.1)* Wearable data with source labels and duplicate protection. |

Every change to the database layout ships with a tested migration, so updates never lose data.

---

## 10. Getting started (developers)

### Prerequisites

- **Flutter 3.50.3** (stable channel), which includes Dart 3.14
- **Android SDK** (command-line tools are enough; Android Studio is optional) and an Android phone with USB debugging, or an emulator
- **JDK 17** (`JAVA_HOME` must point to it)
- **Python 3.11+** (only for the ML training scripts)
- **Git**

The code lives at `C:\dev\tithi`, **outside OneDrive** and with no spaces in the path. OneDrive syncing locks build files, and spaces in paths can break Android builds on Windows.

### Common commands

```bash
# Install dependencies
flutter pub get

# Generate database code (Drift) after changing tables
dart run build_runner build

# After changing the database schema: snapshot it and generate migration tests
dart run drift_dev make-migrations

# Generate translations after editing .arb files
flutter gen-l10n

# Run on an emulator or connected phone
flutter run

# Check code quality (must show 0 issues)
flutter analyze

# Run all tests with a coverage report
flutter test --coverage

# Run end-to-end tests on a device/emulator
flutter test integration_test

# Build a signed release bundle for Google Play (Phase 11)
flutter build appbundle --release
```

### ML scripts (Phase 6)

```bash
cd ml
python -m venv .venv
.venv\Scripts\activate          # Windows
pip install -r requirements.txt
python generate_synthetic.py    # regular, irregular, PCOS-like, perimenopausal profiles
python train.py
python evaluate.py              # MAE vs. baseline, per profile
python export_tflite.py         # writes assets/models/
```

---

## 11. Testing and quality

Every phase ends with a **Quality Gate** filled in with real results: test output, analyzer output and measurements. A failed check is reported and fixed before moving on.

| Area | Target |
|---|---|
| Static analysis | `flutter analyze`: 0 issues |
| Cycle engine | 30+ unit tests, 90% or more coverage, under 50 ms per prediction |
| AI | Personalized model is no worse than baseline overall and better on irregular cycles. Under 100 ms per prediction, model under 2 MB |
| UI | Widget tests per screen, works at 360dp width and 200% font size, smooth 60 fps |
| Privacy | Network inspection confirms no data leaves the device. The database file is confirmed unreadable as plain SQLite |
| Security | The lock can't be bypassed (back button, task switcher, notifications). Delete-all is verified |
| Accessibility | TalkBack walkthrough of the main flows; contrast at least 4.5:1 everywhere |
| Stability | Cold start under 2 s. No crashes in a 30-minute monkey test |
| Backup | Backup → wipe → restore gives identical data. A wrong password fails safely |

---

## 12. Android permissions

Tithi asks only for what it needs:

| Permission | Why |
|---|---|
| Notifications | Reminders (period, ovulation, pill, product change) |
| Biometrics | Optional fingerprint/face unlock |
| Run at startup | Restores reminders after the phone restarts |
| Exact alarms *(only if you turn on precise pill reminders)* | On-time pill reminders |

Tithi **never** asks for location, contacts, camera, microphone or storage. Importing a CSV file uses Android's system file picker, which hands over only the one file you choose; a test checks that the manifest has no storage permission. Health Connect permissions arrive in v1.1 and are optional.

---

## 13. Google Play compliance

- Targets the Android API level that Google Play currently requires.
- Public **privacy policy** URL plus an in-app privacy screen.
- Accurate **Data Safety** form and **Health apps declaration**.
- In-app **medical disclaimer** (not a diagnosis, not contraception).
- In-app **delete all data**.
- Signed app bundle (AAB), clear versioning and R8 code shrinking.
- **Closed testing:** new personal developer accounts must run a closed test before production (about 12 testers for 14 days). Check the current rules before launch.
- The store listing makes **no medical, diagnostic or contraceptive claims**.

---

## 14. Roadmap and build phases

### Part A: v1.0 (offline app with on-device AI)

| Phase | Name | What gets built | Status |
|---|---|---|---|
| 0 | Planning | Architecture, structure, data model, design, risks | ✅ Done |
| 1 | Setup & data layer | Flutter project, encrypted database, models, repositories, CI | 🟡 Built; on-device checks pending ([report](docs/PHASE_1_REPORT.md)) |
| 2 | Cycle engine | Baseline predictor, fertile window, irregular cycles, edge cases | ✅ Done ([report](docs/PHASE_2_REPORT.md)) |
| 3 | Core UI | Onboarding, home, calendar, daily log, pain map, dark mode | 🟡 Built; on-device checks pending ([report](docs/PHASE_3_REPORT.md)) |
| 4 | Extended tracking | All symptoms, wellbeing, fertility signs, meds, products, PMS/PMDD, condition & life-stage modes | ✅ Done ([report](docs/PHASE_4_REPORT.md), [copy review](docs/COPY_REVIEW.md)) |
| 5 | Insights & reminders | Pattern detection, alerts, notifications, home widget, planner | 🟡 Built; device checks pending ([report](docs/PHASE_5_REPORT.md), [device steps](docs/NOTIFICATIONS_TEST_STEPS.md)) |
| 6 | On-device AI | Synthetic data, Layers B–F, evaluation report | 🟡 Built; phone inference check pending ([report](docs/PHASE_6_REPORT.md), [evaluation](ml/EVALUATION.md)) |
| 7 | Reports & backup | Doctor PDF, encrypted backup/restore, CSV, partner share | 🟡 Built; phone checks pending ([report](docs/PHASE_7_REPORT.md), [phone guide](docs/PHONE_TEST_GUIDE.md)) |
| 8 | Wearables | Health Connect (**moved to v1.1**) | ⏸️ Deferred |
| 9 | Security & accessibility | Lock, discreet mode, delete-all, privacy screen, TalkBack, Nepali | ⏭️ Next |
| 10 | QA & performance | Full test sweep, profiling, app size, monkey test | ⬜ |
| 11 | Release prep | Icons, splash, signing, R8, signed AAB | ⬜ |
| 12 | Play Store launch | Privacy policy, Data Safety, listing, screenshots, closed test, rollout | ⬜ |

**Milestone:** after Phase 12, Tithi v1.0 can be submitted to Google Play.

### Later (planned, not built now)

- Anonymous community groups with moderation (needs a backend)
- Expert-written article library
- Premium tier (advanced insights, extra reports, themes). **Basic logging always stays free.**
- iOS release

---

## 15. Optional cloud layer (v1.1+)

A later, **fully optional** cloud layer on Firebase (serverless). It has strict rules:

- **Local-first.** The app still works 100% offline with no account. Every cloud feature is off by default.
- **Zero-knowledge.** Data is encrypted on the phone (Argon2id key derivation + AES-256-GCM / XChaCha20-Poly1305 from a vetted library) before upload. The server only ever sees scrambled data.
- **Minimal data.** No email, phone number, location, advertising ID or analytics.
- **Kill switch.** A remote flag can turn off all cloud features instantly.

Planned cloud features: encrypted sync and backup across devices, an opt-in AI assistant proxy (with a consent screen showing exactly what is sent), expiring encrypted partner/doctor sharing links, signed AI-model updates, and full account deletion from the app or a web page.

If both your passphrase and your recovery key are lost, encrypted cloud data **cannot be recovered**. The app will warn about this clearly.

---

## 16. Key decisions

Decided in Phase 0 (details in [docs/PHASE_0_PLAN.md](docs/PHASE_0_PLAN.md#6-decision-log-resolved-2026-12-15)):

| Topic | Decision |
|---|---|
| Minimum Android version | Android 8.0 (API 26) |
| Second language | Nepali |
| Personal AI model | TensorFlow Lite; a pure-Dart model is the fallback if it's too large |
| Screenshots | Recents preview hidden when locked; full blocking is opt-in |
| Wearables | Moved to v1.1 |
| Code location | `C:\dev\tithi`, pushed to GitHub (`rubi-dahal/Tithi--Period-Tracking-App`) |

---

## 17. Documentation index

| Document | Purpose |
|---|---|
| [periodtracker.md](periodtracker.md) | The full product and engineering specification |
| [docs/PHASE_0_PLAN.md](docs/PHASE_0_PLAN.md) | Architecture, folder structure, data model, design system, risks, decisions |
| [docs/PHASE_1_REPORT.md](docs/PHASE_1_REPORT.md) | Phase 1 deliverables and Quality Gate results |
| [docs/PHASE_2_REPORT.md](docs/PHASE_2_REPORT.md) | Phase 2 deliverables and Quality Gate results |
| [docs/PHASE_3_REPORT.md](docs/PHASE_3_REPORT.md) | Phase 3 deliverables and Quality Gate results |
| [docs/PHASE_4_REPORT.md](docs/PHASE_4_REPORT.md) | Phase 4 deliverables and Quality Gate results |
| [docs/PHASE_5_REPORT.md](docs/PHASE_5_REPORT.md) | Phase 5 deliverables and Quality Gate results |
| [docs/NOTIFICATIONS_TEST_STEPS.md](docs/NOTIFICATIONS_TEST_STEPS.md) | Device steps for reminders (reboot, time zone, battery) and the home-screen widget |
| [docs/COPY_REVIEW.md](docs/COPY_REVIEW.md) | Inclusive, non-diagnostic copy review of every alert string |
| [docs/PRIVACY_AND_DATA_SAFETY.md](docs/PRIVACY_AND_DATA_SAFETY.md) | Privacy policy text, Play Data Safety answers and the 1.1.0 privacy review |
| [docs/RELEASE.md](docs/RELEASE.md) | Building the signed AAB and APK, and keeping the upload key safe |
| [CHANGELOG.md](CHANGELOG.md) | What changed in each version |
| [docs/store/screenshots/](docs/store/screenshots/) | Play Store screenshots (made by `tool/render_screenshots_test.dart`) |
| [docs/revision/](docs/revision/) | The revision brief and its phase reports (Phases 1–8) |
| `docs/TEST_MATRIX.md` | *(Phase 10)* Manual device test matrix |
| [docs/PHASE_6_REPORT.md](docs/PHASE_6_REPORT.md) | Phase 6 deliverables and Quality Gate results |
| [docs/PHASE_7_REPORT.md](docs/PHASE_7_REPORT.md) | Phase 7 deliverables and Quality Gate results |
| [docs/PHONE_TEST_GUIDE.md](docs/PHONE_TEST_GUIDE.md) | How to install Tithi on a phone and everything to check there |
| [ml/EVALUATION.md](ml/EVALUATION.md) | AI accuracy report per cycle profile (generated) |
| [ml/README.md](ml/README.md) | How the personal model is trained, exported and kept identical in Python and Dart |

---

*Tithi is informational only and is not a medical device, a diagnostic tool or a contraceptive method.*
