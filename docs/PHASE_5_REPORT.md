# Phase 5 Report: Insights, reminders, widget, planner

**Date:** 2026-12-16

## 1. What was delivered

### Insights (new tab)

`insights/domain/pattern_detector.dart` finds patterns using fixed rules, with no ML. Each result is either **Ready** (value, confidence, "based on N…") or **Needs more data** (what it has and what it needs). The screen shows that honestly instead of guessing.

| Insight | Minimum data | Confidence |
|---|---|---|
| **Cycle statistics:** average, shortest, longest, period length, and "irregular" when the spread is 8 or more days | 3 finished cycles (period length needs 3 finished periods). Uses the last 12 cycles. Cycles the user excluded don't count. | 3 cycles low · 4–5 medium · 6+ high |
| **Symptom timing:** "Cramps: mostly in the menstrual phase (4 of 5 cycles)" | 3 finished cycles. The symptom must fall in the same phase in at least 60% of the cycles where it appears, and in at least 3 cycles. A tie between two phases isn't reported. | by cycles |
| **Mood and energy by phase:** lowest and highest phase, with averages | 12 logged days across at least 2 finished cycles. Each phase needs 3 logs. Differences under 0.5 read as "steady". | high: 40+ logs and 3+ cycles · medium: 20+ |
| **PMS / PMDD** | Also shown here (it stays on Today too); same rules as Phase 4 | as before |

Only **finished** cycles are used. Past phases are estimated from logged period starts, with ovulation about 14 days before the next period, and the screen says so. Every card ends with "This is not a diagnosis."

### Irregularity alert

There is a new Today notice, **cyclesVary**: "Your recent cycles varied by N days…".
- It looks at the last 6 cycles of 10–90 days (at least 4 are needed).
- It drops the single cycle furthest from the median, then measures max − min.
- It fires at 10 days or more. One unusually late period does not trigger it.
- It is **off** for PCOS and perimenopause (`ModeRules.cycleVariationDays = null`), because those modes expect variation and already have wider cycle-length limits.

### Reminders (Settings → Reminders)

| Reminder | When | Options |
|---|---|---|
| Period | The predicted start minus the lead days, at the chosen time | Time; 0, 1, 2, 3, 5 or 7 days before (default 2) |
| Fertile window | The estimated window start minus the lead days. If this cycle's window has already started, the next cycle's. Text says "not a method of contraception". | Time; days before (default 1) |
| Medication | Each due dose in the next 30 days, at that medication's own time. Skips today if the dose is already marked. | Times set per medication (Phase 4 data) |
| Product change | N hours after the last product added **today** | 2–8 hours (default 6) |

- **All off by default.** Turning one on asks for notification permission if it has not been granted yet.
- **Discreet mode** (Settings) makes every notification "Tithi · You have a reminder." and the widget "Day N · Tithi".
- **How it's built:**
  - `ReminderPlanner` is a pure function from (now, settings, cycle snapshot, medications, doses, last product change) to a sorted list of notifications.
  - It plans up to 30 days ahead, with at most 400 notifications (Android allows 500).
  - `ReminderSync` replaces the scheduled set only when the plan changes. It runs one call at a time. On failure it reports the error, shows "Reminders could not be scheduled" and retries next time.
- **Kept up to date:** any change to logs, settings or medications re-plans automatically through Riverpod. When the app returns to the foreground, it re-reads the time zone and reschedules if it changed.
- **Android:**
  - `ScheduledNotificationBootReceiver` reschedules after reboot and app update.
  - All alarms are `AllowWhileIdle`, so they work in Doze.
  - Medication reminders use exact alarms when the user allows them; the screen has an "Allow" card.
  - Notifications use lock-screen visibility "private".

### Home-screen widget

- **The widget itself:** `TithiWidgetProvider.kt` (Kotlin, RemoteViews) shows a moon icon and two lines. It follows light and dark mode, and tapping it opens the app.
- **What Flutter stores:** `WidgetPayload` holds a line pair for **each of the next 35 days**, keyed by epoch day. The widget picks today's pair itself, so it changes at midnight without the app running. It redraws on `TIME_SET` and `TIMEZONE_CHANGED`, and a scheduled update runs at 00:01 each day.
- **Privacy:** Tithi stores widget data **only while a widget is placed**. When the widget is removed, `onDisabled` deletes the data.
- **Wording:** predicted days read "Period expected", never as fact.

### Planner (new tab)

- **The view:** the next 28 days, each with the phase, "period likely", "fertile window (estimate)" and the user's plans. Days beyond the current prediction are marked "rough estimate", and the view projects at most 2 cycles ahead.
- **Adding a plan:** each plan has a title, a category (workout, work, social, self-care, travel, other), a date and notes. The editor suggests **up to 3 good days**:
  - **Workout, work and social:** the user's own two highest-energy phases, when Insights has enough mood and energy data, otherwise general guidance.
  - **Self-care:** around the period and late luteal.
  - **Travel:** days outside the predicted period.
  - Every suggestion says why. The user can pick any date.

### Database (schema v4)

- **New tables:** `reminders` (one row per type, unique) and `planner_events`.
- **New column:** `product_logs.last_changed_at`.
- **Migration:** the v3 → v4 step creates both tables, adds the column and seeds the default reminder rows. Seeding was split into `seedSymptoms` and `seedReminders`, so the v2 → v3 step no longer writes to a table that doesn't exist yet. Tests caught that bug.

### Navigation

The app now has five tabs: Today, Calendar, Planner, Insights, Settings. Reminders live at `/settings/reminders`.

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Notifications still fire after reboot, timezone change and battery optimisation (steps documented) | 🟡 **Steps documented; device run pending phone test** | [`docs/NOTIFICATIONS_TEST_STEPS.md`](NOTIFICATIONS_TEST_STEPS.md) covers permission, on-time delivery, reboot, app update, time zone change, battery optimisation (Optimised, Restricted, vendor savers), each reminder type, discreet mode and the widget.<br>**Automated, passing:**<br>• `reminder_sync_test.dart` (6): a new time zone reschedules the same plan at the same wall-clock times; same zone does nothing; failure is reported, then retried.<br>• `outside_app_sync_test.dart`: a new zone found on return reschedules everything.<br>• `reminder_planner_test.dart` (21): every reminder type, lead days, horizon, cap, discreet text, the fertile window rolling to the next cycle, medications skipping a dose already marked.<br>**Native side:** the boot and package-replaced receivers are in the manifest.<br>**Honest limit:** after a time zone change, scheduled reminders keep their original moment until Tithi is next opened. This is documented in the test steps. |
| 2 | Pattern detection enforces minimum data and shows confidence | ✅ **Pass** | `pattern_detector_test.dart` (21): each insight below its minimum returns "needs more data" with have and need counts (fewer than 3 cycles; symptoms seen in only 2 cycles; fewer than 12 mood days; enough days but 1 cycle; under 3 logs in a phase). Confidence steps: 3 low, 4–5 medium, 6+ high; mood by logs and cycles. Excluded cycles, the last-12 window and the current unfinished cycle are all tested.<br>`insights_screen_test.dart` (5): with no history every card says how much it needs; cards show the confidence chip and "Based on…". |
| 3 | Widget updates correctly and respects discreet mode | ✅ **Pass in tests; device run pending phone test** | `widget_payload_test.dart` (12): today's line, period day, predicted period reads "expected", **discreet shows only the day number, with no period, phase or cycle words**, the JSON shape the Kotlin side reads, nothing stored without a widget, midnight updates scheduled, turning on discreet replaces the stored words, removal clears it.<br>`outside_app_sync_test.dart` (6): the widget gets today without cycle words in discreet mode; nothing is stored with no widget; a widget placed while Tithi was in the background is filled on return; logging a new period updates both widget and reminders; discreet makes every notification neutral.<br>Device steps are in section 9 of the test steps. |
| 4 | Every alert includes "not a diagnosis" wording | ✅ **Pass** | **New alerts:** the `cyclesVary` notice uses the Today notice card, which always shows "This is not a diagnosis." The Insights irregular-cycle text has it directly underneath, and the PMS card keeps it. The screen footer ends with it.<br>**Tests:** `insights_screen_test.dart` asserts it under the irregular card and in the footer. `home_modes_test.dart` / `home_screen_test.dart` assert it on notices.<br>**Fertility:** the fertile-window notification says "It is an estimate, not a method of contraception." (`reminder_planner_test.dart` asserts it). So does the reminder setting.<br>**Copy:** [`docs/COPY_REVIEW.md`](COPY_REVIEW.md) is extended to all 416 strings. |

### Standing checks

| Check | Result |
|---|---|
| `flutter analyze` | ✅ No issues found |
| `dart format --set-exit-if-changed` | ✅ Clean |
| `flutter test` | ✅ **537 passed, 0 failed** (Phase 4: 404) |
| Coverage, generated code excluded | ✅ **91.2%** (4554 / 4994 lines). The biggest uncovered file is `notification_gateway.dart` (48 lines): plugin calls that only run on a device. |
| Generated code up to date | ✅ `gen-l10n` and `build_runner` produce no diff |
| `flutter build apk --debug` | ✅ Built in 215 s (clean Gradle after new plugins), 222.0 MB |

### New tests

- **Domain:**
  - `reminder_planner_test` (21), `reminder_sync_test` (6), `reminder_repository_test` (6)
  - `pattern_detector_test` (21), `phase_forecast_test` (14: forecast and suggestions)
  - `planner_repository_test` (5), `widget_payload_test` (12)
  - `product_repository_test` (+5: change time)
  - `mode_advisor_test` (+7: cycle variation), `mode_rules_test` (variation limits per mode)
- **Screens:**
  - `reminders_screen_test` (8), `planner_screen_test` (7), `insights_screen_test` (5), `outside_app_sync_test` (6)
  - `layout_test`: the planner, plan editor, insights and reminders with every switch on, at 360 × 640 dp and 1.0× / 2.0× text
- **Migration:** v1, v2 and v3 → v4 schema checks against the generated snapshot, plus a v3 → v4 data test that checks every existing row survives and the reminder defaults are seeded.

### Bugs found by the tests

- **Fertile reminder went missing mid-window.** Once this cycle's window had started, nothing was scheduled. It now plans the next cycle's window.
- **One late period would have triggered "cycles vary".** The single outlier is now dropped before measuring.
- **"Follicular phase phase".** Phase labels already contain "phase", so the duplicated word was removed from the planner and widget strings.
- **Migration crash.** v2 → v3 seeded reminders before the table existed (see above).
- **Android build:** `flutter_local_notifications` needs compileSdk 37 and core library desugaring. Both are now set.

## 3. Pending on the phone

- Run every step in [`NOTIFICATIONS_TEST_STEPS.md`](NOTIFICATIONS_TEST_STEPS.md) and record the results here.
- Still pending from earlier phases: encryption at rest (`integration_test/app_launch_test.dart`) and the 60 fps profile run (`integration_test/performance_test.dart`).

## 4. Next

Phase 6: on-device AI. That means a synthetic data generator, a personalised predictor exported to TFLite with a safe fallback to the baseline, anomaly detection, correlations, a mood and energy forecast, a template-based assistant, and an evaluation report per cycle profile.
