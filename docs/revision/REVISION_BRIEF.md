You are a senior Flutter engineer and UI designer. I have an existing, working Flutter app called Tithi (package com.tithi.periodtracker): an offline-first, privacy-first period tracker with an encrypted Drift/SQLCipher database, Riverpod state, go_router navigation, on-device cycle predictions and AI insights, a calendar, planner, "Ask Tithi" assistant, and reports.

Apply the 13 changes below (items 1 to 8 are from my notes, items 9 to 13 are additions) without breaking any existing feature. Keep all data local and encrypted, and keep the app fully usable offline with no account.

THE 13 CHANGES

1. UI: make it a bit feminine and monochrome, and follow monochrome design guidelines

Monochrome means one hue family (tints and shades of a single color) plus warm neutrals, with no second accent hue. Offer 3 selectable palettes: Dusty Rose (default), Plum, Lavender. Each has light and dark mode
Feminine means soft and elegant, not childish: rounded corners (20 to 28 dp on cards and sheets), soft low-elevation shadows, delicate line icons, an elegant serif or soft display font for headings with a clean rounded sans for body text (e.g. Fraunces or Playfair Display + Nunito or DM Sans, bundled as assets so they work offline), subtle crescent or floral accents, and generous spacing
Define all colors, typography, radii, and spacing as design tokens in one theme file. Replace every hard-coded color elsewhere with theme tokens
Accessibility rule: with only one hue, cycle phases must not rely on hue alone. Distinguish phases by tone steps plus shape or icon (e.g. moon-phase glyphs, filled vs outlined vs dotted markers) and text labels
Text contrast at least 4.5:1, touch targets at least 48 dp, and works at 200% font scale
Apply the new look to every screen, including onboarding, home, calendar, daily log, insights, planner, Ask Tithi, reports, settings, dialogs, and notifications' accent color

2. Ask Tithi: suggestions only appear the first time

The suggested-question chips show only the first time the user opens Ask Tithi
Persist a askTithiSuggestionsSeen flag. Set it once the user sends their first message or leaves the screen
Never show them again after app restart, after clearing the chat, or after a data restore on the same install
Optional: a Settings item "Show Ask Tithi tips again" that resets the flag

3. Calendar: add period start and end date for all months

Add a clear "Add period" action on the calendar (button or bottom sheet) that lets the user pick a start date and end date for any month, past or current, including previous years, so they can backfill history
Also support tapping a day to set it as start or end
Allow edit and delete of any logged period
Validation: end date cannot be before start date. Warn on unusually long periods (over 10 days). Handle overlapping periods (offer to merge or cancel). Do not allow future dates for logged periods, but allow an ongoing period with a start date and no end yet
After any add, edit, or delete: recompute cycle lengths and predictions, refresh the calendar, home screen, insights, and widget
Backfilled history must improve predictions, so the existing cycle engine and ML features must read from the same data

4. Logo

My note for this item was left blank, so propose 3 logo concepts first as SVG and wait for my pick. Direction: a crescent moon ("Tithi" means lunar day) combined with a soft feminine motif, working in monochrome and matching the new palette
After I choose: produce the SVG source, an Android adaptive icon (foreground, background, and monochrome layers), splash screen, in-app header mark, and a 512×512 Play Store icon. Wire it in with flutter_launcher_icons (or equivalent)
Check that it is legible at 48 px and on both light and dark launchers

5. Share with partner

My note for this item was cut off after "Share with partner ma…", so before building, ask me one short question about what it should do. If I don't answer, use this default:
A Share with partner screen where the user picks exactly which fields to share (e.g. current phase, cycle day, expected period range, optional mood or energy note). Nothing is shared by default
Generate a clean summary card (image and text) and send it through the Android share sheet. No server, no account
Respect discreet mode, so shared text can be worded neutrally. Never include the user's name unless they choose to
Include a short, respectful "how to support" line for the partner (no stereotypes, no diagnosis)
Everything shared is a snapshot the user controls. If the cloud layer (Part B of the master plan) is later built, add expiring live links then. Do not build cloud here

6. Weight loss and gain evaluation

Add weight tracking (kg and lb) to the daily log, plus a dedicated Weight screen. It is opt-in (off until the user turns it on in Settings) and can be hidden anytime
Show a trend chart, and the change over 7, 30, and 90 days, and since the start. Show net loss or gain in plain, neutral wording
Cycle-aware evaluation: compare weight in the same cycle phase across cycles, and show that normal fluctuation around the period (e.g. water retention) is expected. Add a pattern insight such as "Your weight usually rises a little before your period" with a confidence label and a "why" line, using the existing pattern engine
Optional goal weight with progress. No BMI by default, no calorie targets, no "good/bad" labels, no shaming language, no suggestions of rapid or extreme loss
If weight changes sharply (e.g. more than 5% in 30 days), show a gentle, non-diagnostic "consider mentioning this to your doctor" note
Add weight to the doctor report PDF as an optional section
Weight data stays local, encrypted, included in backups, and removed by delete-all-data. It is never sent to any cloud or AI service

7. Ask for the user's name and greet them

Ask for the user's name in onboarding (with a skip option), and allow editing it in Settings
The home screen greeting starts with "Good morning / afternoon / evening / night, [Name]" using the device's local time:
Morning: 05:00 to 11:59
Afternoon: 12:00 to 16:59 (my addition so 1 PM doesn't say "evening"; remove if not wanted)
Evening: 17:00 to 20:59
Night: 21:00 to 04:59
The greeting updates when the app is resumed or the time period changes. If no name was given, greet without a name
Store the name locally and encrypted, include it in backups, and delete it with delete-all-data. In discreet mode, never show the name in notifications or the widget. Never send the name to any AI or cloud service

8. Planner: remove all dates inside, keep only "Add plan"

Remove the auto-generated or pre-filled dates, date headers, and phase date ranges from the Planner screen
The Planner screen shows a clean layout with a prominent "Add plan" button. Plans the user adds are listed simply (title, optional note), and the date or phase picker appears only inside the Add plan form
Keep edit and delete for plans. Keep the existing storage and notifications working
If my wording means something different from what is currently on screen, show me your reading of it and ask before removing anything

9. Import period history from other apps (CSV)

Add Import data in Settings. The user picks a CSV file with the Android system file picker (no storage permission needed)
A column-mapping screen lets the user say which column is the period start date, end date, and (optionally) flow or symptoms. Add one-tap presets for another app's format only where you can verify the format from a documented sample. Otherwise rely on column mapping and do not guess
Handle common date formats. When day/month order is ambiguous (e.g. 03/04/2025), ask the user to confirm the format using a live preview
Show a preview of what will be imported, with a clear report of skipped or invalid rows
Merge safely with existing data: detect duplicates and overlaps, never silently overwrite. Offer Undo last import
Parsing is hardened: file size limit, malformed or huge files fail gracefully, no crashes. Everything runs on-device, and nothing is uploaded
After import, recompute cycle lengths, predictions, and insights, and refresh the calendar, home, and widget (same pipeline as item 3)

10. "Is your period late?" prompt

When today is past the end of the predicted period range and nothing has been logged, show a gentle card on the home screen (and an optional discreet notification): "Is your period here?" with three actions: Yes, it started (today, or pick an earlier date), Not yet, Remind me tomorrow
Yes logs the start date using the same logic as item 3. Not yet snoozes and tracks how many days late
Use a wider threshold when prediction confidence is low or the user's cycles are highly irregular, so the prompt does not nag
If the period is several days late (use a sensible, documented threshold), show a calm, non-diagnostic info card: cycles can be late for many reasons (stress, sleep, travel, illness, hormones, pregnancy), with a pregnancy-test and see-a-doctor suggestion, and a link to Ask Tithi. No alarming wording
Do not show it in pregnancy, postpartum, menopause, or any paused or hormonal-contraception mode where it does not apply. Maximum one notification per day, and a setting to turn it off
Notification wording respects discreet mode and never includes the user's name

11. Planner: soft period warnings

When the user adds or edits a plan on a date that falls inside the predicted period (or fertile) range, show a soft inline note inside the Add plan form only: "Your period may start around then." Use "may" wording and respect prediction confidence
Never block saving. Do not add dates back onto the main Planner screen (item 8 still applies)

12. Home "Today" card

Add one card under the greeting showing: cycle day, phase (moon glyph + text label), and one next action
Choose the single next action by a documented priority order: (1) confirm a late period (item 10), (2) log today if not logged, (3) medication or pill reminder due, (4) the phase tip
Works in all modes (condition and life-stage modes), has a friendly empty state for new users, and uses neutral wording in discreet mode
Keep the home screen uncluttered: do not add more cards than this one

13. Haptics and gentle motion

Light haptic feedback on key moments: saving a log, adding a period, toggling switches, confirming "period started". Add a Settings toggle to turn haptics off
Subtle motion: a slow moon-phase animation on home, and short (200 to 300 ms) screen and card transitions
Respect the system reduce motion / remove animations setting and battery saver by disabling non-essential animation. Keep 60 fps on a mid-range device
WORKING RULES
Make the smallest safe changes. Do not rewrite working modules. Preserve database migrations. Add a new migration for any schema change (weight, name, plans, ask-tithi flag)
Give complete, working code with file paths. No placeholders or TODOs
Give exact commands to run, test, and build
End every phase with the Quality Gate filled in with real results (analyzer output, test results)
Stop after each phase and wait for me to say next. Never hide a failure. If a check fails, fix it first
PHASES
PHASE 1: Audit and plan

Deliver: read the codebase, list every file and screen that each of the 13 changes will touch, list the database migrations needed, and ask me the two open questions (item 4 logo direction, item 5 partner sharing). Do not change code yet.
Quality Gate:

[ ] Change-by-change file list shown
[ ] Migration plan shown
[ ] My answers to the open questions recorded
PHASE 2: Name, greeting, Ask Tithi tips, Planner (items 7, 2, 8)

Quality Gate:

[ ] Unit tests for greeting boundaries (04:59, 05:00, 11:59, 12:00, 16:59, 17:00, 20:59, 21:00) and for empty, long, emoji, and non-English names
[ ] Widget test: Ask Tithi suggestions appear on first open only, and stay hidden after restart and after clearing chat
[ ] Planner shows only "Add plan" and the user's plans. No auto dates remain (screenshot or widget test)
[ ] Name is absent from discreet-mode notifications and the widget
[ ] flutter analyze 0 issues, all existing tests still pass
PHASE 3: Calendar period add/edit/delete for all months (item 3)

Quality Gate:

[ ] Unit tests: backfilling 12 months of periods, overlaps, end before start, ongoing period, very long period, deleting a period
[ ] Predictions and cycle averages recompute correctly after every change (test asserts new values)
[ ] Integration test: add a period in a past month, see it on the calendar, edit it, delete it
[ ] Home screen, insights, and widget refresh after changes
PHASE 4: Weight tracking and evaluation (item 6)

Quality Gate:

[ ] Migration test passes on a database with existing data
[ ] Unit tests: 7/30/90-day change, same-phase comparison, kg/lb conversion, sharp-change note threshold, goal progress
[ ] Feature is off by default and fully hidden when off
[ ] Copy review done: neutral, non-shaming, no BMI, no diet advice
[ ] Weight is included in backup and restore and removed by delete-all-data (tested)
[ ] Network check confirms weight never leaves the device
PHASE 5: Share with partner (item 5)

Quality Gate:

[ ] Nothing is selected by default, and the shared card contains only the fields the user picked (test)
[ ] Discreet mode wording works, and the name is excluded unless chosen
[ ] Share sheet opens and the card renders in light and dark mode
[ ] No network calls made
PHASE 6: Monochrome feminine UI and logo (items 1 and 4)

Deliver: design token theme file, 3 palettes with light/dark, bundled fonts, restyled components and all screens, then (after I pick) the logo set.
Quality Gate:

[ ] A search confirms no hard-coded colors remain outside the theme file
[ ] Contrast check: 4.5:1 or better for all text in all 6 theme variants (3 palettes × light/dark)
[ ] Phases are distinguishable without hue (shape/icon/label), checked with a grayscale screenshot of the calendar
[ ] 200% font scale and 360 dp width show no overflow on any screen
[ ] Golden or screenshot tests updated for key screens
[ ] Logo works at 48 px, in adaptive and monochrome icon form, and on light and dark launchers
[ ] 60 fps in profile mode on a mid-range emulator
PHASE 7: Additions (items 9 to 13)

Build in this order: 9 (import), 10 (late-period prompt), 11 (planner warnings), 12 (Today card), 13 (haptics and motion). Stop for my check after the first three, then after the last two. Quality Gate:

[ ] Import: unit tests for date formats (including ambiguous day/month), duplicates, overlaps, malformed rows, empty file, huge file, and undo. Predictions recompute after import. No network calls, and no storage permission requested
[ ] Late prompt: unit tests for the trigger logic (on time, 1 day late, several days late, low-confidence widening, pregnancy/postpartum/menopause modes suppressed, snooze, max one notification per day). Copy review done: calm, non-diagnostic
[ ] Planner warnings: the note appears only in the Add plan form, only when the date is inside a predicted range, never blocks saving, and the main Planner screen still shows no dates
[ ] Today card: unit tests for the next-action priority order. Renders correctly for new users, each mode, discreet mode, 200% font scale, and dark mode
[ ] Haptics and motion: haptics toggle works, animations are disabled under the system reduce-motion setting, and 60 fps holds in profile mode on a mid-range emulator
[ ] flutter analyze 0 issues, all earlier tests still pass
PHASE 8: Final regression and release build

Deliver: full test run, TalkBack check of changed screens, new release version number and changelog, signed AAB, and refreshed Play Store screenshots and icon assets.
Quality Gate:

[ ] flutter analyze 0 issues. All tests pass. Coverage report shown
[ ] Manual regression of core flows: onboarding, daily log, calendar, predictions, insights, reminders, reports, backup/restore, lock, delete-all, import, late-period prompt, Today card
[ ] Signed release AAB builds and is smoke-tested on a device
[ ] Data Safety and privacy policy reviewed: nothing new leaves the device (name, weight, imported files, and partner snapshot stay local)
START NOW

Begin with Phase 1. Ask me the two open questions (logo direction and partner sharing), then stop and wait for next.