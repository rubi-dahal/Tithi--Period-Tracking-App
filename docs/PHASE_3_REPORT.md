# Phase 3 Report: Core UI

**Date:** 2026-12-15

## 1. What was delivered

### Screens

| Screen | File | What it does |
|---|---|---|
| Onboarding | `lib/features/onboarding/presentation/onboarding_screen.dart` | Four short pages: welcome (privacy and disclaimer), last period date (date picker or "I don't remember"), typical cycle and period length, goal (life stage). "Skip setup" on the first page skips everything. Back works on every page. |
| Today | `lib/features/home/presentation/home_screen.dart` | Moon that fills and empties with the cycle, cycle day, phase, a "Log today" button, and one status card: **next period** (date range, "in about N days", confidence chip, a "why" line, irregular note), **fertile window** (always says "not a method of contraception"), **late** (gentle, suggests a doctor if worried, "not a diagnosis"), **paused** (pregnancy or postpartum), **menopause** or **no data yet**. Phase tips for food, movement, self-care and mood. |
| Calendar | `lib/features/calendar/presentation/calendar_screen.dart` | Month grid starting on Monday with previous and next month. Logged period days are filled, predicted days are dashed, fertile days are tinted, today is ringed and logged days have a dot. Every day has a full spoken description. Past days open their log; future days can't be logged. |
| Daily log | `lib/features/daily_log/presentation/daily_log_screen.dart` | Flow, mood, energy, symptoms (tap cycles mild → moderate → severe → off), pain map entry, notes. **Every tap saves at once**; notes save after a 0.6 s pause. There is no save button. |
| Pain map | `lib/features/daily_log/presentation/pain_map_screen.dart` + `body_diagram.dart` | Front and back body diagram you can tap, plus a chip for every area so screen readers don't need the drawing. Intensity is 0–10, where 0 clears the area. The slider stays pinned above the diagram, so it is on screen as soon as an area is chosen. |
| Settings | `lib/features/settings/presentation/settings_screen.dart` | Theme (system, light, dark), typical cycle and period length, mode (life stage), and privacy and medical disclaimer cards. |

**Navigation** (`lib/app/router.dart`): a bottom bar with Today, Calendar and Settings (each tab keeps its own state), plus `/log/<date>` and `/log/<date>/pain`. One pure function, `redirectFor`, decides when onboarding is shown. `loggableDate` sends a malformed or future log link back to Today.

### Logic behind the screens

| File | Role |
|---|---|
| `daily_log/domain/period_sync.dart` | Keeps periods in step with logged flow, so the user never has to "start" or "end" a period. Bleeding within 3 clean days of a period joins it, up to 15 days. Earlier bleeding moves the start back. Clearing the first or last day trims the period. Clearing a middle day changes nothing. Spotting never counts as a period. |
| `daily_log/domain/daily_log_service.dart` | Saves the day and adjusts periods **in one transaction**. A test shows that a failure rolls back both. |
| `onboarding/domain/onboarding_service.dart` | Saves the answers. Creates the first period, left open if it is still going on today. Ignores future dates and duplicates, and clamps lengths to valid ranges. |
| `calendar/domain/calendar_month.dart` | Builds the 42-day grid with period, predicted, fertile, today, logged and future flags. |
| `daily_log/domain/pain.dart`, `data/drift_pain_repository.dart` | Pain per body area per day. |

### Design system

- **Fonts** (bundled, so no network is needed):
  - Fraunces for display and headings
  - Inter for body text
  - Noto Sans Devanagari as the fallback, ready for Nepali in Phase 9
  - All three are variable fonts under the SIL Open Font License; license texts are in `assets/fonts/`.
- **Moon** (`core/widgets/moon_phase.dart`): the lit shape is drawn with path operations: a crescent is the lit half minus an ellipse, and a gibbous moon is the lit half plus one.
- **Strings:** every string is in `lib/l10n/app_en.arb` and generated with gen-l10n, ready for translation.
- **Colour is never the only signal:** every calendar state also has a shape (fill, dash, ring or dot) and a spoken label.

### Database

- Schema **v2** adds `pain_logs`.
- The migration is generated (`app_database.steps.dart`) and tested:
  - v1→v2 schema validation
  - a test that every existing cycle, day log and settings row survives the upgrade

### Bugs found and fixed while testing

1. **Onboarding:** on a 412 dp phone the bottom bar overflowed by 44 px (Back, page dots and "Start using Tithi"). Now the dots sit above and the button wraps when it has to.
2. **Calendar accessibility:** once future days were no longer buttons, their spoken labels merged into one long label. Every cell is now its own accessibility node.
3. **Pain map:** after choosing an area, the intensity slider could be below the fold on small phones. It is now pinned above the diagram.
4. **Daily log:** one failed save would silently stop every later save in the chain. Each failure is now reported with a snackbar and later saves still run.
5. **Onboarding:** if saving failed, "Finish" stayed disabled forever. It now re-enables.
6. **Calendar:** tapping a future day opened a log for it, and bleeding logged there made a future period that the engine ignores. Future days are now read-only.
7. **Test setup:** when a widget test failed, closing the database could hang and hide every test after it. The close now has a time limit.

## 2. Quality Gate

| Check | Result |
|---|---|
| Widget tests for each screen pass | ✅ Onboarding (5, in `app_flow_test`), Today (8), Calendar (5), Daily log and pain map (8), Settings (4), moon widget (1 widget plus 9 drawing tests). All passing. |
| Integration test: onboarding, log a day, see it on the calendar | ✅ **Host:** `test/app/app_flow_test.dart` runs the real app (router, database, engine): onboarding → Log today → Medium → Done → Today shows "Day 1, Menstrual phase" → the calendar says "today, period, has a log". ⏳ **Device:** `integration_test/app_launch_test.dart` does the same on the phone, plus the encryption check. **Pending phone test (2026-12-16).** |
| Daily log takes 10 seconds or less (tap count documented) | ✅ **3 taps** to log a period: *Log today* → *Medium* → *Done*. A fuller day (flow, mood, energy, 2 symptoms, Done) is **6 taps after opening**. There is no form, no save button and no typing. The flow test counts the 3 taps. ⏳ Stopwatch time on the phone is pending. |
| Works at 360 dp width and at 200% font scale with no overflow | ✅ `test/app/layout_test.dart`: every screen (all 4 onboarding pages, Today with predictions, Today late, Calendar, Daily log, Pain map with an area chosen, Settings) is scrolled top to bottom at 360×640 dp with text at 100% and at 200%. **12/12 pass with no overflow.** The other widget tests run on a 412×915 dp phone surface. |
| Profile mode shows smooth 60 fps | ⏳ **Pending phone test.** The emulator was skipped at your request, so this is measured on the real phone instead. `integration_test/performance_test.dart` records frame timings while scrolling Today, paging the calendar 12 times and opening a log. The command is below; the target is 90th-percentile build and raster time under 16 ms. |

**Full suite:** `flutter test` → **292 tests, all passing** (17 s).
**Analyzer:** `flutter analyze` → **No issues found.**
**Coverage** (generated code excluded): **90.9%** (2347/2583 lines).
- Every Phase 3 screen is at 97.6–100%.
- `router.dart`, `calendar_month.dart`, `onboarding_service.dart` and the pain repository are at 100%.
- `core/database` is at 40% because the SQLCipher and Keystore code only runs on a device. The device test covers it.

**Debug APK:** `flutter build apk --debug` succeeded in 77.5 s (220.1 MB, a debug build with all ABIs). It contains `libsqlcipher.so` for arm64-v8a, armeabi-v7a and x86_64, and the three bundled fonts (Fraunces 360 KB, Inter 877 KB, Noto Sans Devanagari 642 KB).

### Test files added in this phase

| File | Tests |
|---|---|
| `test/features/daily_log/period_sync_test.dart` | 23 |
| `test/features/daily_log/daily_log_service_test.dart` | 10 (real database, including rollback) |
| `test/features/daily_log/pain_repository_test.dart` | 7 |
| `test/features/daily_log/daily_log_screen_test.dart` | 8 |
| `test/features/onboarding/onboarding_service_test.dart` | 8 |
| `test/features/calendar/calendar_month_test.dart` | 6 |
| `test/features/calendar/calendar_screen_test.dart` | 5 |
| `test/features/home/home_screen_test.dart` | 8 (rewritten for the new Today) |
| `test/features/settings/settings_screen_test.dart` | 4 |
| `test/core/widgets/moon_phase_test.dart` | 10 |
| `test/app/router_test.dart` | 7 |
| `test/app/app_flow_test.dart` | 8 |
| `test/app/layout_test.dart` | 12 (6 screens × 2 text sizes) |
| `test/drift/default/migration_test.dart` | v1→v2 added |

## 3. Commands

```bash
flutter pub get
dart run build_runner build      # drift code
flutter gen-l10n                 # strings
flutter analyze
flutter test --coverage
```

On the phone (USB debugging on; check it shows in `adb devices`):

```bash
# Onboarding, log a day, calendar, and the database file is encrypted
flutter test integration_test/app_launch_test.dart

# Frame timings (must be profile mode); writes build/home_and_calendar.json
flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/performance_test.dart

# Try it by hand
flutter run --profile
```

## 4. Phone test checklist (2026-12-16)

1. `flutter test integration_test/app_launch_test.dart` passes.
2. `flutter drive --profile ...`: in `build/home_and_calendar.json`, `90th_percentile_frame_build_time_millis` and `90th_percentile_frame_rasterizer_time_millis` are below 16.
3. Time logging a period by stopwatch (target ≤ 10 s; expected about 3 s).
4. Turn on TalkBack: calendar days read as "Tuesday, December 15, today, period, has a log". The moon reads "Cycle day N, <phase>".
5. Settings → Display size and Font size at maximum: no clipped text.
6. Dark theme from Settings, and from the system setting.

## 5. Decisions for you

None blocking. One note: Nepali (`ne`) translations are planned for Phase 9. The app is English-only until then, though every string is already in the ARB file.
