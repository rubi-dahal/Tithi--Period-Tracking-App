# Revision, Phase 1: audit and plan

The 13 changes in `revision.md`, checked against the code at commit `5dd2653`. **No app code was changed in this phase.** The only new files are this plan and the logo concepts in [logo/](logo/).

## 1. What the code does today

| Area | Today | What that means for the revision |
|---|---|---|
| Theme | One palette, "Dusk": indigo, rose and gold, so **three hues**. `ThemeChoice {dusk, sageNight, highContrast}` is saved in settings but **never applied**; there is no theme picker. Fonts: Fraunces (headings) and Inter (body), with Noto Sans Devanagari as the fallback for Nepali. | Item 1 replaces the palette and the enum. Saved `dusk` values need a data migration. |
| Hard-coded colours | 10 places in 4 Dart files: `moon_phase.dart` (3), `calendar_screen.dart` (1), `partner_share_screen.dart` (2), `pdf_report_renderer.dart` (4). Also `android/.../values*/colors.xml` (widget and discreet icon) and `launch_background.xml`. | Small and well contained. |
| Phase colours | `PhaseColors` gives each phase **its own hue** (rose, violet, gold, blue). Used in `home_screen.dart` and `calendar_screen.dart`. | Must become tone steps plus a glyph and a label. |
| Ask Tithi | The suggestion chips are drawn **on every visit, even under answers** (`assistant_screen.dart:128-145`). The chat is kept in memory only: leaving the screen or restarting clears it. There is no "clear chat" button. | The new flag must survive leaving the screen, a restart, and a restore. |
| Calendar | Periods are created **only by logging flow day by day** (`PeriodSync`). Tapping a past day opens the daily log. There is no way to add, edit or delete a whole period, or to enter a start and end date directly. | Item 3 is new UI on top of the existing `CycleRepository` (`add`, `update`, `delete` already exist). |
| Predictions | The engine, the AI model (Layer B), insights, the widget and Ask Tithi all read the same `cyclesProvider` stream. | Backfilled periods automatically improve predictions and refresh every screen. No second pipeline is needed. |
| Logo | The launcher still uses the **default Flutter icon**. A discreet "Planner" icon exists. | Item 4 is new. |
| Partner share | **Already built in Phase 7.** Pick fields (none picked by default): next period, period now, phase, fertile window, mood and energy, symptoms. The message is sent as text through the share sheet, with an optional QR code. | Item 5 extends this screen; it is not a new feature. See question 2. |
| Weight | Nothing exists. | Item 6 is all new. |
| Name and greeting | Not stored. The home app bar shows today's date. | Item 7 is new. |
| Planner | The main screen lists **the next 28 days**. Each row shows the date, the expected phase, notes such as "Period likely", "Fertile" or "Rough estimate", and a "+" button. Plans further ahead appear under "Later". The Add plan form has the date picker and "good days" suggestions. | Item 8 removes the 28-day list. See question 3. |
| File picking | `file_picker` (Android's system picker, no storage permission) is already used to restore backups. Tithi's own CSV export has documented columns. | Item 9 reuses the picker. A one-tap preset is possible **only for Tithi's own CSV**. |
| Late period | The engine already reports `EngineStatus.late` and `daysLate`. Home shows a plain "Period is N days late" card with no actions and no notification. | Item 10 replaces that card. |
| Home | Moon header (cycle day and phase), "Log today" button, next-period card, fertile card, life-stage card, condition notices, PMS card, tips card. | Item 12 must not add clutter (see 4.5). |
| Haptics and motion | No haptics. Only Flutter's default page transitions. | Item 13 is new. |

## 2. Files each change touches

Each item lists only the files it changes or adds; their tests are listed with them. ARB means `lib/l10n/app_en.arb` and `lib/l10n/app_ne.arb`: every new string gets an English and a Nepali version.

### Item 1: monochrome feminine UI (Phase 6)
- **New** `lib/core/theme/tithi_tokens.dart`: every colour, type style, radius, spacing, elevation and motion duration, for 3 palettes × light/dark.
- **Rewritten** `lib/core/theme/tithi_theme.dart` (built from the tokens) and `tithi_colors.dart` (`PhaseColors` becomes `PhaseStyle`: tone step, glyph, marker style and label).
- **New** `lib/core/widgets/phase_marker.dart` (filled, outlined or dotted marker plus moon glyph) and `lib/core/widgets/floral_accent.dart` (subtle crescent or sprig ornament).
- `lib/core/widgets/moon_phase.dart`: colours from the tokens.
- **Screens restyled through the theme, and checked one by one:**
  - home, calendar (cells, legend and painter)
  - daily log and log sections, pain map, body diagram
  - insights and its widgets, ML cards, Ask Tithi
  - planner, medications, reminders
  - report, CSV export, backup, partner share
  - security, lock screen, PIN pad, delete-all
  - settings, onboarding, startup error
- `lib/app/app.dart`: palette and light/dark wiring.
- `settings_screen.dart`: palette picker with a live preview.
- `pdf_report_renderer.dart`: PDF colours from the tokens, printer-friendly.
- `notification_gateway.dart`: accent colour.
- `android/app/src/main/res/values*/colors.xml`, `layout/tithi_widget.xml`, `drawable/widget_*.xml`, plus the widget gateway and payload: widget colours follow the chosen palette.
- `pubspec.yaml` and `assets/fonts/`: add **Nunito** (OFL) as the rounded body font, keep Fraunces for headings, keep Noto Sans Devanagari as the fallback, and remove Inter.
- **Tests:** `accessibility_test.dart` and `layout_test.dart` loop over 6 variants. New: `tokens_test.dart` (contrast of every text and background pair, computed) and `no_hard_coded_colors_test.dart` (fails if `Color(0x`, `Colors.` or `PdfColor` appears outside the theme folder). Golden tests for the key screens, plus a grayscale calendar golden.

### Item 2: Ask Tithi tips only the first time (Phase 2)
- `assistant_screen.dart`: show the chips only while `askTithiSuggestionsSeen` is false, and set it on the first send or when leaving the screen.
- `app_settings.dart`, `tables.dart`, `drift_settings_repository.dart`: the new field.
- `database_dump.dart`: a restore keeps this install's flag (seen stays seen).
- `settings_screen.dart`: "Show Ask Tithi tips again".
- ARB strings.
- **Tests:** `assistant_test.dart` (first open, after a restart, after leaving, after a restore) and `settings_screen_test.dart`.

### Item 3: add, edit and delete periods in any month (Phase 3)
- **New** `lib/features/cycle_engine/domain/period_editor.dart`: pure validation. Checks: end before start, a future date, an ongoing period that isn't the latest, over 10 days (warning only), and overlaps (offer to merge).
- **New** `lib/features/calendar/presentation/period_sheet.dart`: the Add or Edit period bottom sheet, with start and end pickers that cover any past year, an "ongoing" switch, a warning line and a merge dialog.
- `calendar_screen.dart`:
  - an "Add period" button;
  - tapping a day opens a small menu: "Log this day", "Period started here", "Period ended here", or "Edit / delete this period" when the day is in a period;
  - month and year jumps for older history.
- `calendar_month.dart`: an ongoing period is drawn up to today.
- `drift_cycle_repository.dart`: `merge` and `replaceRange` in one transaction.
- `period_sync.dart`: unchanged, so flow logging works as before. A period added by date range does not invent flow levels.
- `home_widget/widget_sync.dart`: check that it refreshes on cycle changes (it watches the snapshot).
- ARB strings.
- **Tests:**
  - `period_editor_test.dart`: 12-month backfill, overlap, end before start, ongoing, over 10 days, delete.
  - `period_recompute_test.dart`: predicted range and cycle averages before and after each change, with the new values asserted.
  - `calendar_period_test.dart`: widget tests.
  - `integration_test/calendar_period_test.dart`: add in a past month, edit, delete.

### Item 4: logo (Phase 6, after you pick)
- **New** `assets/brand/tithi_logo.svg` and `tithi_mark.svg`, plus `tithi_icon_foreground.png`, `tithi_icon_background.png`, `tithi_icon_monochrome.png` and `play_store_512.png`.
- `android/app/src/main/res/mipmap-*` and `mipmap-anydpi-v26/ic_launcher.xml`: adaptive icon with foreground, background and monochrome layers, generated by **flutter_launcher_icons** (new dev dependency).
- `drawable/launch_background.xml` and `values-v31/styles.xml`: splash screen via **flutter_native_splash** (new dev dependency), including the Android 12+ splash.
- `drawable/ic_stat_tithi.xml`: notification icon redrawn from the mark.
- **New** `lib/core/widgets/tithi_mark.dart`: the in-app header mark, used on onboarding, lock screen and home.
- The discreet "Planner" icon is unchanged.
- **Tests:** a golden of the mark at 48 px, and a check that the adaptive icon XML has all three layers.

### Item 5: share with partner (Phase 5)
- `partner_share.dart`: add a name field (off unless picked) and a `discreet` flag with neutral wording.
- `partner_share_screen.dart`:
  - a summary card that renders to an image (`RepaintBoundary` to PNG, shared with `share_plus`);
  - a "how to support" line;
  - a "Include my name" switch;
  - a discreet-mode wording preview.
- `file_gateway.dart`: `shareImage` (cache file, deleted after sharing).
- ARB strings.
- **Tests:** `partner_share_test.dart` (nothing picked by default; the card contains only the picked fields; discreet wording; name excluded unless chosen), a light and dark golden of the card, and `no_network_test.dart` (unchanged, must still pass).

### Item 6: weight (Phase 4)
- **New** `lib/features/weight/`:
  - `domain/weight_entry.dart`: kg stored, kg and lb shown.
  - `domain/weight_analysis.dart`: change over 7, 30 and 90 days and since the start; comparison within the same phase; the sharp-change note (more than 5% in 30 days); goal progress.
  - `data/drift_weight_repository.dart`, `weight_providers.dart`.
  - `presentation/weight_screen.dart`: trend chart drawn with `CustomPaint` (no new chart package), changes, goal.
  - `presentation/weight_log_field.dart`.
- `pattern_detector.dart` and `insights_screen.dart`: "Your weight usually rises a little before your period", with a confidence chip and a "why" line, only when the data supports it.
- `daily_log_screen.dart`: a weight field, only when weight tracking is on.
- `settings_screen.dart`: on/off, kg or lb, goal.
- `router.dart`: the `/insights/weight` route.
- `doctor_report.dart`, `export_data_loader.dart`, `pdf_report_renderer.dart`, `report_screen.dart`: an optional weight section.
- `csv_exporter.dart`: a `weight_kg` column. Old Tithi CSVs stay importable.
- `tables.dart` and `app_database.dart`: the migration.
- ARB strings.
- `docs/COPY_REVIEW.md`: weight copy review.
- **Tests:** `weight_analysis_test.dart`, `weight_screen_test.dart` (hidden when off), the migration test, `backup_service_test.dart` (round trip), `data_wiper_test.dart` (removed), `no_network_test.dart`.

### Item 7: name and greeting (Phase 2)
- **New** `lib/features/home/domain/greeting.dart`: pure function (time → part of day), using the boundaries in `revision.md`.
- `home_screen.dart`:
  - the greeting heading under the app bar; the date moves to a small line;
  - it updates on resume and at the next boundary, using one timer rescheduled to the next boundary rather than polling.
- `onboarding_screen.dart` and `onboarding_service.dart`: a "What should we call you?" page with a Skip button.
- `settings_screen.dart`: edit the name.
- `app_settings.dart`, `tables.dart`, `drift_settings_repository.dart`: the `userName` field.
- `reminder_providers.dart`, `widget_payload.dart`, `widget_sync.dart`: a check that the name is never used. The name is never passed to the widget or notifications, in any mode, which is stricter than the request.
- `assistant.dart`: the name is never passed to Ask Tithi. Ask Tithi is on-device anyway.
- ARB strings.
- **Tests:**
  - `greeting_test.dart`: 04:59, 05:00, 11:59, 12:00, 16:59, 17:00, 20:59, 21:00, plus empty, long, emoji and Nepali names.
  - `home_screen_test.dart`: greeting with and without a name; updates on resume.
  - `onboarding_test.dart`: name and skip.
  - `reminder_planner_test.dart` and `widget_payload_test.dart`: the name is absent.

### Item 8: Planner with only "Add plan" (Phase 2, after question 3)
- `planner_screen.dart`:
  - remove `_DayRow`, the 28-day forecast list, the phase notes and the "Later" header;
  - add a prominent "Add plan" button, your plans as a simple list, and an empty state;
  - the date picker, and the "good days" suggestions, stay inside the form.
- `phase_forecast.dart`: still used by the form and by item 11; it is not deleted.
- Plan storage and the repository are unchanged. Plans have no notifications today, so there is nothing to keep working there.
- ARB: remove unused strings, add the empty state.
- **Tests:** `planner_screen_test.dart` rewritten: no date rows, no phase text, plans listed, add/edit/delete still work. A golden of the main screen.

### Item 9: CSV import (Phase 7)
- **New** `lib/features/data_import/`:
  - `domain/csv_reader.dart`: RFC 4180 parser with quotes and BOM, and limits of 5 MB and 50,000 rows.
  - `domain/date_format_detector.dart`: candidate formats; ambiguous day/month is flagged.
  - `domain/import_plan.dart`: rows to periods, duplicates, overlaps, skipped rows with reasons.
  - `domain/tithi_csv_preset.dart`: the only preset, Tithi's own export.
  - `data/import_service.dart`: one transaction, tagged with a batch id.
  - `presentation/import_screens.dart`: pick, map columns, confirm the date format with a live preview, preview and report, done, undo.
- `settings_screen.dart` and `router.dart`: "Import data" at `/settings/import`.
- `tables.dart` and `app_database.dart`: the migration.
- `file_gateway.dart`: open with a CSV MIME filter.
- ARB strings.
- **No presets for other apps.** None publishes a documented export format I can check, so column mapping is used instead of guessing.
- **Tests:** `csv_reader_test.dart`, `date_format_detector_test.dart`, `import_plan_test.dart` (duplicates, overlaps, malformed rows, empty file, huge file), `import_service_test.dart` (undo; predictions recompute), `import_screen_test.dart`, `no_network_test.dart`, and a manifest test that no storage permission is requested.

### Item 10: "Is your period here?" (Phase 7)
- **New** `lib/features/cycle_engine/domain/late_period.dart`: pure trigger logic covering:
  - the confidence-based widening;
  - the "several days late" threshold;
  - suppression in pregnancy, postpartum and menopause modes, and when hormonal contraception is logged as a medication;
  - snooze;
  - at most one notification per day.
- `home_screen.dart`: the prompt becomes the Today card's first action (see 4.5). It replaces the current plain late card. The calm info card replaces it at the "several days late" threshold.
- "Yes, it started" uses the item 3 logic (same `period_editor.dart`).
- `reminder.dart`, `reminder_planner.dart`, `reminder_sync.dart`, `reminders_screen.dart`: a `latePeriod` reminder type, off by default like every reminder, with discreet wording and never the name.
- `assistant.dart`: the "learn more" link opens Ask Tithi on the late-period answer, which already exists (`askLate`).
- `app_settings.dart`, `tables.dart`: snooze date and last-notified date.
- ARB strings and a `docs/COPY_REVIEW.md` entry.
- **Tests:** `late_period_test.dart` (every case in the Quality Gate), `home_today_card_test.dart`, `reminder_planner_test.dart`.

### Item 11: soft period warnings in the planner (Phase 7)
- `planner_screen.dart`, form only: an inline note when the picked date falls in the predicted period or fertile range. "may" wording; a "rough estimate" note when confidence is low; saving is never blocked.
- `phase_forecast.dart`: reused.
- ARB strings.
- **Tests:** `planner_screen_test.dart` (note in the form only, never blocks saving, main screen still has no dates).

### Item 12: home "Today" card (Phase 7)
- **New** `lib/features/home/domain/next_action.dart`: priority order (1) confirm a late period, (2) log today, (3) a medication due today and not yet taken, (4) the phase tip.
- **New** `lib/features/home/presentation/today_card.dart`.
- `home_screen.dart`: the Today card **replaces** the moon header and the "Log today" button. Home ends up with one card fewer, not one more.
- `medication_schedule.dart`: reused to find "due today".
- ARB strings.
- **Tests:** `next_action_test.dart` (priority order), `today_card_test.dart` (new user, each mode, discreet, 200% font, dark).

### Item 13: haptics and gentle motion (Phase 7)
- **New** `lib/core/motion/motion.dart`:
  - a `reduceMotionProvider` from `MediaQuery.disableAnimations` and battery saver;
  - a `Haptics` helper that respects the setting.
- `MainActivity.kt`: `isPowerSaveMode` on the existing `tithi/privacy` channel.
- **Haptic calls** in: `daily_log_screen.dart` (save), `period_sheet.dart` (add period), `today_card.dart` ("period started"), and switches through one shared `TithiSwitchTile`.
- `moon_phase.dart`: a slow, optional drift animation, off when motion is reduced.
- `tithi_theme.dart`: 250 ms page and card transitions.
- `settings_screen.dart`, `app_settings.dart`, `tables.dart`: the haptics toggle.
- **Tests:** `motion_test.dart` (animations off under reduce motion; haptics off when the toggle is off), and the `integration_test/perf` driver re-run for 60 fps.

## 3. Database migrations

The schema is at **v5**. One migration per phase that changes it. Each one is generated with `dart run drift_dev make-migrations` and tested on a database already holding a year of data, and old backups are still restorable.

| Version | Phase | Change |
|---|---|---|
| **v6** | 2 | `settings.user_name` (text, nullable, 1–40 chars after trimming)<br>`settings.ask_tithi_suggestions_seen` (bool, default false) |
| **v7** | 4 | New table `weight_logs`: `date` primary key, `kg` real between 20 and 400, `updated_at`<br>`settings.weight_enabled` (bool, default **false**)<br>`settings.weight_unit` (kg/lb, default kg)<br>`settings.goal_weight_kg` (nullable) |
| **v8** | 6 | Theme values renamed to `dustyRose`, `plum`, `lavender`. The data step sets every old value (`dusk`, `sageNight`, `highContrast`) to `dustyRose`. A restore of an older backup maps them the same way. |
| **v9** | 7 | New table `import_batches`: `id`, `created_at`, `file_name`, `row_count`<br>`cycles.import_batch_id` and `day_logs.import_batch_id` (nullable, for Undo)<br>`settings.haptics_enabled` (default true)<br>`settings.late_prompt_enabled` (default true)<br>`settings.late_snoozed_until` and `settings.late_notified_on` (nullable dates)<br>The `latePeriod` reminder row is seeded switched off. |

- **Phases 3 and 5 need no schema change.** Periods use the existing `cycles` table; partner choices are not saved, so nothing is shared by default.
- **Plans need no schema change** if question 3 is answered "keep the date" (see below).
- **Delete-all-data** already removes the whole database file, the keys and the cache, so new tables and columns are covered automatically. A test is added for each.
- **Backups** dump every table automatically and already accept older versions.
- **One exception on restore:** `ask_tithi_suggestions_seen` keeps this install's value, so restoring an old backup never brings the tips back.

## 4. Decisions I'll take unless you say otherwise

1. **Fonts:** Fraunces for headings (already bundled) and **Nunito** for body text, which replaces Inter. Noto Sans Devanagari stays as the Nepali fallback. All are bundled, so they work offline.
2. **No second hue, even for errors.** Errors and destructive actions use the deepest tone of the palette plus an icon and clear words, never colour alone.
3. **Phases without hue:**

   | Phase | Moon glyph | Calendar marker | Tone |
   |---|---|---|---|
   | Period | full moon | filled | darkest |
   | Follicular | waxing crescent | outlined | |
   | Fertile/ovulation | first quarter | dotted ring | |
   | Luteal | waning | thin underline | lightest |

   Every phase also has its text label.
4. **Adding a period by dates** stores the period only. It does not invent flow levels for those days. Deleting a period asks whether to also clear the flow logged on those days, with Yes as the default. Only the most recent period can be ongoing. Start and end can never be in the future.
5. **Late prompt and Today card together.** The late question is the Today card's first action, not an extra card, so "no more cards than this one" holds.
   - **When the prompt appears:** after the end of the predicted range, plus 0 days at high confidence, 2 days at medium, and 4 days at low confidence or with irregular cycles.
   - **The calm info card** appears at **7 or more days past the expected date**, or 10 days at low confidence.
   - Both thresholds are documented and tested.
   - The late notification is **off by default**, like every reminder.
6. **Name:** never shown in notifications or the widget in any mode, not just discreet mode. It is simpler and safer, and the request allows it.
7. **Afternoon slot (12:00–16:59):** kept, as you suggested.
8. **CSV import presets:** only Tithi's own export format. Everything else goes through column mapping.

## 5. Open questions

1. **Logo (item 4):** which of the three concepts? Open [logo/concepts.html](logo/concepts.html) or see [logo/concepts.png](logo/concepts.png).
   - **A. Crescent Bloom:** a crescent cradling a five-petal blossom.
   - **B. Lotus Moon:** an upturned crescent with a lotus rising from it.
   - **C. Four Moons:** a flower whose petals are the four moon phases.
2. **Share with partner (item 5):** this screen already exists. The default plan keeps it and adds:
   - a summary card image;
   - discreet wording;
   - an "include my name" option (off by default);
   - a "how to support" line;
   - the existing QR code stays.

   What did your cut-off note ("Share with partner ma…") mean?
3. **Planner (item 8):** my reading is: remove the 28-day list (dates, phase names, "Period likely / Fertile" notes) and show only "Add plan" and your plans. Plans keep their date, picked inside the form. Should each plan in the list still show its own date as a small line, or only title and note?

## 5a. Your answers (2026-12-16)

| Question | Answer | Effect on the plan |
|---|---|---|
| 1. Logo | **A. Crescent Bloom** | Phase 6 builds the full set from `logo/a_crescent_bloom.svg`: adaptive icon (foreground, background, monochrome), splash, in-app mark, 512×512 Play Store icon. |
| 2. Partner share | **Improve the existing screen** | Phase 5 adds a summary card image, discreet wording, an "include my name" switch (off by default) and a "how to support" line. The QR code stays. |
| 3. Planner list | **Show each plan's own date** | Each plan shows title, optional note and its own date as a small line. No day rows, phases or auto-generated dates. Plans need no schema change. |

## 6. Quality Gate

| # | Check | Result |
|---|---|---|
| 1 | Change-by-change file list shown | ✅ Section 2 |
| 2 | Migration plan shown | ✅ Section 3 (v6–v9) |
| 3 | Your answers to the open questions recorded | ✅ Section 5a |

No code was changed, so the analyzer and tests were not re-run in this phase. The last results, at `5dd2653`: `flutter analyze` reported no issues, and `flutter test` passed 785 tests.
