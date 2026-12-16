# Privacy policy and Play Data Safety (v1.1.0)

This is reviewed for every release. For 1.1.0 the question was: does anything new leave the phone? The new data is the name, weight, imported CSV files and the partner snapshot. **The answer is no.**

## 1. Review for 1.1.0

| New in 1.1.0 | Where it lives | Leaves the phone? |
|---|---|---|
| Your name (greeting) | `settings.user_name`, in the encrypted database | **No.** Never in notifications or the widget. In a partner message only if you tick "Include my name". |
| Weight entries and goal | `weight_logs` and settings, in the encrypted database | **No.** Never in notifications or the widget. In the report, spreadsheet and backup only when you make one. |
| Imported CSV file | Read once in memory through Android's file picker. Only the periods and flow found are saved, in the encrypted database. | **No.** The file isn't copied or kept, and there is no storage permission. |
| Partner snapshot | A text you choose to send through Android's share sheet, built from the fields you tick. Nothing is shared by default. | **Only when you share it yourself**, to whoever you pick. Tithi has no server and keeps no link. |
| "Is your period here?" snooze, haptics setting, import history | Settings and `import_batches`, in the encrypted database | **No.** |

### How the review was checked
- **Release manifest:** it has **no `INTERNET` permission** (`no_network_test`). The merged manifest of the release build is checked too; see the Phase 8 report.
- **No networking code:** there are no networking code or packages in `lib/`, and no analytics, ads or crash-reporting dependencies (`no_network_test`).
- **No storage permission:** there are no storage or media permissions in any manifest (`import_screen_test`).
- **Android cloud backup is off** for app data (`allowBackup=false` and the data-extraction rules), so the encrypted database is never copied to a cloud account.

## 2. Play Data Safety answers

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No.** "Collected" in Play's sense means sent off the device. Tithi has no internet permission, so nothing is collected. |
| Is all user data encrypted in transit? | Not applicable: no data is transmitted. |
| Do you provide a way for users to request that their data is deleted? | **Yes.** Settings → Privacy & security → **Delete all data** removes the database, keys and cached files on the phone. |
| Data shared with third parties | **None.** A file or message you share yourself through the share sheet is your action, not the app sharing data. |

**Health apps declaration:** a menstrual and cycle tracker with no medical claims, no diagnosis and no contraception claims.

## 3. Privacy policy (text for the store listing URL)

> **Tithi: Privacy policy** (version 1.1.0)
>
> **What Tithi keeps.** Tithi keeps only what you enter: periods, symptoms, moods, notes, medications, plans, your name if you add one, and weight if you turn it on. It is stored only on your phone, in a database encrypted with AES-256 whose key is protected by the Android Keystore.
>
> **Nothing leaves your phone.** Tithi has no account, no server, no ads, no analytics and no trackers. It does not have permission to use the internet.
>
> **Files you choose to make or share.** A report, spreadsheet, backup or partner message is created only when you ask, and goes only where you choose (Android's Save screen or share sheet). Backups are protected with your password. A CSV file you import is read on your phone and not kept.
>
> **Permissions.** Notifications (for reminders you turn on), exact alarms (for medication reminders, if you allow them), fingerprint (only if you turn on fingerprint unlock), and starting after a restart (to restore reminders). Tithi asks for no location, contacts, camera, microphone or storage permission.
>
> **Deleting your data.** Settings → Privacy & security → Delete all data erases everything Tithi stores on the phone. Uninstalling the app does the same.
>
> **Not medical advice.** Predictions are estimates. Tithi does not diagnose and is not a method of contraception.
>
> **Contact:** the developer's support address on the Play Store listing.
