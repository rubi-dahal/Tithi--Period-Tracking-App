# Changelog

All notable changes to Tithi. Versions follow `version:` in `pubspec.yaml` (name+code).

## 1.1.0 (build 2): the revision

### New
- **Today card:** cycle day, phase (moon and name) and one next step: confirm a late period, log today, a medication due, or the phase tip.
- **"Is your period here?"**: a calm question on Today when a period is past its predicted range. Answers: started today, started earlier, not yet, remind me tomorrow. After a week there is an info card with reasons a cycle can be late, plus a link to Ask Tithi. An optional once-a-day notification (off by default).
- **Import period history (CSV)** from another app or a Tithi export. You set the columns, confirm ambiguous dates with a live preview, see what will be added and skipped, and can undo the last import. No storage permission.
- **Optional weight tracking** with cycle-aware comparisons, a goal and kg/lb.
- **Better partner share:** pick exactly what to share, with neutral wording, an optional name and support tips.
- **Add, edit and delete periods in any month** from the calendar, with overlap and long-period checks.
- **Your name** and a time-of-day greeting.
- **Planner:** a clean list of your plans. A soft "may" note inside the Add plan form when a day falls in a predicted period or the fertile window.
- **Gentle haptics** (can be turned off) and gentle motion. Motion stops with Android's *Remove animations* or battery saver.

### Changed
- **New look:** one-hue palettes (Dusty Rose, Plum, Lavender) in light and dark, and the Nunito font. Calendar days are marked by shape as well as tone.
- **New logo,** "Crescent Bloom", as an adaptive and themed icon, on the splash screen and on notifications.
- **Ask Tithi** shows its suggested questions in each new chat; they all disappear after the first question and come back when Ask Tithi is opened again.
- Release builds are signed with the upload key.

### Data
- **Database v9.** Every step from v1 has a tested migration, so nothing is lost on update.

## 1.0.0 (build 1)
- First version: offline period and cycle tracking with on-device predictions and insights, encrypted storage, reminders, widget, reports, backup and app lock.
