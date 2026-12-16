# Phone Test Guide

Everything to check on a real Android phone, in one place, with a box to tick for each step. Automated tests already cover the logic on the PC; this list covers what only a real phone can show: encryption on disk, notifications, the home-screen widget, the system file pickers, speed and network use.

Write down the phone model and Android version first: ____________________

## 0. Install the app

Pick **one** of these.

### A. Copy the app file (no cable setup needed)

1. Build it on the PC (or use the one already built):
   ```powershell
   cd C:\dev\tithi
   $env:Path = "C:\dev\flutter\bin;$env:Path"
   flutter build apk --release
   ```
2. The file is `C:\dev\tithi\build\app\outputs\flutter-apk\app-release.apk`. Send it to the phone (cable, Google Drive or a chat to yourself).
3. On the phone, tap the file. Allow "Install unknown apps" for the app you opened it from, then tap **Install**.

> **From 1.1.0 the release build is signed with Tithi's upload key** (see [RELEASE.md](RELEASE.md)); older test builds used the debug key. Android can't update across different keys and shows **"App not installed"**. If an older Tithi is on the phone, back up your data (Settings → Your data → Backup), **uninstall the old Tithi**, then install the new file and restore. Android may also warn that the app is from an unknown developer; that's expected for a file not from the Play Store.
>
> The ready-made 1.1.0 file is also in the project folder on the Desktop as `Tithi-1.1.0.apk`.

### B. Install from the PC over USB (needed for the automated phone tests)

1. Phone: **Settings → About phone**, tap **Build number** 7 times (Developer options turn on).
2. Phone: **Settings → System → Developer options**, switch on **USB debugging**.
3. Plug in the cable; on the phone tap **Allow** on "Allow USB debugging?".
4. PC (PowerShell):
   ```powershell
   cd C:\dev\tithi
   $env:Path = "C:\dev\flutter\bin;$env:Path"
   flutter devices            # the phone must be listed
   flutter run --release      # installs and opens Tithi
   ```

## 1. Automated tests on the phone (option B only)

| ✓ | Command | Passes when |
|---|---|---|
| ☐ | `flutter test integration_test/app_launch_test.dart` | All tests pass: the encrypted database opens and the key is kept in the Keystore. |
| ☐ | `flutter test integration_test/ml_inference_test.dart` | All tests pass: the personal model loads and runs in under 100 ms (p99). |
| ☐ | `flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/performance_test.dart` | Frame times are printed; the report says whether scrolling stays at 60 fps. Copy the numbers into the Phase 10 report. |

## 2. First run and everyday use

| ✓ | Step | Expected |
|---|---|---|
| ☐ | Open Tithi for the first time | Onboarding appears; finish it with your typical cycle and period length. |
| ☐ | Log a period start on Today | Today shows cycle day 1 and the menstrual phase (moon). |
| ☐ | Open Calendar | Logged and predicted period days are marked; tap a day to open its log. |
| ☐ | Log a full day: flow, mood, energy, symptoms, pain map, notes | Everything saves; reopen the day and it is all there. |
| ☐ | Close the app fully (swipe it away) and reopen | All data is still there. |
| ☐ | Turn on dark mode in Android | Tithi follows it; text is readable everywhere. |
| ☐ | Make the system font size largest | No text is cut off on Today, Calendar, Insights or Settings. |

## 3. Reminders and the home-screen widget

Follow [NOTIFICATIONS_TEST_STEPS.md](NOTIFICATIONS_TEST_STEPS.md) (10 sections: permission, on-time delivery, after a restart, after an update, time zone, battery saver, each reminder type, discreet mode, the widget, planner and insights).

## 4. Your data (Phase 7): Settings → Your data

| ✓ | Step | Expected |
|---|---|---|
| ☐ | **Doctor report** → Last 6 months → **Save to phone** | Android's own save screen opens. Pick Downloads. "Saved." appears. |
| ☐ | Open the PDF from the Files app | A clean A4 report: summary, cycle table, symptoms, pain, PMS check, medications. Page numbers at the bottom. |
| ☐ | Make it again with **Everything**, a name and **Include your notes** on | The name is at the top; a "Patient's notes" table appears; long histories continue onto more pages with the table header repeated. |
| ☐ | Doctor report → **Share** | The share sheet opens with the PDF attached (try sending it to yourself). |
| ☐ | **Export to a spreadsheet** → Save, then open the CSV in Google Sheets or Excel | One row per logged day; notes with commas stay in one cell; Nepali or other non-English notes show correctly. |
| ☐ | **Encrypted backup**: type a 5-letter password and tap Save backup | "Use at least 8 characters". |
| ☐ | Type two different passwords | "The passwords don't match". |
| ☐ | Type a good password twice → **Save backup** | Takes about a second, then the save screen opens; the file name ends in `.tithibackup`. |
| ☐ | Delete one period in the app, then **Choose a backup file**, pick the backup, type a **wrong** password → Open backup | A red box: "Couldn't open the backup: the password is wrong, or the file was changed or damaged. Nothing was changed." The deleted period is still deleted. |
| ☐ | Type the right password → Open backup | A dialog shows the backup date and how many periods and days it holds. |
| ☐ | Tap **Cancel** | Nothing changes. |
| ☐ | Open it again and tap **Replace** | "Your data was restored." The deleted period is back, with everything else. |
| ☐ | Choose a file that is not a backup (a photo) and open it | "This file isn't a Tithi backup. Nothing was changed." |
| ☐ | **New-phone test (optional):** uninstall Tithi, reinstall, finish onboarding, restore the backup | All data comes back. |
| ☐ | **Share with a partner** | "Next period" and "Cycle phase" are ticked; the preview and a QR code show only those two lines. |
| ☐ | Tick "fertile window", untick everything else | The preview and QR show only the fertile window line, with "This is not a method of contraception." |
| ☐ | Scan the QR code with another phone's camera | The camera shows exactly the preview text. Nothing is uploaded. |
| ☐ | **Send as a message** | The share sheet opens with the same text. |

## 5. Privacy

| ✓ | Step | Expected |
|---|---|---|
| ☐ | After using everything above: **Settings → Apps → Tithi → Mobile data & Wi-Fi** (wording varies by phone) | **0 B** used. Tithi has no internet permission. |
| ☐ | **Settings → Apps → Tithi → Permissions** | Only **Notifications** (and "Alarms & reminders" if you allowed exact reminders). No storage, location, camera or contacts. |
| ☐ | Turn on **Discreet mode** in Tithi and look at a reminder and the widget | No mention of periods, cycles or medication names. |

## 5a. Revision Phase 2: name, greeting, Ask Tithi tips, Planner

| ✓ | Step | Expected |
|---|---|---|
| ☐ | Fresh install: on the second onboarding page, type your name and continue | Today says **Good morning / afternoon / evening / night, <name>**, with the date under it. |
| ☐ | Open Tithi at different times of day (05:00, 12:00, 17:00 and 21:00 are the changes) | The greeting matches the time. Coming back to the app updates it. |
| ☐ | **Settings → Your name**: change it, then use **Remove name** | Today follows the change. Without a name it says just "Good evening". |
| ☐ | With a name set, look at a reminder and the widget (discreet mode on and off) | Your name never appears. |
| ☐ | Turn on Ask Tithi and open it | The "Try asking" chips show. |
| ☐ | Tap one chip, or type any question | It's answered and **all** the chips disappear. Switching tabs and coming back keeps the chat without chips. |
| ☐ | Go back out of Ask Tithi (or close Tithi from recent apps), then open it again | The old chat is gone and the chips show again. |
| ☐ | Open **Planner** | Only an **Add plan** button and your plans (title, note, its own date). No list of days, phases or "Period likely" notes. |
| ☐ | Add a plan: pick the day inside the form | Suggested days still appear in the form. The plan shows in the list with its date. Tap it to edit or delete. |

## 5b. Revision Phase 3: periods on the calendar

| ✓ | Step | Expected |
|---|---|---|
| ☐ | Calendar → tap the month name → pick a year two years ago | The calendar jumps there. **This month** brings you back. |
| ☐ | In that old month, tap a day → **Period started this day** → Save | The days show as a period. "Period saved. Predictions updated." |
| ☐ | Tap a day 2 days after it → **Period ended this day** → Save | The period is longer. |
| ☐ | Tap a day inside → **Edit this period** → **Delete period** | Gone. If you had logged bleeding, the checkbox clears it too. |
| ☐ | **Add period** with dates that overlap a period you logged | "Merge periods?" Merge makes one period; Cancel changes nothing. |
| ☐ | Make a period 11 days long | A gentle note appears; it still saves. |
| ☐ | Add a period that started today | Today shows Day 1; the widget updates. |
| ☐ | `flutter test integration_test/calendar_period_test.dart` (phone connected) | Passes and leaves no data behind. |

## 5c. Revision Phase 4: weight

| ✓ | Step | Expected |
|---|---|---|
| ☐ | Before turning anything on, look at the daily log, Insights and the report screen | No weight anywhere. |
| ☐ | Settings → **Track weight** on | A unit choice (kg / lb) and **Weight log and trend** appear. |
| ☐ | Open it → **Add weight** → type `62,4` → Save | Latest shows 62.4 kg; the entry is listed. A comma works as a decimal point. |
| ☐ | Add a few more on different days (tap the date to change it) | Changes and the trend chart appear. Picking a day that already has a weight says it will be replaced. |
| ☐ | Tap an entry → change it, then delete one | The list and numbers update; "Weight deleted". |
| ☐ | Settings → unit **lb** | Every weight is shown in lb. Typing in lb saves correctly. |
| ☐ | **Set goal** → Save | A progress bar and "… to go". **Remove goal** clears it. |
| ☐ | Daily log for today | A weight field: typing saves; clearing removes the day's weight. |
| ☐ | Insights | A Weight card with the latest value. |
| ☐ | Settings → Your data → Doctor report | An **Include weight** switch, off. On: the PDF has a Weight section. |
| ☐ | Turn **Track weight** off | Weight disappears everywhere again; your weights are kept for when you turn it back on. |
| ☐ | TalkBack on the Weight screen | The chart is read as one sentence (count, dates, lowest, highest). |

## 5d. Revision Phase 5: share with a partner

| ✓ | Step | Expected |
|---|---|---|
| ☐ | Settings → Your data → **Share with a partner** | Every box and switch is off. "Pick at least one thing to share." No QR code. |
| ☐ | Tick **next period** and **cycle phase** | A card appears with a heading and those two lines, then the QR code and two buttons. |
| ☐ | **Send as a message** | Android's share sheet opens with the same text. |
| ☐ | **Share as an image** | The share sheet opens with a picture of the card (sharp, readable). Try sending it to yourself. |
| ☐ | Turn on **Include my name** | The heading says "From [your name], via Tithi". (If no name is saved, the switch says to add one in Settings.) |
| ☐ | Turn on **Add a "how to support" line** | A tinted tip appears at the bottom of the card. |
| ☐ | Turn on **Neutral wording** | The card no longer mentions periods, phases or Tithi. The fertile window box is greyed out. The shared image file is called "update.png". |
| ☐ | Settings → turn on discreet mode, then open the screen again | Neutral wording starts on. |
| ☐ | Switch the phone to dark mode and share an image | The card is dark too, and readable. |
| ☐ | Scan the QR code with another phone's camera | It shows the same text. |

## 5e. Revision Phase 6: new look and logo

| ✓ | Step | Expected |
|---|---|---|
| ☐ | Look at the app icon on the home screen | A crescent moon holding a small flower, on a soft rose background (deep wine when the phone is in dark mode). Clear even when small. |
| ☐ | Android 13+: turn on **themed icons** (long-press the home screen → Wallpaper & style) | The icon turns into a one-colour version of the same moon and flower. |
| ☐ | Open the app from cold | The splash shows the moon and flower on cream (dark brown in dark mode), then the app. |
| ☐ | Settings → Appearance → **Colour**: tap Plum, then Lavender, then Dusty Rose | The whole app changes colour at once each time; the tick moves. |
| ☐ | Switch light / dark / system in each colour | Everything stays readable; no bright white flashes in dark mode. |
| ☐ | Open the Calendar | Period days are filled circles, predicted ones dashed rings, fertile days dotted rings, today a solid ring. The legend matches. |
| ☐ | Phone settings → Accessibility → **colour correction / grayscale** on, then open the Calendar | You can still tell period, predicted and fertile days apart by shape. Turn it off after. |
| ☐ | Add the home-screen widget, then change the colour in Settings | The widget follows the new colour after a moment. |
| ☐ | Get any reminder notification | The small icon is the moon and flower; the accent is rose. |
| ☐ | Phone font size at the largest, display size at the largest | No cut-off words on Today, Calendar, Settings, Weight or Partner share. |
| ☐ | Scroll Calendar, Insights and History quickly | Scrolling feels smooth, with no stutter (the 60 fps check). |

## 5f. Revision Phase 7: import, "Is your period here?", Today card, haptics

| ✓ | Step | Expected |
|---|---|---|
| ☐ | Settings → Your data → **Import period history (CSV)** → Choose a CSV file | Android's own file picker opens. Tithi never asks for a storage permission. |
| ☐ | Pick a Tithi spreadsheet export (Settings → Your data → Spreadsheet) | "This is Tithi's own export: the columns are set for you." Preview → the periods and flow days are listed. |
| ☐ | Pick a file with dates like 03/04/2025 | Tithi asks "Day first" or "Month first" and shows how the first dates read with each choice. Preview stays off until you choose. |
| ☐ | Import, then open Today and the Calendar | The new periods show at once and the predictions are updated. |
| ☐ | Settings → Import → **Undo last import** | The imported periods disappear; anything you logged yourself stays. |
| ☐ | Pick a photo or a very large file | A clear message; the app doesn't crash. |
| ☐ | With a period a few days past the expected date (or set the phone date ahead), open Today | The Today card asks "Is your period here?" with Yes today / Earlier / Not yet / Remind me tomorrow. |
| ☐ | Tap **Yes, it started today** | A light vibration, "Saved", and Today shows Day 1. |
| ☐ | Tap **Not yet** | The question goes away and comes back in 2 days. |
| ☐ | A week or more late | A calm card under the question: "Cycles can be late for many reasons", with "Ask Tithi about this". |
| ☐ | Settings → Reminders → turn on **Is your period here?** | At most one notification a day at the chosen time; none once a period is logged. With discreet mode on, the notification uses neutral words. |
| ☐ | Planner → Add plan → pick a day in the fertile window, then one near the next period | A small note inside the form only ("may…"). Saving still works. The planner list shows no dates or phases. |
| ☐ | Today card on a new install, after logging today, and with a medication due | "Welcome to Tithi" → "How are you today?" → "Iron is due today" with **Mark as taken** → a tip. One card only. |
| ☐ | Discreet mode on, then look at Today | Neutral words, no medication name, the info card folded behind "Learn more". |
| ☐ | Save a log, add a period, flip any switch | A light tap each time. Settings → **Gentle vibrations** off → no taps. |
| ☐ | Open Today | The moon eases into today's shape over about a second; screen changes fade quickly. |
| ☐ | Turn on **battery saver**, or Accessibility → **Remove animations**, then reopen Tithi | No moon movement and instant screen changes. |
| ☐ | Scroll Today, Calendar and Import quickly | Smooth, with no stutter (the 60 fps check). |

## 6. If something goes wrong

- Note the step, what you expected and what happened; a screenshot helps.
- If the app closes by itself, connect by USB and run `flutter logs` while you repeat the step, then share the output. Tithi never writes health data to logs.
