# Phase 1 Report: Project Setup, Data Layer and CI

**Date:** 2026-12-15 · **Toolchain:** Flutter 3.50.3 (Dart 3.14.3), JDK 17.0.21, Android Gradle Plugin 9.3.1, Gradle 9.5.0

## 1. What was delivered

| Area | Files |
|---|---|
| App entry and startup | `lib/main.dart` opens the encrypted database, then starts the app. If the database can't be opened it shows a recovery screen (`lib/app/startup_error_app.dart`). |
| App shell | `lib/app/app.dart` (Material 3, light/dark), `lib/app/router.dart` (go_router) |
| Encrypted database | `lib/core/database/`: `tables.dart` (schema v1, 7 tables), `app_database.dart` (Drift database, seeding, foreign keys), `encrypted_connection.dart` (SQLCipher key and checks), `db_key_manager.dart` (256-bit key in the Android Keystore) |
| Models (pure Dart) | `Cycle`, `DayLog`, `SymptomType`/`SymptomLog`, `Medication`/`MedicationLog` with `MedicationSchedule` (daily, 21/7 pack, every N days, as needed), `AppSettings` |
| Repositories | An interface in each feature's `domain/` and a Drift implementation in `data/`, for cycles, day logs, symptoms, medications and settings |
| Riverpod providers | `lib/core/repository_providers.dart`, `lib/core/database/database_providers.dart`, `lib/core/time/clock.dart` |
| Theme | `lib/core/theme/`: the "Dusk" palette and cycle-phase colors from Phase 0 |
| Home (temporary) | `lib/features/home/presentation/home_screen.dart`: shows the data layer working end to end; replaced in Phase 3 |
| Lint rules | `analysis_options.yaml`: `flutter_lints` plus strict casts, inference and raw types, and 23 extra rules |
| CI | `.github/workflows/ci.yml`: checks generated code is current, then formatting, analyze, tests with coverage, and a debug APK build |
| Migrations | `drift_schemas/default/drift_schema_v1.json` (schema snapshot), `test/drift/default/` (schema verification) |
| Android | Package `com.tithi.periodtracker`, minSdk 26, app label "Tithi". Cloud backup and device transfer are off (`res/xml/data_extraction_rules.xml`). |

### Schema v1

`cycles`, `day_logs`, `symptom_types` (18 built-in symptoms seeded), `symptom_logs`, `medications`, `medication_logs`, `settings` (single row). Rules are enforced by the database itself as well as by the Dart code:
- CHECK ranges (mood 1–5, sleep 0–24 h, BBT 34–43 °C, cycle length 15–90)
- a period end can't be before its start
- one period start per day
- foreign keys: a symptom with logged history can't be deleted, and deleting a medication deletes its doses
- only one settings row

The other tables from the Phase 0 plan (pain, products, life stages, planner, reminders, health samples) are added in the phases that use them, each with a tested migration.

## 2. Commands

```bash
cd C:\dev\tithi
flutter pub get
dart run build_runner build          # regenerate Drift code
flutter analyze
flutter test --coverage
flutter build apk --debug
flutter test integration_test        # needs a phone or emulator
```

## 3. Quality Gate

| Check | Result |
|---|---|
| `flutter analyze` shows 0 issues | ✅ **No issues found** |
| `flutter test` passes (repository CRUD and migration tests) | ✅ **103 tests, all passed** |
| App launches on an emulator / device | ⏳ **Pending: no device connected.** The debug APK builds (`√ Built build\app\outputs\flutter-apk\app-debug.apk`), and the app launch is covered by widget tests on the host. |
| Database file confirmed encrypted | ✅ **On the host, with the real SQLCipher library.** ⏳ The on-device check is pending (see below). |

### Encryption evidence (`test/core/database/encrypted_connection_test.dart`, all passing)

- The linked library answers `PRAGMA cipher_version`, so it is SQLCipher.
- The database file does **not** start with the `SQLite format 3` header.
- A note saved in the database (`SECRET-NOTE-123`) does not appear anywhere in the file's bytes.
- Opening the file without a key fails, and opening it with the wrong key fails.
- Reopening with the stored key reads the data back.
- If the key is missing but the file exists, `DatabaseKeyLostException` is raised and the recovery screen is shown.
- A malformed key is rejected before it reaches SQL.
- The APK contains `libsqlcipher.so` for arm64-v8a, armeabi-v7a and x86_64, and **no** plain `libsqlite3.so`.

### Test breakdown

| Suite | Tests |
|---|---|
| Cycle repository (CRUD, ordering, duplicates, DB constraints, streams) | 11 |
| Day log repository (all fields, upsert, empty deletes, ranges, validation) | 10 |
| Symptom repository (seeding, custom, archive/restore, upsert, foreign keys) | 11 |
| Medication repository and schedules (CRUD, doses, cascade, 21/7, weekly, JSON) | 19 (8 + 11) |
| Settings repository (defaults, round-trip, validation, single row) | 8 |
| Encrypted connection | 8 |
| Key manager | 7 |
| Migrations (v1 snapshot validation, reopen keeps data, user_version, foreign keys) | 5 |
| LocalDate, clock, converters | 16 |
| Widgets (home, dark mode, startup recovery screen) | 8 |

### Coverage

79.3% of lines (858 of 1,082), excluding generated `*.g.dart` files. All five repository implementations, the key manager and the recovery screen are at 100%. The lowest numbers are in declarative code: Drift table definitions (read by the code generator, not run) and provider wiring. Phase 1 has no coverage target; Phase 2 targets 90% or more for the cycle engine.

### Debug APK

184.7 MB. This is normal for a debug build: it holds three CPU architectures, the debug Flutter engine and a Vulkan validation layer. Release size is measured and reduced in Phases 10 and 11.

## 4. Pending on-device checks

1. On your Android phone: **Settings → About phone →** tap **Build number** 7 times, then **Settings → Developer options → USB debugging: on**.
2. Connect the phone by USB and accept the "Allow USB debugging?" prompt.
3. Then run (or ask Claude to run):
   ```bash
   adb devices                      # phone should be listed
   flutter test integration_test    # launches the real app, logs a period,
                                    # and checks the database file on the phone is encrypted
   ```

## 5. Changes from the plan, and why

| Change | Reason |
|---|---|
| Material imports use `package:material_ui` | Flutter 3.47+ deprecates `package:flutter/material.dart`; Material is now a separate package. |
| SQLCipher comes from `package:sqlite3` hooks instead of `sqlcipher_flutter_libs` | `sqlcipher_flutter_libs` has reached end of life with sqlite3 3.x. The `source: sqlcipher` option bundles SQLCipher for Android, iOS and the test host, so encryption is also checked by automated tests. |
| Tables beyond the five Phase 1 models are deferred | Each one arrives with the phase that needs it, together with a real, tested migration. |
| Fonts (Fraunces, Inter) deferred to Phase 3 | They belong with the visual work. The Phase 1 screen uses the system font. |
| Java installed as a portable JDK in `C:\dev` | The winget installer was cancelled at the Windows admin prompt (exit 1602). The portable JDK needs no admin rights. |
| `build_runner` without `--delete-conflicting-outputs` | The flag was removed in the current build_runner. |
| Gradle wrapper uses the `-bin` distribution | It's smaller than `-all`, which matters on a slow connection. |

## 6. Notes for later phases

- The **INTERNET permission** appears only in the debug and profile manifests, which Flutter uses for hot reload. The main manifest doesn't request it. Phase 11 verifies the release build has no INTERNET permission.
- The **release build** is still signed with the debug key. Phase 11 replaces that with your upload key.
