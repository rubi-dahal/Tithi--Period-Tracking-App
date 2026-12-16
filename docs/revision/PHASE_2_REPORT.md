# Revision, Phase 2: name and greeting, Ask Tithi tips, Planner

Items 7, 2 and 8 of [REVISION_BRIEF.md](REVISION_BRIEF.md).

## 1. What changed

### Item 7: your name and the greeting
- **Onboarding** has a new second page, "What should we call you?", with a **Skip** button. The flow is now five pages; every page can still be skipped.
- **Today** starts with "Good morning / afternoon / evening / night, <name>", with the date underneath. Without a name, it is just "Good evening". The app bar's date moved into this header.
- **Boundaries** (device local time):

  | Part of day | From | To |
  |---|---|---|
  | Morning | 05:00 | 11:59 |
  | Afternoon | 12:00 | 16:59 |
  | Evening | 17:00 | 20:59 |
  | Night | 21:00 | 04:59 |

  The code is in `lib/features/home/domain/greeting.dart`.
- **Updates:**
  - one timer fires at the next boundary, so no polling;
  - the greeting is also refreshed whenever the app comes back to the foreground, because timers don't run while the phone sleeps.
- **Settings → Your name:** change or remove the name. Both onboarding and Settings use the same `NameField`.
- **How the name is stored:**
  - trimmed, with repeated spaces folded;
  - cut to 40 *characters*: an emoji or a Devanagari syllable counts as one and is never split;
  - blank means no name.
- **Privacy of the name:**
  - It lives in the encrypted database (schema v6), goes into backups, and is removed by delete-all-data (the database file is deleted).
  - The name field tells the keyboard not to learn from it, and offers it to no autofill service.
  - It is **never** used in notifications, the widget or Ask Tithi, **in any mode**. This is stricter than the brief, which asked for discreet mode only; it is tested below.

### Item 2: Ask Tithi suggestions only the first time
- **First visit only.** The "Try asking" chips show on the first visit and stay for that whole visit, including after asking questions. After that, they never show again.
- **Saved as "seen" as soon as they appear**, not when the screen closes, for two reasons:
  - Closing Tithi from recent apps never runs the "leaving" code.
  - The bottom tabs keep Ask Tithi alive while you're on another tab, so switching tabs doesn't count as leaving.

  This is a stricter reading of "set it once the user sends their first message or leaves the screen": the result you see is the same, and it also survives the app being killed.
- **After a restore:** the "seen" setting is local to this install. Restoring an older backup never turns it back off. The restore reads it with raw SQL, so even a damaged settings row can't stop a restore.
- **Ask Tithi switched off:** opening it while it's off doesn't use up the tips.
- **Clearing the chat:** the chat isn't saved, so it is cleared by leaving the screen or restarting the app. Both are covered.
- **Settings → "Show Ask Tithi tips again"** appears only once the tips were seen. Tapping it brings the tips back, even on an Ask Tithi screen that is already open.

### Item 8: Planner with only "Add plan"
- **Removed** from the main screen:
  - the 28-day list (date rows, expected phases);
  - the "Period likely", "Fertile window" and "Rough estimate" notes;
  - the per-day "+" buttons;
  - the "Later" header and the "no forecast" note.
- **The main screen now shows:**
  - an **Add plan** button pinned above the list, so it stays in reach with many plans;
  - your plans, soonest first, each with its title, its note (if any) and **its own date** on a small line (your answer to question 3);
  - a friendly empty state when there are none.
- **The Add plan form is unchanged:** the day picker and the suggested days are still there. Edit and delete work as before.
- **No schema change:** plan storage and the repository are unchanged. Plans have no notifications, so there was nothing to keep working there.
- **Strings:** 8 planner strings that are no longer used were removed from English and Nepali.

### Schema v6
- `settings.user_name` (text, nullable) and `settings.ask_tithi_suggestions_seen` (bool, default false).
- `from5To6` in `app_database.dart`; snapshot `drift_schemas/default/drift_schema_v6.json`.
- Migration tests:
  - upgrades v1→6, v3→6, v4→6 and v5→6 validate against the snapshot;
  - a v5 database with settings, a period and a plan keeps every row (no name; tips not seen).

### New strings
18 new strings, in both **English and Nepali**. The Nepali greetings are शुभ प्रभात, शुभ दिउँसो, शुभ साँझ and शुभ रात्रि. The Nepali still needs a native speaker's review (see `COPY_REVIEW.md`).

## 2. Files

| | Files |
|---|---|
| New | `lib/features/home/domain/greeting.dart`<br>`lib/core/widgets/name_field.dart`<br>`drift_schemas/default/drift_schema_v6.json`<br>`test/drift/default/generated/schema_v6.dart` |
| Changed | `lib/core/database/tables.dart`, `app_database.dart` (+ generated)<br>`lib/features/settings/domain/app_settings.dart`<br>`lib/features/settings/data/drift_settings_repository.dart`<br>`lib/features/settings/presentation/settings_screen.dart`<br>`lib/features/home/presentation/home_screen.dart`<br>`lib/app/app.dart` (refresh the greeting on resume)<br>`lib/core/l10n/l10n.dart` (`greeting()` helper)<br>`lib/features/onboarding/domain/onboarding_service.dart`<br>`lib/features/onboarding/presentation/onboarding_screen.dart`<br>`lib/features/ml/presentation/assistant_screen.dart`<br>`lib/features/data_export/data/database_dump.dart`<br>`lib/features/planner/presentation/planner_screen.dart`<br>`lib/l10n/app_en.arb`, `app_ne.arb` (+ generated)<br>`pubspec.yaml` (`characters` is now a direct dependency; it was already in the lock file) |
| Tests | **New:** `test/features/home/greeting_test.dart`, `test/features/home/home_greeting_test.dart`, `test/features/ml/ask_tips_test.dart`<br>**Changed:** `test/features/planner/planner_screen_test.dart` (rewritten), `test/app/app_flow_test.dart`, `test/app/layout_test.dart`, `test/drift/default/migration_test.dart` |

## 3. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Unit tests for greeting boundaries (04:59, 05:00, 11:59, 12:00, 16:59, 17:00, 20:59, 21:00), and for empty, long, emoji and non-English names | ✅ **Pass** | `greeting_test.dart`:<br>• 11 boundary cases, including 00:00, 13:00 and 23:59:59;<br>• the next change, across midnight and New Year;<br>• a sweep over the day checking the greeting always moves on;<br>• empty or blank names; folded spaces; a 60-character name cut to 40;<br>• an emoji kept whole; a 3-person family emoji counted as one;<br>• a Nepali name kept; a Devanagari conjunct cut by syllable;<br>• greeting text in English and Nepali.<br>`home_greeting_test.dart`: on screen with and without a name; updates on resume (10:00 → 18:30) and by itself at 21:00; editing and removing the name in Settings; a long Nepali name at 200% text and 360 dp with no overflow. |
| 2 | Widget test: Ask Tithi suggestions appear on the first open only, and stay hidden after a restart and after clearing the chat | ✅ **Pass** | `ask_tips_test.dart`, 7 tests:<br>• first open shows them; after leaving and after a restart, hidden;<br>• seen as soon as shown, kept through answers and tab switches; hidden after a restart without leaving (closed from recent apps);<br>• opening while Ask Tithi is off doesn't use them up;<br>• Settings shows them again;<br>• restoring an older backup keeps them hidden;<br>• a backup made after seeing them keeps them seen;<br>• the name comes back with a backup.<br>The chat isn't saved, so "clearing" it means leaving or restarting, which are covered. |
| 3 | Planner shows only "Add plan" and the user's plans; no auto dates remain | ✅ **Pass** (widget test) | `planner_screen_test.dart`:<br>• with history and no plans: no `planDay_` rows, no phase or forecast words, and **no text with a digit** anywhere on the screen;<br>• with plans: the only dates on screen are the plans' own (`['Thu, Dec 17', 'Sat, Feb 13']`), soonest first;<br>• pregnancy mode: the same clean screen;<br>• add (day picked in the form), edit and delete; suggestions; a name is required.<br>`layout_test.dart`: Planner with 6 plans, plus the form, in English and Nepali at 100% and 200% text. |
| 4 | Name is absent from discreet-mode notifications and the widget | ✅ **Pass** | `home_greeting_test.dart` "the name never reaches notifications or the widget". With **every reminder on**, the name "Asha" and **discreet mode both on and off**: no scheduled notification title or body, and nothing stored or published for the widget, contains the name. |
| 5 | `flutter analyze` 0 issues; all existing tests still pass | ✅ **Pass** | `flutter analyze`: **No issues found!**<br>`flutter test`: **827 passed, 0 failed** (785 before this phase, plus 42 new). |

### Existing tests that changed, and why
- **Onboarding has a new name page,** so `app_flow_test` steps past it. That test now also checks that the name is saved and greeted, and that "skip" keeps no name. `layout_test` walks all five pages.
- **The Planner tests were rewritten for the new screen.** The checks on the old day rows, phase notes and "Later" header were the very things item 8 removes.
- **Migration test v4 → v5** now reads its rows with plain SQL. The app's own table classes include the v6 columns, which don't exist at v5.

### Problems found and fixed during the phase
- **`AppSettings` lost its `const` constructor.** I first cleaned the name inside the constructor, which made it non-`const`. That broke drift's schema export and every `const AppSettings(...)`. Fixed: the name is cleaned when it is saved.
- **The first restore change failed a backup test.** It read the settings row with drift's typed mapping, which throws on a damaged row; the test deliberately damages one. Fixed by reading and writing the flag with plain SQL.
- **The "leave the screen" rule didn't hold.** The bottom tabs keep Ask Tithi alive, and closing the app from recent apps runs no code. The tips are now saved as seen when they appear.
- **"Add plan" was out of reach on a long list.** At the top of the list, it scrolled away. It is now pinned above the list.

## 4. Commands

```sh
export PATH="/c/dev/flutter/bin:$PATH"
dart run build_runner build --delete-conflicting-outputs   # after table changes
dart run drift_dev make-migrations                         # schema snapshot
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --release                                # for the phone
```

## 5. Phone checks (pending)
Listed in [PHONE_TEST_GUIDE.md § 5a](../PHONE_TEST_GUIDE.md):
- greeting at different times;
- name in Settings;
- name never in reminders or the widget;
- tips once;
- the clean Planner.
