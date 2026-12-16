# Device test steps: reminders and home-screen widget

These checks need a real phone, because reboots, alarms, battery optimisation and launchers can't be simulated in widget tests. The logic behind them is covered by automated tests: `reminder_planner_test`, `reminder_sync_test`, `widget_payload_test` and `outside_app_sync_test`.

**Setup:** install a debug build (`flutter run` or `flutter install`). Finish onboarding with at least 2 past period starts so predictions are active.

Write down the result of each step (✅ / ❌ plus a note) in the Phase 5 report.

## 1. Permission and a test notification

1. Open **Settings → Reminders**.
2. Turn on **Period**. On Android 13 and later, Android shows the "Allow notifications" prompt. Allow it.
   - **Expect:** no warning card is shown.
3. Tap **Send a test reminder**.
   - **Expect:** a notification titled "Test reminder" appears straight away, with the Tithi icon in the status bar.
4. Deny instead (or revoke it in Android settings), then come back to the app.
   - **Expect:** a warning card says "Notifications are turned off for Tithi. Turn them on in your phone's settings…". It is re-checked when the app comes back to the foreground, so it clears as soon as permission is given.

## 2. A reminder fires on time

Use a medication reminder, because you can choose the exact time.

1. Add a medication with a daily schedule. Set the time to **3 minutes from now**.
2. In Reminders, turn on **Medication**.
3. Lock the phone and wait.
   - **Expect:** "Time for <name>" arrives within about a minute of the set time. Medication reminders use exact alarms when "Alarms & reminders" is allowed.
4. Repeat with "Alarms & reminders" turned **off** (Settings → Apps → Tithi → Alarms & reminders).
   - **Expect:** it still arrives, but Android may delay it by several minutes. The Reminders screen shows the "Exact medication times" card, whose **Allow** button opens the system setting.

## 3. Survives a reboot

1. Schedule a medication reminder for **5 minutes from now**.
2. Restart the phone straight away. Do **not** open Tithi after the restart.
   - **Expect:** the reminder still arrives at the set time. `ScheduledNotificationBootReceiver` reschedules it on `BOOT_COMPLETED`.

## 4. Survives an app update

1. Schedule a reminder for 5 minutes from now.
2. Reinstall with `flutter install` (keeping data). Don't open the app.
   - **Expect:** it still fires. The same receiver listens for `MY_PACKAGE_REPLACED`.

## 5. Time zone change

1. Schedule a medication reminder for **09:00 tomorrow**.
2. In Android settings, turn off automatic time zone and choose a zone 3 or more hours away.
3. **Open Tithi** and bring it to the foreground.
   - **Expect:** the reminder is rescheduled for 09:00 tomorrow **in the new zone**. On resume the app re-reads the zone and reschedules. You can check with `adb shell dumpsys alarm | grep com.tithi`.

> **Known limit (by design):** if the zone changes and Tithi is **not opened**, already-scheduled reminders keep their original moment in time. For example, 09:00 London fires at 10:00 Paris. They move to local 09:00 the next time Tithi is opened. Writing these down here so it isn't a surprise.

4. Set the zone back to automatic.

## 6. Battery optimisation

1. Settings → Apps → Tithi → Battery. Choose **Optimised** (the default) and schedule a reminder 10 minutes ahead.
2. Lock the phone and leave it untouched (Doze).
   - **Expect:** it arrives. All reminders use `AllowWhileIdle` alarms, which Doze lets through within a short window.
3. On phones with aggressive vendor battery savers (Xiaomi, Oppo, Vivo, Samsung "Deep sleeping apps"):
   - Repeat with **Restricted**. Note whether it arrives.
   - The Reminders screen has an "If reminders don't arrive" card that tells the user to set battery use to **Unrestricted**. It explains the setting but doesn't open it.

## 7. Period, fertile window and product reminders

1. Turn on **Period** with "2 days before" and **Fertile window** with "1 day before".
2. Check them with `adb shell dumpsys alarm | grep -A3 com.tithi`, or let the phone run until the date.
   - **Expect:** they are scheduled at the chosen time, on the predicted date minus the lead days.
3. **Fertile notification text:** it must say "It is an estimate, not a method of contraception."
4. **Product reminder:** turn on **Product change** at 2 hours. Log today's period and add a pad.
   - **Expect:** a reminder about 2 hours later. Adding another pad pushes the reminder 2 hours past that.

## 8. Discreet mode (notifications)

1. Turn on **Settings → Discreet mode**.
2. Send a test reminder, and let a medication reminder fire.
   - **Expect:** both say only "Tithi" / "You have a reminder.", on the lock screen and in the shade.

## 9. Home-screen widget

1. Long-press the home screen → Widgets → **Tithi**. Place it.
   - **Expect:**
     - It shows "Cycle day N" and either "<Phase> phase · period in about N days" or "Period · day N".
     - Tapping it opens Tithi.
     - It follows light/dark mode.
2. Log a period start today in the app, then go back to the home screen.
   - **Expect:** the widget changes to "Period · day 1" within a few seconds.
3. Turn on **Discreet mode** and go back home.
   - **Expect:** only "Day N" and "Tithi".
4. **Midnight:** leave the widget overnight, or set the clock forward past midnight.
   - **Expect:** the cycle day goes up by 1 without opening the app. The widget picks today's line from data stored for the next 35 days, and redraws on `TIME_SET` and `TIMEZONE_CHANGED`.
5. **Removing it clears its data:** remove the widget.
   - **Expect:** `adb shell run-as com.tithi.periodtracker cat shared_prefs/HomeWidgetPreferences.xml` no longer contains `tithi_widget`.
6. **No widget, no data:** with no widget placed, use the app for a while. Run the same command.
   - **Expect:** no `tithi_widget` entry. Tithi only writes widget data while a widget is placed.

## 10. Planner and insights (quick look)

These are covered by widget tests. On the phone, just check:
- They look right.
- They scroll smoothly.
- Text is readable at the largest font size (Settings → Display → Font size).
