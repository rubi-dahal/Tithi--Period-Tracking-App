# Revision, Phase 3: add, edit and delete periods in any month

Item 3 of [REVISION_BRIEF.md](REVISION_BRIEF.md).

## 1. What changed

### Calendar
- **"Add period"** button under the month name.
- **Choose any month and year:** tap the month name. You can go back up to 30 years. A **This month** button returns to today.
- **Tap any past day or today** for a small menu:
  - **Log this day**: the daily log, as before;
  - **Period started this day**;
  - **Period ended this day**: offered when a period began up to 14 days earlier and doesn't already cover the day;
  - **Edit this period**: when the day is inside a period.

  Future days still can't be tapped. One more tap is now needed to log a past day, the price of having the period actions there.

### Add / Edit period page
- **Fields:**
  - start date, and end date (each with a date picker that has the full year);
  - a **Still going** switch;
  - the length ("5 days", or "3 days so far").
- **Defaults:** "Period started this day" fills in your usual length. If that would reach past today and no later period exists, it starts as *still going*.
- **Rules, explained on the page as you choose** (`PeriodEditor.check`):

  | Situation | Result |
  |---|---|
  | End before start | Refused, with a message |
  | Start or end in the future | Refused. "If it's still going, turn on Still going." |
  | Still going, but a later period exists | Refused: only the latest period can still be going |
  | Longer than 10 days | Gentle note, never refused. "If bleeding often lasts this long, it's worth mentioning to a doctor." |
  | Overlaps a logged period (or starts on the same day) | Note on the page. Saving asks **"Merge periods?"** and shows the merged result; Cancel saves nothing. Merging takes the earliest start and the latest end. Merging into the ongoing period keeps it going. |

  The date pickers already block impossible picks; the checks cover the rest.
- **Nothing logged is cleared without asking:**
  - **Shrinking a period**, when bleeding was logged on days now outside it, asks "Clear flow outside the new dates?" (Keep / Clear).
  - **Deleting a period** asks for confirmation. If bleeding was logged on its days, a checkbox (on by default) clears that flow as well; otherwise the calendar would still colour those days.
  - Only the flow is cleared. Mood, notes and every other detail of those days stay.
- **One transaction per save:** merges, edits and flow clean-up all happen in one transaction (`PeriodService`), so they can never be half done.
- **Snackbar** after a save or delete: "Period saved. Predictions updated." The day menu dismisses it, so it can't cover the menu.

### Recompute and refresh (no new pipeline)
- Predictions, the AI model (Layer B), insights, Today, the widget and reminders all read the same period stream (`cyclesProvider`).
- So every add, edit, merge or delete recomputes cycle lengths and predictions, and refreshes every screen and the widget.
- Backfilled history feeds the same engine and model features as everything else.

### Code
| | Files |
|---|---|
| New | `lib/features/cycle_engine/domain/period_editor.dart` (`PeriodEditor` rules, plus `PeriodService` transactions)<br>`lib/features/calendar/presentation/period_editor_page.dart` |
| Changed | `lib/features/calendar/presentation/calendar_screen.dart` (Add period, month picker, This month, day menu)<br>`lib/core/repository_providers.dart` (`periodServiceProvider`)<br>`lib/core/l10n/l10n.dart` (`fullDate`, `shortYearDate`)<br>`lib/l10n/app_en.arb`, `app_ne.arb`: 37 new strings in English and Nepali |
| Tests | **New:** `test/features/cycle_engine/period_editor_test.dart` (18), `test/features/calendar/calendar_period_test.dart` (8), `integration_test/calendar_period_test.dart`<br>**Changed:** `test/app/layout_test.dart` (+4), `calendar_screen_test.dart` and `daily_log_screen_test.dart` (one extra tap on "Log this day") |
| Schema | None: periods use the existing `cycles` table. |

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Unit tests: backfilling 12 months, overlaps, end before start, ongoing, very long, deleting | ✅ **Pass** | `period_editor_test.dart`:<br>• end before start; start or end in the future; today allowed;<br>• only the latest can be ongoing;<br>• 10 days fine, 11 days (and 12 days still going) warned;<br>• overlaps found, touching neighbours not;<br>• the same start day treated as an overlap; the ongoing period covers up to today; an edit never overlaps itself;<br>• merge plans: earliest start, latest end; merging into the ongoing period stays ongoing;<br>• an edit keeps its id, note and exclusion, and finds the orphaned flow days;<br>• **13 periods backfilled** through the database;<br>• a merge in one step;<br>• **delete with and without clearing flow** (other details kept). |
| 2 | Predictions and cycle averages recompute after every change (the test asserts the new values) | ✅ **Pass** | Same file, "backfill, edit, delete and an ongoing period", through the real providers on a real database. See the table below. |
| 3 | Integration test: add a period in a past month, see it, edit it, delete it | ✅ **Written; phone run pending**<br>✅ **Same flow passes as a widget test** | `integration_test/calendar_period_test.dart` jumps to March three years back (away from real data), adds, edits and deletes, and leaves nothing behind. Run: `flutter test integration_test/calendar_period_test.dart` with the phone connected.<br>The same flow passes on the PC as the widget test "add a period in a past month, see it, edit it, delete it" (October 2026: 12–16, then 12–18, then deleted, checked through each day's screen-reader label). |
| 4 | Home, insights and widget refresh after changes | ✅ **Pass** | `calendar_period_test` "a period started today updates Today and the widget": Today shows "Day 1" and "Menstrual phase", and the widget data says "Cycle day 1". Insights read the same snapshot (covered by check 2). |
| – | Layout and accessibility | ✅ **Pass** | `layout_test`: day menu and editor in English and Nepali, at 100% and 200% text, 360 dp wide, no clipped text.<br>`calendar_period_test`: contrast, labelled tap targets and 48 dp targets on the calendar, the menu and the editor. |
| – | `flutter analyze` / `flutter test` | ✅ **Pass** | **No issues found.** **857 passed, 0 failed** (827 before this phase, plus 30). |

**Check 2, value by value** (today 15 Dec 2026):

| Step | Cycle lengths used | Prediction |
|---|---|---|
| Start: 3 regular cycles | [28, 28, 28] | Next period: last start + 28; cycle day 11 |
| Backfill 8 more months | eleven 28s | Next period unchanged; confidence not lower |
| Edit: latest start moved 3 days earlier | last length 25 | Cycle day 14; the expected date moves |
| Delete the latest period | ten 28s | Status "late", **10 days late** |
| Add an ongoing period from yesterday | new last cycle 37 | Cycle day 2, menstrual phase, no end date |

### Problems found and fixed
- **The snackbar blocked the day menu.** After a save, the "Period saved" snackbar covered the menu's last item for 4 seconds; a widget test caught it. Fixed: the menu dismisses the snackbar when it opens.

## 3. Commands
```sh
flutter analyze
flutter test
flutter test integration_test/calendar_period_test.dart   # phone connected
```
