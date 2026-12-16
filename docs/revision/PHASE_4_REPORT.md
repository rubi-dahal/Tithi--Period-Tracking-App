# Revision, Phase 4: weight tracking

Item 6 of [REVISION_BRIEF.md](REVISION_BRIEF.md).

## 1. What changed

### Off unless the user turns it on
- **Settings → Track weight** (off on every install, and after any upgrade). When off, weight appears nowhere:
  - not in the daily log, Insights, the report screen or the PDF;
  - not in notifications or the widget (it is never shown there, even when on).
- When on, Settings also shows:
  - the **unit** (kg or lb; stored in kg, shown to one decimal);
  - a link to the Weight screen.

### Weight screen (`/weight`)
Opened from Settings, the Insights card or the daily log.
- **Add weight:** a date (any day up to 30 years back) and a weight from 20 to 400 kg (44.1–881.8 lb). A comma works as the decimal point.
  - One weight per day. Picking a day that already has one says so before saving ("Saving replaces it").
- **Latest** weight and its date.
- **Changes** over the last 7, 30 and 90 days, and since the first weight, signed ("+0.4 kg", "−1.2 kg").
  - The comparison weight must be close to the window: no more than half the window again, and at least 3 days. Otherwise it says "Not enough weights yet" rather than passing off an old weight as "a week ago".
- **Trend chart:** the last 90 days, a plain line with dots. The goal is a dashed line, shown only when it is near the data. Screen readers get a sentence instead: count, dates, lowest and highest.
- **Goal (optional):** set, change or remove. Shows a progress bar and "2.4 kg to go", or "Reached". Works in either direction; moving away from the goal shows no progress rather than negative progress.
- **Weight and your cycle:** for each finished cycle, the average of the 7 days before the period is compared with the days between the period and ovulation.
  - Needs 3 cycles with weights on both sides. Before that it says what's missing.
  - Shows confidence (3 cycles low, 4 medium, 6 high), "Based on N cycles" and a "How this works" line.
  - It only says "usually a little higher" if at least 60% of cycles are ≥0.3 kg higher *and* the average is ≥0.3 kg; otherwise "No clear link".
- **Same phase, recent cycles:** the average weight in each phase for the last 3 finished cycles, so like is compared with like.
- **Water-retention note**, always shown: weight often rises a little before a period, mostly water, and usually passes.
- **Sharp-change note:** more than 5% up or down in about 30 days gently suggests mentioning it to a doctor, plus "This is not a diagnosis."
- **Entries list,** newest first. Tap to edit (value or date) or delete.

### Elsewhere
- **Daily log:** a weight field after "More details", only when weight is on. It saves as you type a value in range; clearing it removes that day's weight; an out-of-range value shows an error and isn't saved. It also has a link to the Weight screen.
- **Insights:** a "Weight" card with the latest value, only when on.
- **Doctor report:** an **Include weight** switch, shown only when weight is on and off by default. When on, the PDF gets a Weight section:
  - count, lowest and highest;
  - change from first to last;
  - a date/weight table in the user's unit.
- **Backup and restore:** `weight_logs` and the three settings are included automatically. A backup from before this version restores with weight off, kg and no goal.
- **Delete all data** removes the whole encrypted database file, weights included.

### Wording rules (see [COPY_REVIEW.md](../COPY_REVIEW.md#revision-phase-4-strings-weight))
- No BMI, no "ideal", "healthy", "overweight", "gain"/"loss" judgements, and no diet or exercise advice.
- Changes are numbers only.

### Schema v7 (migration `from6To7`)
| Change | Detail |
|---|---|
| New table `weight_logs` | `date` (primary key, epoch day) and `kg` (real, CHECK 20–400) |
| `settings.weight_enabled` | bool, default false |
| `settings.weight_unit` | text enum `kg`/`lb`, default `kg` |
| `settings.goal_weight_kg` | real, nullable, CHECK 20–400 |

Earlier migrations are untouched. The snapshot is `drift_schemas/default/drift_schema_v7.json`.

### Code
| | Files |
|---|---|
| New | `lib/features/weight/domain/weight.dart`: `WeightEntry`, `WeightUnits`, `WeightAnalysis`, `GoalProgress`, `WeightRepository`<br>`lib/features/weight/data/drift_weight_repository.dart`<br>`lib/features/weight/presentation/weight_field.dart`: `WeightInput`, `WeightField`, `WeightLogSection`<br>`lib/features/weight/presentation/weight_screen.dart`: the screen, chart painter and dialogs |
| Changed | `tables.dart`, `app_database.dart` (v7)<br>`app_settings.dart` (`WeightUnit`, 3 fields; a whole-number goal is accepted)<br>`drift_settings_repository.dart`<br>`pattern_detector.dart` (`HistoricalPhases` public with `windows`; `WeightPattern`, `weightPattern`)<br>`repository_providers.dart` (`weightRepositoryProvider`, `weightsProvider`)<br>`router.dart` (`/weight`)<br>`settings_screen.dart`, `daily_log_screen.dart`, `insights_screen.dart`<br>`export_data.dart`, `export_data_loader.dart`, `export_providers.dart`, `doctor_report.dart`, `pdf_report_renderer.dart`, `report_screen.dart`<br>`l10n.dart` (`weight`, `weightChange`, `weightUnit`)<br>ARB: 53 new strings in English and Nepali, plus 5 English-only `pdf*` strings |

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Migration v6 → v7 keeps existing data | ✅ **Pass** | `migration_test.dart` "upgrading v6 → v7…":<br>• a v6 database with settings (name, tips seen, PIN, Nepali), a period and a day log is upgraded;<br>• every value survives; weight is off, kg, no goal, and the table is empty;<br>• the new table accepts 61.5 kg and rejects 5 kg.<br>Schema checks also pass for v1, v3, v5 and v6 → v7.<br>The v5 → v6 test now reads with plain SQL (the app's classes expect v7 columns). |
| 2 | Unit tests: 7/30/90-day changes, same-phase comparison, kg/lb, sharp-change threshold, goal | ✅ **Pass** | `weight_analysis_test.dart` (22 tests):<br>• kg ⇄ lb both ways, and lb values typed and shown back identically;<br>• parsing: empty, comma, junk, both limits;<br>• each window picks the right baseline; a stale baseline is refused, with the edge cases at 3 and 15 extra days;<br>• 5% exactly is not flagged, 5.2% up or down is, and 10% over a year is not;<br>• goal down, up, moving away, within 0.1 kg, passed;<br>• same phase: last 3 finished cycles, per-phase averages, current cycle left out;<br>• pattern: needs 3, rise found with high confidence at 6, a small difference is not a pattern;<br>• defaults off/kg/none, and goal range validation. |
| 3 | Off by default and fully hidden | ✅ **Pass** | `weight_screen_test.dart` "a new install has weight off": no unit or link in Settings, no Insights card, no report switch, no daily-log field or "Weight" text. The Weight screen itself, if reached, only offers to turn it on. |
| 4 | Screens work | ✅ **Pass** | `weight_screen_test.dart` (15 tests):<br>• turn on and open;<br>• add with validation (Save disabled until valid; "19" shows the range error);<br>• the Insights card;<br>• edit and delete with a snackbar;<br>• pounds shown and typed, stored in kg;<br>• change values;<br>• sharp note shown and not shown;<br>• set, follow and remove a goal;<br>• the pattern card with confidence and "how this works";<br>• "needs more" text;<br>• daily log: type saves, out of range not saved, clear deletes, saved value prefilled;<br>• the report switch is off by default. |
| 5 | Backup round trip; delete-all removes it | ✅ **Pass** | `backup_test.dart`: the full round trip now includes 41 weights and the lb/goal settings (identical after restore). New test: a v6-era backup without the weight table and columns restores with weight off, kg, no goal.<br>Delete-all removes the database file (`data_wiper_test.dart`, unchanged and passing), so weights go with it. |
| 6 | Doctor report | ✅ **Pass** | `doctor_report_test.dart`: weights are only in the report when asked for, and only within the range (41 over 400 days, 11 over 30). The PDF has the Weight table only when included, in the user's unit, with the last date, and no "BMI". |
| 7 | No network | ✅ **Pass** | `no_network_test.dart` scans all of `lib/`, the new feature included: no networking code or packages. Weight never leaves the phone unless the user exports a backup or a report. |
| – | Layout | ✅ **Pass** | `layout_test.dart` "weight screen with data, goal, and its dialogs": English and Nepali, 100% and 200% text, 360 dp wide. It scrolls the whole screen, opens both dialogs with an error showing, and checks Settings with weight on and the daily log. No overflow, no clipped text. |
| – | `flutter analyze` / `flutter test` | ✅ **Pass** | **No issues found.** **906 passed, 0 failed** (857 before this phase, plus 49). |
| – | On the phone | ⏳ **Pending phone test** | See `PHONE_TEST_GUIDE.md` section 5c. |

### Problems found and fixed
- **A whole-number goal crashed.** `copyWith(goalWeightKg: 58)` failed a cast, because `58` is an `int`; the new layout test caught it. `copyWith` now accepts any number, and there's a unit test for it.
- **The unit picker could squeeze its label at 200% text.** It was moved under its label (like the temperature unit) before it caused an overflow.

## 3. Commands
```sh
dart run build_runner build --delete-conflicting-outputs
dart run drift_dev make-migrations
flutter gen-l10n
flutter analyze
flutter test
```
