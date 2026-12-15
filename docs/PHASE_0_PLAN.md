# Tithi: Phase 0, Planning and Decisions

Spec: [../periodtracker.md](../periodtracker.md). Status: **approved 2026-12-15** (see the decision log in section 6).

---

## 1. Architecture overview

Tithi uses clean architecture, with code organized by feature. The domain layer (the cycle engine, ML facade and scoring) is **pure Dart with no Flutter imports**. That keeps it deterministic, fast to test (target: 90% or more coverage) and able to run in a background isolate.

```
┌──────────────────────── PRESENTATION (Flutter, Material 3) ─────────────────────────┐
│ go_router routes · screens/widgets per feature · Tithi theme · l10n (ARB) · a11y      │
└───────────────┬──────────────────────────────────────────────────────────────────────┘
                │ ref.watch / ref.read
┌───────────────▼──────────────────────── STATE (Riverpod) ────────────────────────────┐
│ Notifier / AsyncNotifier per feature · derived providers (today, phase, prediction)   │
│ Overridable in tests (fake clock, in-memory DB, fake ML)                              │
└───────────────┬──────────────────────────────────────────────────────────────────────┘
                │ calls use-cases / interfaces
┌───────────────▼──────────────────── DOMAIN (pure Dart) ──────────────────────────────┐
│ Entities (Cycle, DayLog, Symptom, Medication, Settings, ...)                           │
│ CycleEngine ── Layer A baseline predictor (always available)                          │
│ PredictionService ── picks Layer B model OR falls back to A (missing/error/low conf.)  │
│ AnomalyDetector (C) · PatternEngine (D) · MoodForecast (E) · Assistant rules (F)       │
│ PmsScorer · ModeRules (conditions + life stages) · Repository interfaces              │
└───────┬───────────────────────────────────────────────┬──────────────────────────────┘
        │ implemented by                                │ implemented by
┌───────▼──────────── DATA ─────────────┐   ┌───────────▼──────── PLATFORM SERVICES ───────┐
│ Drift tables · DAOs · migrations       │   │ flutter_local_notifications · local_auth     │
│ Repository impls · entity mappers      │   │ home_widget · pdf/printing · Health Connect  │
│ Backup/CSV codecs                      │   │ TFLite interpreter · flutter_secure_storage  │
└───────┬────────────────────────────────┘   └──────────────────────────────────────────────┘
        │
        ▼
  tithi.db (SQLCipher, AES-256)  ◄── 256-bit random key, wrapped by Android Keystore
                                      via flutter_secure_storage (never leaves the device)

  Network: NONE in Part A. No INTERNET-dependent feature; fonts and models are bundled.
```

**Key design rules**

- **Calendar dates, not timestamps.** Logs are keyed by local calendar date (`YYYY-MM-DD`, stored as an int day number). Timezone and daylight-saving changes cannot shift a period by a day.
- **Injected clock.** All "today" logic reads a `Clock` provider, so tests and fixtures are deterministic.
- **ML behind one interface.** `PredictionService.predict(history)` always returns `Prediction{range, confidence, source, explanation}`. The UI never knows or cares which layer answered.
- **Facts vs. derived values.** Only user-entered facts are stored. Predictions, phases and insights are computed, never persisted, except as a cache that can be rebuilt.
- **Pausing predictions.** Pregnancy and postpartum periods are stored as life-stage ranges, and cycles inside them are excluded from statistics.

---

## 2. Feature-first folder structure

```
tithi/
├── android/                          # Kotlin host: widget provider, activity-alias (discreet icon)
├── assets/
│   ├── fonts/                        # Fraunces, Inter, Noto Sans Devanagari (bundled; no network)
│   ├── models/                       # personalized_predictor.tflite + model_meta.json
│   └── images/                       # body diagram (SVG), onboarding art
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart                  # MaterialApp.router, theme, locale
│   │   ├── bootstrap.dart            # open encrypted DB, init services, ProviderScope
│   │   └── router.dart               # go_router + lock/onboarding redirects
│   ├── core/
│   │   ├── database/
│   │   │   ├── app_database.dart     # Drift DB + SQLCipher setup
│   │   │   ├── db_key_manager.dart   # generate/store/wipe key in Keystore
│   │   │   ├── tables/               # one file per table
│   │   │   ├── daos/
│   │   │   └── migrations/
│   │   ├── theme/                    # colors.dart, typography.dart, tithi_theme.dart
│   │   ├── l10n/                     # app_en.arb, app_<second>.arb
│   │   ├── time/                     # clock.dart, local_date.dart
│   │   ├── widgets/                  # MoonPhase painter, buttons, empty states
│   │   └── logging/                  # PII-free logger
│   └── features/
│       ├── onboarding/      {data, domain, presentation}
│       ├── home/            {presentation}
│       ├── calendar/        {presentation}
│       ├── daily_log/       {data, domain, presentation}   # incl. pain map
│       ├── cycle_engine/    {domain}                       # Layer A, fertile window, irregularity
│       ├── tracking/        {data, domain, presentation}   # symptoms, BBT, mucus, OPKs, products
│       ├── medications/     {data, domain, presentation}
│       ├── modes/           {domain, presentation}         # conditions + life stages
│       ├── insights/        {domain, presentation}         # patterns, alerts, PMS/PMDD
│       ├── ml/              {data, domain}                 # Layers B–F, model loader, fallback
│       ├── reminders/       {data, domain}
│       ├── planner/         {data, domain, presentation}
│       ├── reports/         {data, domain, presentation}   # PDF, CSV, backup, partner share
│       ├── wearables/       {data, domain, presentation}   # Health Connect (optional)
│       ├── security/        {data, domain, presentation}   # PIN, biometrics, discreet mode
│       └── settings/        {presentation}
├── test/                             # mirrors lib/; fixtures/ holds cycle profiles
├── integration_test/
├── ml/                               # Python: generate_synthetic.py, train.py, evaluate.py, export_tflite.py
├── docs/                             # plans, privacy policy, Data Safety, test matrix
├── analysis_options.yaml             # very_good_analysis-style strict lints
└── .github/workflows/ci.yml          # analyze → test (+coverage) → build apk
```

---

## 3. Data model plan (Drift, schema v1)

| Table | Key columns | Notes |
|---|---|---|
| `cycles` | `id`, `startDate`, `periodEndDate?`, `excludeFromStats`, `note?` | One row per period start. Cycle length = next start − this start. Excluded rows cover illness, post-pill and pregnancy. |
| `day_logs` | `date` (PK), `flow` (none/spotting/light/medium/heavy/very heavy), `mood`, `energy`, `stress`, `libido` (1–5), `sleepHours`, `sleepQuality`, `discharge` (enum), `bbtCelsius?`, `ovulationTest` (none/neg/pos/peak), `notes?`, `updatedAt` | One row per day. Fields are nullable, so "not logged" differs from "none". |
| `symptom_types` | `id`, `key`, `labelKey`, `category`, `isCustom`, `isArchived`, `modeTag?` | Built-ins are seeded. Custom symptoms are archived, never deleted, so history keeps its meaning. |
| `symptom_logs` | `id`, `date`, `symptomTypeId`, `severity` (1–3) | Unique on (date, symptomTypeId). |
| `pain_logs` | `id`, `date`, `region` (enum of body-map zones), `intensity` (0–10) | Data for the pain map. |
| `medications` | `id`, `name`, `kind` (pill/patch/ring/injection/supplement/other), `scheduleJson`, `startDate`, `active` | The schedule covers rules like daily, 21/7, weekly patch, or a 12-week injection. |
| `medication_logs` | `id`, `medicationId`, `date`, `status` (taken/skipped/late), `takenAt?` | |
| `product_logs` | `id`, `date`, `product` (pad/tampon/cup/disc/underwear), `count`, `lastChangedAt?` | Drives the change reminder. |
| `life_stage_periods` | `id`, `stage` (track/ttc/pregnancy/postpartum/peri/meno), `startDate`, `endDate?` | Predictions pause inside pregnancy and postpartum ranges. |
| `planner_events` | `id`, `date`, `title`, `category`, `notes?` | |
| `reminders` | `id`, `type`, `timeOfDay`, `enabled`, `leadDays` | Notification text is generated at runtime and is discreet when discreet mode is on. |
| `health_samples` | `id`, `type` (temp/hrv/sleep), `value`, `unit`, `recordedAt`, `source`, `externalId` | Unique on (source, externalId) for deduplication. Added in Phase 8. |
| `settings` | single row: `onboardingDone`, `avgCycleLen`, `avgPeriodLen`, `conditionModes` (set), `themeId`, `darkMode`, `discreetMode`, `lockType`, `autoLockSeconds`, `tempUnit`, `locale`, `aiAssistantEnabled` | |

Migrations: every schema change ships with a Drift step migration plus a test that opens each older schema dump and checks the data survives.

---

## 4. Visual design: Tithi moon theme

### Palette (all text pairs verified against WCAG ≥ 4.5:1)

| Role | Light | Dark |
|---|---|---|
| Background | Warm cream `#FBF6EE` | Night `#14132B` |
| Surface / cards | `#FFFFFF` | `#1E1C3B` |
| Primary (Dusk Indigo) | `#2E2A5C` | Lavender `#C9BFF5` |
| On primary | `#FBF6EE` (12.2:1) | `#1F1B3A` (9.6:1) |
| Secondary container (Lavender) | `#DED7F5`; text `#1F1B3A` (11.9:1) | `#2E2A5C` |
| Accent (Muted Rose) | `#A3475F` (5.4:1 on cream; white on it 5.8:1) | `#EFA3B5` (9.1:1) |
| Body text | `#1F1B3A` (15.3:1) | `#F3EDE2` (15.6:1) |
| Secondary text | `#5A5470` (6.7:1) | `#B9B3CC` (9.0:1) |

**Cycle phases as moon phases** (used on the calendar, home and widget). Phases are never shown by color alone: each also gets an icon and a label.

| Phase | Moon | Light | Dark |
|---|---|---|---|
| Menstrual | 🌑 New moon | Rose `#A3475F` (5.4:1) | `#EFA3B5` (9.1:1) |
| Follicular | 🌒 Waxing crescent | Violet `#5B4FB0` (6.1:1) | `#B3A8F0` (8.4:1) |
| Ovulatory | 🌕 Full moon | Amber `#8A6414` (5.0:1) | `#E8C27A` (10.7:1) |
| Luteal | 🌘 Waning crescent | Slate blue `#3F5A82` (6.5:1) | `#9FB6DB` (8.8:1) |

Selectable themes: *Dusk* (above, default), *Sage Night* and *High Contrast*. Each theme defines a full Material 3 `ColorScheme` in both light and dark.

The moon is drawn with a `CustomPainter`: illumination = f(cycle day / predicted length). It stays sharp at any size, follows the theme and needs no image assets.

### Typography (bundled fonts, never downloaded at runtime)

- **Display and headings:** *Fraunces* (soft serif, OFL), used sparingly for cycle day and screen titles.
- **Body and UI:** *Inter* (OFL), using M3 type scale sizes.
- **Devanagari fallback:** *Noto Sans Devanagari*, if the second language uses that script.
- Everything is sized in `sp` and tested at 200% font scale. No fixed-height text containers.

I avoid the `google_fonts` package because it downloads fonts at runtime, which would break the "nothing leaves the device" rule.

### UX targets

- Logging a day: **≤ 3 taps for the common case** (open the app, then flow chip, then save; everything else is optional). Tap targets are 48dp or more.
- Onboarding has 3 skippable screens: last period date, typical cycle length, then goal.

---

## 5. Risk list

| # | Risk | Impact | Mitigation |
|---|---|---|---|
| 1 | **Toolchain missing on this PC.** Flutter, Android SDK, JDK and Python are not installed (checked). | Blocks Phase 1. | Install before Phase 1 (decision 1). |
| 2 | **Project sits in OneDrive with a space in the path.** OneDrive syncing locks `build/` and `.dart_tool/` files, and spaces in paths can break native Android/NDK builds on Windows. | Random build failures, sync bloat. | Keep the code at a path like `C:\dev\tithi` with git and GitHub as the backup (decision 2). |
| 3 | **Losing the database key.** Android Auto Backup could restore `tithi.db` to a new phone without its Keystore key, leaving it unreadable. | Data appears corrupted. | Set `allowBackup=false` and exclude data from backup. Users move data through Tithi's own encrypted backup file (Phase 7). |
| 4 | **SQLCipher and plain SQLite linked together.** Some plugins bring in their own `sqlite3`. | Database silently unencrypted, or a crash. | Use only `sqlcipher_flutter_libs`. The Phase 1 gate checks the file header isn't `SQLite format 3`. |
| 5 | **Exact alarm restrictions.** Android 12+ limits exact alarms, Play restricts `USE_EXACT_ALARM`, and Android 13+ needs `POST_NOTIFICATIONS` at runtime. | Reminders late or rejected in review. | Use inexact alarms by default (fine for daily reminders), `SCHEDULE_EXACT_ALARM` only for pill time with user consent, and reschedule on boot and timezone change. |
| 6 | **Play policy friction.** Health apps declaration, Health Connect permission review and the closed-testing rule for new personal accounts. | Launch delay of weeks. | Recruit testers early. Consider shipping wearables in v1.1 (decision 7). |
| 7 | **Medical or contraceptive misinterpretation.** Users may treat the fertile window as birth control. | User harm, policy violation. | Ranges plus confidence, a permanent disclaimer on fertility screens and copy review in Phase 4. |
| 8 | **ML trained only on synthetic data** may not beat the baseline on real users. | Weak Layer B. | Safe fallback, honest MAE per profile, and the baseline remains the default. |
| 9 | **TFLite plugin cost.** It adds native libraries per CPU architecture to the app size, and plugin maintenance has varied. | Larger APK, upgrade pain. | Measure in Phase 6. A pure-Dart tree model is the backup plan (decision 4). |
| 10 | **Hidden network calls from dependencies** (fonts, analytics pulled in by other packages). | Breaks the privacy promise and the Data Safety form. | Dependency audit each phase, no `INTERNET` permission in Part A, and a network check in Phase 6. |
| 11 | **Widget and notification leaks.** Widget data sits outside the encrypted database. | Privacy leak on the lock screen. | The widget stores only cycle day and phase, and shows neutral text in discreet mode. |
| 12 | **Discreet icon via activity-alias.** Some launchers drop the shortcut or restart the app when it switches. | Confusing user experience. | Warn the user when they switch and document the behavior. |
| 13 | **Scope.** 13 phases of Part A is a lot. | Delivery slips. | Strict phase gates; the roadmap items stay out of scope. |

---

## 6. Decision log (resolved 2026-12-15)

The owner accepted all the recommendations.

| # | Decision | Choice |
|---|---|---|
| 1 | Toolchain | Install Flutter (stable), Android Studio (SDK + emulator), JDK 17 and Python 3.11+ at the start of Phase 1. |
| 2 | Project location | Code lives at `C:\dev\tithi` (outside OneDrive, no spaces in the path). The docs, the README and the spec move there in Phase 1. |
| 3 | Second language | Nepali (`ne`), with Noto Sans Devanagari bundled. |
| 4 | Layer B runtime | TensorFlow Lite as specified. Measure size in Phase 6; a pure-Dart tree model is the fallback if the budget is exceeded. |
| 5 | Minimum Android | Android 8.0 (API 26). Target API set to the current Play requirement, checked in Phase 11. |
| 6 | Screenshots / recents | Recents preview hidden when the app lock is on. Full screenshot blocking (`FLAG_SECURE`) is a separate opt-in setting. |
| 7 | Wearables | Phase 8 (Health Connect) moves to v1.1. v1.0 has no Health Connect permissions. |
| 8 | Repository | Local git repository first, with a GitHub remote added when one is ready (needed for CI). |

## 7. Phase 0 Quality Gate

- [x] You approved the architecture and design direction
- [x] Open questions resolved (decision log above)
