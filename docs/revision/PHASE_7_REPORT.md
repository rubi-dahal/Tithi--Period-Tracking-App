# Revision, Phase 7: import, "Is your period here?", planner notes, the Today card, haptics and motion

Items 9 to 13 of [REVISION_BRIEF.md](REVISION_BRIEF.md). You asked me to finish every phase before checking, so the brief's two pauses in this phase (after items 9 to 11 and after 12 to 13) were skipped. Everything is in this one report.

## 1. What changed

### Item 9: Import period history (CSV)
- **Where:** Settings → Your data → **Import period history (CSV)** (`/settings/import`).
- **Picking the file:** the file comes from Android's system picker (`ACTION_OPEN_DOCUMENT` through the existing file gateway), so **no storage permission** is needed. A test checks every manifest for it.
- **Parsing** (`csv_reader.dart`) follows RFC 4180: quoted fields, `""` escapes, line breaks inside quotes, a BOM, CR, LF or CRLF, and a `,`, `;` or tab separator (whichever the first line uses most).
  - **Hard limits:** 5 MB, 50,000 rows, 200 columns, 10,000 characters a field.
  - The picker refuses a file over 5 MB before reading it. A NUL byte or broken quoting is "couldn't be read as a CSV file". Every problem becomes a clear message, never a crash.
- **Columns:** the user chooses whether each row is **a period** (start date, optional end date) or **a day** (date, plus a flow column and/or a period yes/no column). Dropdowns are pre-filled from the header names ("start", "end", "flow", "date", "period") and can be changed.
  - **The one preset is Tithi's own spreadsheet export.** I could verify its format from our own code. I had no documented samples of other apps' exports, so as the brief asks, those rely on mapping, not guessing.
- **Dates** (`date_formats.dart`): ISO (2025-12-31, 2025/12/31), day-first, month-first (with `/`, `.` or `-`), and named months ("3 Apr 2025", "April 3, 2025", "03-Apr-2025"). Two-digit years are refused.
  - When both day-first and month-first fit every date in the column (03/04/2025), the user must choose, with a **live reading** of the first three dates under each choice. **Preview** stays off until they do.
  - If one reading fails anywhere (a 13 or a 31 in the first position), the other is used.
- **Preview** (`import_plan.dart`): new periods (each with its range), flow days, and every skipped row with its line number and a reason:
  - no date, or date not recognised;
  - ends before it starts;
  - in the future;
  - repeats an earlier row, or overlaps an earlier row;
  - already in Tithi, or overlaps a period already in Tithi (which is kept as it is).
- **Merging safely:** nothing already in Tithi is changed. A day that already has a log keeps the user's entry; the preview counts these. An unrecognised flow value is left out and counted.
  - **Day layout:** consecutive days that are marked as period or have a flow heavier than spotting become one period. Spotting alone is saved as flow but doesn't start a period.
  - **No end date:** the newest period, if it started ≥ 10 days ago, gets the user's typical length, and the preview says so ("You can change it in the calendar"). A recent open one stays ongoing.
- **Import** is one transaction. Each import gets an `import_batches` row, and every period and day log it adds carries that `import_batch_id`.
- **Undo last import** removes exactly those rows. **Anything the user edits afterwards loses the tag**, so their own changes survive an undo.
- **After import:** the cycle, prediction, insight and widget streams watch the same tables, so Today, the calendar, insights and the widget refresh at once (the same pipeline as item 3). A test checks Today after an import.

### Item 10: "Is your period here?"
- **The rule** (`late_period.dart`): the question is asked from the end of the predicted range + the mode's grace days + a **confidence margin**:

  | Confidence | Margin |
  |---|---|
  | high | 0 days |
  | medium | 2 days |
  | low, or irregular cycles | 4 days |

  It is asked only while the engine says *late*, so never once a period is logged.
- **Never asked** in pregnancy or postpartum (paused), menopause (not predicting), or with an active hormonal **patch, ring or injection**, which often stop bleeding by design. The **pill is not** in that list: its withdrawal bleed is regular.
- **The Today card asks** with four answers:
  - **Yes, it started today:** saved through `PeriodEditor.check/plan` and `PeriodService.save`, the same path as the calendar. Anything needing a decision (an overlap) opens the period editor.
  - **It started earlier:** opens the period editor at yesterday, ongoing. It is hidden if the last period began yesterday.
  - **Not yet:** asks again in **2 days** (`late_snoozed_until`). The days late keep counting in the card's text.
  - **Remind me tomorrow:** asks again in 1 day.
- **The info card** appears **7 days past the expected date** (10 when confidence is low or cycles are irregular). It is calm and non-diagnostic and links to Ask Tithi, which opens with the "Why is my cycle late?" answer (`/insights/ask?q=late`).
  - In discreet mode it is folded behind "Learn more", because it names pregnancy.
- **The notification:** Settings → Reminders → **Is your period here?**, **off by default**, at 19:00 (can be changed).
  - The planner schedules **one** notification at a time: on the first day the question applies, or the next day once today's time has passed. The plan is rebuilt on every data change and when the app opens, so there is **at most one a day**, and it stops once a period is logged or the question is snoozed.
  - It uses the discreet title and body in discreet mode and never includes the name.
- **Schema v9:** the reminder row is seeded by the migration, `settings.late_snoozed_until` is added, and the seeding now stores each type's default time.

### Item 11: Planner notes
- `PlanNote.forDate`: inside the **Add/edit plan form only**, under the date, a soft note appears when the chosen day falls in the predicted start range or a likely period day, or in the estimated fertile window.
  - **Wording:** "Your period may start around then." For the fertile window: "This may be in your estimated fertile window. It is not a method of contraception."
  - **"This is a rough estimate."** is added when confidence is low or the day is past the next prediction.
- It never blocks saving, and the main planner still shows only "Add plan" and the plans. Tests cover both.

### Item 12: The Today card
- **One card** (`today_card.dart`) **replaces** Today's moon header, the "Log today" button and the tips card, so the home screen has fewer cards than before. It shows the moon, "Day N", the phase name and **one next step**.
- **The next step** (`NextActions.pick`, unit-tested):
  1. no data yet → "Welcome to Tithi" + **Add a period**;
  2. a late period → "Is your period here?";
  3. today not logged → "How are you today?" + **Log today**;
  4. a medication due today and not yet marked (lowest id first) → "Iron is due today" + **Mark as taken** (logs the dose);
  5. the phase tip;
  6. otherwise **Edit today's log**.
- **Every mode works:** pregnancy and postpartum keep the card with "Log how you feel whenever you like" (no predictions), and condition modes use their own grace days for the late question.
- **Discreet mode:** neutral phase names, "Has it started?", "Add a date", "Something to take today" (no medication name), and a general wellbeing tip instead of the phase tip.
- The removed "late" and "no data" status cards are now part of this card.

### Item 13: Haptics and gentle motion
- **Haptics:** a light impact on saving a log, saving a period (calendar and editor), "Yes, it started today", Mark as taken, a finished import, and **every switch**. All 12 switches now use `TithiSwitchTile`.
  - **Settings → Gentle vibrations** (`haptics_enabled`, on by default) turns them all off. The calls never wait on the platform.
- **Motion:**
  - the moon eases into today's shape over 1.6 s;
  - the next step cross-fades in 250 ms;
  - page transitions are Material's fade-forwards, shortened to **250 ms** (`MotionAwarePageTransitionsBuilder`).
- **Reduce motion:** Android's *Remove animations* and **battery saver** both turn motion off. `MotionScope` sets `disableAnimations` under battery saver (read from `PowerManager.isPowerSaveMode` at start and on every resume), and every animation checks `reduceMotion(context)`. Transitions become instant and the moon stands still.

### Code
| | Files |
|---|---|
| New | `lib/features/data_import/`: `domain/csv_reader.dart`, `domain/date_formats.dart`, `domain/import_plan.dart`, `data/import_service.dart`, `import_providers.dart`, `presentation/import_screen.dart`<br>`lib/features/cycle_engine/domain/late_period.dart`<br>`lib/features/home/domain/next_action.dart`, `home/presentation/today_card.dart`<br>`lib/features/planner/domain/plan_note.dart`<br>`lib/core/motion/motion.dart`<br>`lib/core/widgets/tithi_switch_tile.dart`<br>`drift_schemas/default/drift_schema_v9.json` |
| Changed | `tables.dart`, `app_database.dart` (v9)<br>`app_settings.dart` and its repository (haptics, snooze)<br>`reminder.dart`, `reminder_planner.dart`, `reminder_providers.dart`, `reminders_screen.dart` (the late notification)<br>`home_screen.dart` (Today card)<br>`planner_screen.dart` (note)<br>`assistant_screen.dart` and `router.dart` (`?q=` intent, import route)<br>`settings_screen.dart` (haptics, import)<br>`app.dart` and `tithi_theme.dart` (motion)<br>`device_security.dart` and `MainActivity.kt` (battery saver)<br>`file_gateway.dart` (size limit on open)<br>the cycle and day-log repositories (edits clear the import tag)<br>every screen with a switch<br>ARB: about 100 new strings, 4 removed |
| Tests | **New:**<br>`late_period_test`, `next_action_test`<br>`csv_reader_test`, `date_formats_test`, `import_plan_test`, `import_service_test`, `import_screen_test`<br>`today_card_test`<br>`plan_note_test`<br>`motion_test`<br>**Extended:**<br>`reminder_planner_test` (late notification)<br>`migration_test` (v8→9, pairs 1→9, 6→9, 8→9)<br>`planner_screen_test` (note)<br>`home_screen_test`, `layout_test` (import screen, Today card)<br>and the tests that followed the Today card change |
| Schema | v9: `import_batches` table; `import_batch_id` on `cycles` and `day_logs`; `settings.haptics_enabled` and `late_snoozed_until`; the late reminder row. |

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Import: unit tests for date formats (incl. ambiguous day/month), duplicates, overlaps, malformed rows, empty file, huge file, undo; predictions recompute; no network; no storage permission | ✅ **Pass** | `date_formats_test`: ISO, day-first, month-first, named months, ambiguity detection, impossible dates, two-digit years refused.<br>`csv_reader_test`: quoting, separators, BOM, line endings, empty, NUL byte, broken quotes, size, row, column and field limits.<br>`import_plan_test`: duplicates and overlaps in the file and with Tithi, end before start, future dates, flow mapping, the day layout, estimated end.<br>`import_service_test`: one transaction, tags, undo keeps user edits.<br>`import_screen_test`: Tithi preset → preview → import → undo; ambiguous dates need a choice with the live sample; skipped-row report; empty, not-text and too-large files; Today shows the imported history.<br>**No network:** the existing `no_network_test` still passes, and the import code has no network imports.<br>**No storage permission:** the manifest test passes. |
| 2 | Late prompt: unit tests for trigger logic (on time, 1 day late, several days late, low-confidence widening, pregnancy/postpartum/menopause suppressed, snooze, max one notification per day); copy review calm and non-diagnostic | ✅ **Pass** | `late_period_test`: on time; 1 day late at high confidence; medium +2; low or irregular +4; PCOS grace; info card at 7 and 10 days; pregnancy, postpartum and menopause never; hormonal patch, ring or injection never (pill does not count); snooze 2 days and 1 day; an old snooze changes nothing.<br>`reminder_planner_test`: one notification, on the first ask day; after today's time it moves to tomorrow; off by default; none without an ask day; discreet words.<br>Copy: [COPY_REVIEW.md](../COPY_REVIEW.md#revision-phase-7-strings-import-late-prompt-today-card-haptics). |
| 3 | Planner warnings: note only in the Add plan form, only inside a predicted range, never blocks saving, main Planner shows no dates | ✅ **Pass** | `plan_note_test` (fertile, period range, projected = rough, low confidence = rough, quiet day none, no predictions none).<br>`planner_screen_test`: the note shows and hides as the date changes, the plan saves with the note showing, the list has no dates or phases afterwards, and there is no note without predictions. |
| 4 | Today card: unit tests for the priority order; renders for new users, each mode, discreet mode, 200% text, dark mode | ✅ **Pass** | `next_action_test` (the full order and its edge cases).<br>`today_card_test`: new user (and discreet), day and phase, neutral words, dark mode, tip, medication mark taken, discreet medication, all four late answers, the info card and its discreet fold, Ask Tithi, and every life-stage and condition mode.<br>`layout_test`: Today with predictions and Today late at 200% text, 360 dp, English and Nepali. |
| 5 | Haptics and motion: toggle works, animations off under reduce-motion, 60 fps in profile mode | ✅ **Pass** (60 fps: ⏳ **pending phone test**) | `motion_test`:<br>• a switch sends `HapticFeedback.vibrate`; after turning **Gentle vibrations** off, none;<br>• `reduceMotion` is true under Android's *Remove animations* and under battery saver;<br>• transitions are instant when motion is reduced and 250 ms otherwise.<br>**60 fps:** no emulator here. The moon animates one painter for 1.6 s once, and the step switch is a single fade. Checks are in `PHONE_TEST_GUIDE` §5f. |
| 6 | `flutter analyze` 0 issues, all earlier tests still pass | ✅ **Pass** | **No issues found.** **1107 passed, 0 failed** (978 after Phase 6). |

### Decisions to check
- **The late notification is off by default.** The card on Today always asks; the notification is an opt-in in Reminders.
- **Hormonal methods that stop bleeding** (patch, ring, injection) silence the question. The pill doesn't.
- **Only Tithi's own export is a preset.** Other apps' files use column mapping with names pre-filled. I didn't add presets I couldn't verify from a documented sample.
- **An open-ended imported period** (started ≥ 10 days ago) is saved with the typical length, and the preview says so.
- **The Today card replaced three things** (the moon header, the log button and the tips card), so it adds no card to Today.
- **Brief pauses skipped:** the brief asks to stop after items 9 to 11; you asked me to finish first, so this report covers all five items.

## 3. Commands
```sh
dart run build_runner build --delete-conflicting-outputs
dart run drift_dev make-migrations
flutter gen-l10n
flutter analyze
flutter test
```
