# Phase 7 Report: Reports and local backup

**Date:** 2026-12-16

Everything in this phase runs on the phone. Files leave the app only when the user picks a place in Android's own save screen or share sheet. Tithi still has **no internet permission** and gets **no storage permission**.

## 1. What was delivered

| # | Deliverable | Where |
|---|---|---|
| 1 | **Doctor report PDF** | `lib/features/data_export/domain/doctor_report.dart` works out the figures, and `data/pdf_report_renderer.dart` draws an A4 PDF with package `pdf` (pure Dart, on the phone). Screen: Settings → Your data → Doctor report. |
| 2 | **Encrypted backup and restore file** | `domain/backup_codec.dart` (Argon2id → AES-256-GCM, package `cryptography`), `data/database_dump.dart` (every table, row by row) and `data/backup_service.dart`. Screen: Settings → Your data → Encrypted backup. |
| 3 | **CSV export** | `domain/csv_exporter.dart`. Screen: Settings → Your data → Export to a spreadsheet. |
| 4 | **Optional local partner share** (the user picks the fields; QR code or message) | `domain/partner_share.dart`, `presentation/partner_share_screen.dart` (QR code with `qr_flutter`, drawn on the phone). Screen: Settings → Your data → Share with a partner. |

New packages: `pdf` 3.13.1, `cryptography` 2.9.0, `file_picker` 13.6.3 (Android's save and open screens), `share_plus` 13.3.1 (the share sheet) and `qr_flutter` 4.1.0. None of them uses the network, and `test/app/no_network_test.dart` still passes.

### Doctor report

- **Options:**
  - time covered: last 3, 6 or 12 months, or everything;
  - an optional name, which is not saved anywhere;
  - "Include your notes", off by default because notes can be personal.
- **Sections:**
  - **At a glance:** periods started, days with logs, median cycle length with its range and the number of cycles, regularity and standard deviation, median period length, the next expected period, mode and conditions.
  - **Cycle history:** a table with one row per period, showing period days, cycle length, flags and the user's notes. Flags: left out of averages and why, short cycle (under 21 days), long cycle (over 35 days).
  - **Bleeding:** heavy days per period, and the most products used in one day.
  - **Symptoms:** days logged, usual severity, and the share falling in the 7 days before a period.
  - **Pain**, by body area.
  - **PMS and PMDD screen**, from the existing analyzer.
  - **Unusual changes**, from Layer C.
  - **Medications and supplements:** taken, skipped and late.
  - **Notes**, if chosen.
  - **A disclaimer** at the end.
- **Long histories** flow across as many pages as needed. Table headers repeat on each page, and every page shows "page N of M". A note longer than 600 characters is shortened, so no row needs more than one page.
- **Language:** the report is in **English**, the usual language of clinical notes. The PDF library cannot shape Devanagari (it draws vowel signs in the wrong place), so a Nepali report would be wrong. The app's own fonts are embedded: Inter, with Noto Sans Devanagari for any Devanagari in notes. Known limit: such notes may show vowel signs out of place.

### Backup file format

```
"TITHIBAK" (8 bytes) | format version (1 byte) | header length (2 bytes) | header JSON | AES-256-GCM ciphertext | 16-byte tag
```

- **Key:** Argon2id(password, random 16-byte salt) with OWASP's setting of **19 MiB, 2 passes, 1 lane**. That takes about 0.6 s on the PC and runs on a background isolate so the screen stays smooth. The settings are stored in each file, so later versions can raise them.
- **Encryption:** AES-256-GCM with a random 12-byte nonce. The magic, version and header are the associated data, so changing the Argon2 settings or the nonce also fails the check.
- **Content:** gzip of a JSON dump of **every table, row by row, ids included**, with the schema version. A restore gives back exactly the same rows.
- **Restore is all or nothing:**
  1. The file is decrypted and **fully validated** before anything is touched: known tables only, known columns only, plain values only.
  2. One transaction deletes every row and inserts the backup's rows.
  3. Any database error rolls the whole transaction back.
- **Older backups:** a backup from an older schema gets that schema's missing defaults added. A backup from a newer app is refused.
- **Crafted files:** header values outside sane limits are refused before any work (memory over 256 MiB, more than 10 passes or more than 4 lanes).
- **Minimum password length:** 8 characters, typed twice. The screen warns that a forgotten password cannot be recovered by anyone.
- **No custom crypto:** only Argon2id and AES-GCM from `package:cryptography`, as the spec requires.

### CSV export

- **Layout:** one row per day with anything logged. It covers flow, mood, energy, stress, libido, sleep, discharge, temperature (°C), ovulation test, symptoms with severity, pain by area, products, medications with dose status, day notes and period notes. It also has a cycle day, a period flag and a period-start flag.
- **Stable values:** columns and values are English codes (`cramps:2`, `lowerBack:6`, `pad:3`), so the file is the same whatever the app language. Custom symptoms use the user's own name.
- **Format:** RFC 4180 quoting and UTF-8 with a byte-order mark, so spreadsheets show non-English notes correctly.
- **Formula protection:** text starting with `= + - @` gets a leading apostrophe, so a spreadsheet does not run it as a formula (OWASP CSV injection).
- **Warning:** the screen says the file is not encrypted.

### Partner share

- **Fields the user can pick:** next period, whether the period is on now, cycle phase, fertile window, today's mood and energy, and today's symptoms.
- **Defaults:** only "next period" and "cycle phase" are ticked to start with.
- **Fields not picked are never copied** into the share object, so they cannot reach the text or the QR code.
- **Fertile window:** the line always adds "This is not a method of contraception."
- **How it is shared:** the QR code is drawn on the phone, and a partner reads it with any camera. "Send as a message" uses the share sheet. Nothing is uploaded.

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Backup → wipe → restore round trip gives identical data (automated test) | ✅ **Pass** | `backup_test.dart`, "backup, wipe, restore gives identical data":<br>1. A database is filled with 10 cycles of varied data in **every table**: cycles (one excluded, with a note), day logs with every field including decimals and nulls, built-in and custom symptoms, pain, products, a medication with 200+ dose logs, changed settings and reminders, and a planned event.<br>2. It is backed up.<br>3. A **brand-new database** is restored from the file.<br>4. A comparison of **every row of every table**, as SQLite stores it, is identical.<br>Also tested:<br>• restoring over changed data puts every table back;<br>• live screens update after a restore;<br>• the real Argon2id setting (19 MiB) round-trips;<br>• an older-schema backup gets the newer defaults.<br>In the app: `data_screens_test.dart` saves a backup through the screen, deletes a period, restores and checks the periods are back. |
| 2 | Wrong password or corrupted backup fails safely with a clear message | ✅ **Pass** | `backup_test.dart`, group "fails safely". Each case below gets its own error, and the database is compared before and after to show **nothing changed**:<br>• wrong password;<br>• a flipped byte anywhere in the encrypted part or the tag;<br>• changed Argon2 settings in the header;<br>• a cut-short file at 3 different lengths;<br>• a garbled header;<br>• header limits exceeded;<br>• a file that is not a backup (a PDF, an empty file);<br>• a newer file format;<br>• a backup from a newer app;<br>• unknown tables, columns or value types;<br>• valid encryption around something that is not JSON or not gzip.<br>A row that breaks a database rule (mood 9) **rolls the whole restore back**.<br>UI (`data_screens_test.dart`): the wrong password shows "Couldn't open the backup: the password is wrong, or the file was changed or damaged. Nothing was changed."; a photo shows "This file isn't a Tithi backup. Nothing was changed."; an unreadable file and cancelling the confirmation are also covered. Every message is listed in [COPY_REVIEW.md](COPY_REVIEW.md#phase-7-strings-reports-backup-export-partner-share). |
| 3 | PDF renders correctly on long histories | ✅ **Pass (PC); phone viewing pending** | `doctor_report_test.dart`, "a 12-year history":<br>• **151 periods** over 13 years render to **many pages**;<br>• text is pulled out of the PDF itself, and **every period start date is in it**;<br>• the cycle table header repeats on the pages it continues onto;<br>• the last page says "page N of N";<br>• the name is printed;<br>• it finishes well under the 20 s limit set.<br>Also tested: the app's fonts with a Devanagari note; a 2,000-character note staying within 3 pages; an empty history rendering "nothing logged" lines.<br>**Visual check:** a 4-year report was drawn with the app's fonts and rasterized with PyMuPDF. All 4 pages were looked at: tables flow across pages, header rows repeat, rows shade alternately, numbers are right-aligned and the footer is correct.<br>**Phone:** open a saved report in the Files app ([PHONE_TEST_GUIDE.md § 4](PHONE_TEST_GUIDE.md#4-your-data-phase-7-settings--your-data)). |
| 4 | Partner share contains only the fields the user selected | ✅ **Pass** | `partner_share_test.dart` checks **all 64 combinations** of the 6 fields. For each one:<br>• the message has a line for every picked field and **no trace of any other**, including no symptom names, no contraception line and no fertile dates;<br>• the share object holds null for every field not picked.<br>`data_screens_test.dart`: the preview and QR code show only the default two fields; ticking the fertile window adds exactly that line; unticking everything removes the QR code and the send button; the text sent equals the preview. |

## 3. Tests and checks

| Check | Result |
|---|---|
| `dart format --set-exit-if-changed lib test integration_test` | Clean |
| `flutter analyze` | **No issues found** |
| `flutter test --coverage` | **688 passed, 0 failed** (623 before; 65 new in `test/features/data_export/`) |
| Coverage (generated code excluded) | **92.5%** (6650 of 7193 lines), up from 91.5%. New code: backup codec, database dump, backup service, export loader and partner share 100%; CSV 98.6%; report model 98.4%; PDF renderer 96.4%; screens 94.7–99.0%. `file_gateway.dart` is 17.6%: it only calls Android's pickers and share sheet, which are checked on the phone. |
| Python ML tests (`ml/`) | 18 passed (unchanged) |
| Release APK | Built in 309 s, **98.2 MB**. This is a universal APK holding all three CPU types; it was 91.6 MB in Phase 6, so the new packages' code and native helpers add 6.6 MB. Splitting by CPU type and the Play bundle come in Phase 10–11. |
| Permissions in the release APK (`aapt2 dump permissions`) | **Unchanged from Phase 6:** `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, `VIBRATE`, `POST_NOTIFICATIONS`, plus `WAKE_LOCK`, `ACCESS_NETWORK_STATE` and `FOREGROUND_SERVICE` from `androidx.work`. **No `INTERNET` and no storage permission:** the file pickers use Android's Storage Access Framework. |

## 4. Phone checks pending

Listed step by step in [PHONE_TEST_GUIDE.md § 4](PHONE_TEST_GUIDE.md#4-your-data-phase-7-settings--your-data):

- saving through Android's save screen;
- opening the PDF and the CSV in other apps;
- the share sheet;
- a full backup → restore, optionally on a reinstalled app;
- scanning the QR code with another phone;
- 0 B of network use.

## 5. Notes for later phases

- **Phase 9 (delete all data):** the share sheet needs a temporary copy of a shared file in the app's cache folder. "Delete all data" must clear the cache too. Backups the user saved elsewhere are theirs to delete; the app keeps no copy.
- **Phase 9 (localization):** report strings are in the ARB file like every other string, but the report is always drawn in English for the reason above.
- **v1.1 (encrypted sync):** the spec's recovery key and per-record encryption belong to the sync design. This phase is a single local file with one password.
