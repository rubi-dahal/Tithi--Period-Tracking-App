# Revision, Phase 8: final regression and release build

The last phase of [REVISION_BRIEF.md](REVISION_BRIEF.md): a full test run with coverage, version 1.1.0 (build 2) with a changelog, the signed AAB and APK, refreshed store screenshots, and the privacy and Data Safety review.

## 1. What was done

### Version and changelog
- `pubspec.yaml`: **1.1.0+2** (was 1.0.0+1).
- [CHANGELOG.md](../../CHANGELOG.md) lists everything the revision added and changed.

### Release signing
- **New upload key:** `C:\dev\tithi-keys\tithi-upload.jks` (RSA 4096, alias `upload`, certificate `CN=Tithi, O=Tithi`). It is outside the repository.
- **Passwords:** in the git-ignored `android/key.properties`, with a backup copy next to the keystore.
- **Gradle:** `build.gradle.kts` signs release builds with this key when `key.properties` exists, and falls back to the debug key otherwise, so a fresh checkout still builds.
- **Nothing secret is committed:** `git status` and the staged file list were checked before committing; `*.jks`, `*.keystore` and `key.properties` are ignored.
- **More:** [docs/RELEASE.md](../RELEASE.md) covers building, checking the signature and backing up the key.

### Bug found and fixed: the release build failed
- **Symptom:** the first `flutter build appbundle` failed at resource linking: `drawable/launch_background not found`.
- **Cause:** the source file was fine. Gradle's incremental resource merge had dropped it when Phase 6 deleted the template's duplicate `drawable-v21/launch_background.xml`. No Android build had run since, so the tests passed.
- **Fix:** cleared the stale release resource caches and rebuilt; both builds now succeed.
- **New test:** `test/app/android_resources_test.dart` checks that every `@drawable`, `@mipmap`, `@layout` and `@xml` reference in the manifest and resources has a file. A real missing resource now fails `flutter test`, not the release build.

### Store assets
- **Screenshots:** `docs/store/screenshots/` holds 12 PNGs at **1080 × 1920** (9:16): Today, Calendar, Insights, Daily log, Planner and Privacy, in light and dark.
  - They are rendered from the real app with made-up sample data by `tool/render_screenshots_test.dart` (run with `flutter test tool/render_screenshots_test.dart`).
- **Icon:** the 512 px Play icon and the brand renders from Phase 6 are unchanged (`docs/brand/`).

### Privacy and Data Safety
- **Docs:** [docs/PRIVACY_AND_DATA_SAFETY.md](../PRIVACY_AND_DATA_SAFETY.md) has the 1.1.0 review, the Data Safety answers and the privacy policy text for the store listing.
- **Privacy page:** it now also says that an imported CSV file is read on the phone and not kept (English and Nepali).

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | `flutter analyze` 0 issues; all tests pass; coverage report shown | ✅ **Pass** | **No issues found.**<br>**1109 passed, 0 failed** (1107 after Phase 7, plus the 2 new Android resource tests).<br>Coverage: **94.2% of lines** (9,871 of 10,476) in `lib/`, leaving out generated code (`*.g.dart`, `l10n/gen`, migration steps) and the declarative `tables.dart`. Table below. |
| 2 | Manual regression of core flows: onboarding, daily log, calendar, predictions, insights, reminders, reports, backup/restore, lock, delete-all, import, late-period prompt, Today card | ✅ automated / ⏳ **pending phone test** | Automated: each flow has widget tests through the real app (`app_flow_test`, the screen tests, `layout_test`, `accessibility_test`).<br>On a phone: [PHONE_TEST_GUIDE.md](../PHONE_TEST_GUIDE.md) §2–§5f has a step for each flow. You said you'll test on your phone. |
| 3 | Signed release AAB builds and is smoke-tested on a device | ✅ builds / ⏳ **pending phone test** | `build/app/outputs/bundle/release/app-release.aab`, 87.2 MB, `jarsigner -verify`: **jar verified**, signed by CN=Tithi, O=Tithi.<br>`app-release.apk`, 101.2 MB, `apksigner verify`: **v2 verified**, same certificate. versionCode 2, versionName 1.1.0, targetSdk 36, minSdk 26.<br>Smoke test on a device: pending phone test (no phone connected here). |
| 4 | Data Safety and privacy policy reviewed: nothing new leaves the device (name, weight, imported files, partner snapshot stay local) | ✅ **Pass** | `aapt2 dump permissions` on the release APK: **no `INTERNET` permission.** The full list is RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, USE_BIOMETRIC, USE_FINGERPRINT, VIBRATE, POST_NOTIFICATIONS, WAKE_LOCK, ACCESS_NETWORK_STATE and FOREGROUND_SERVICE.<br>The last two come from AndroidX WorkManager (used by the home-screen widget plugin). They only read whether a network exists and run scheduled work; neither can send data.<br>No storage permission. Table in [PRIVACY_AND_DATA_SAFETY.md](../PRIVACY_AND_DATA_SAFETY.md). |
| – | TalkBack check of changed screens | ✅ automated / ⏳ **pending phone test** | `accessibility_test` runs Flutter's guideline checks (tapped controls have labels, tap targets are at least 48 dp, text contrast) on every main screen, in every palette, in light and dark. The Today card reads the moon, the step and each button separately (`semanticContainer: false`). Listening with TalkBack on a phone: pending phone test. |
| – | Store screenshots and icon assets refreshed | ✅ **Pass** | 12 screenshots at 1080 × 1920; the Play icon is from Phase 6. |

### Coverage by area (line coverage, generated code left out)

| Area | Lines hit | Coverage |
|---|---|---|
| app | 202 / 206 | 98.1% |
| core (database, l10n, motion, theme, time, widgets, providers) | 925 / 964 | 96.0% |
| features/calendar | 493 / 511 | 96.5% |
| features/conditions | 206 / 217 | 94.9% |
| features/cycle_engine | 574 / 588 | 97.6% |
| features/daily_log | 720 / 749 | 96.1% |
| features/data_export | 1295 / 1350 | 95.9% |
| features/data_import | 581 / 638 | 91.1% |
| features/home | 499 / 511 | 97.7% |
| features/home_widget | 79 / 100 | 79.0% |
| features/insights | 437 / 445 | 98.2% |
| features/medications | 445 / 490 | 90.8% |
| features/ml | 908 / 974 | 93.2% |
| features/onboarding | 185 / 185 | 100% |
| features/planner | 308 / 336 | 91.7% |
| features/reminders | 379 / 456 | 83.1% |
| features/security | 555 / 608 | 91.3% |
| features/settings | 362 / 392 | 92.3% |
| features/tracking | 174 / 193 | 90.2% |
| features/weight | 544 / 563 | 96.6% |
| **Total** | **9871 / 10476** | **94.2%** |

The lowest two areas are mostly thin wrappers around Android plugins, which can't run on the test VM: `notification_gateway.dart` (0 of 49 lines) and `home_widget_gateway.dart` (1 of 10). Their callers are tested with fakes, and the real plugins are checked on the phone (`NOTIFICATIONS_TEST_STEPS.md`).

## 3. Installing the new APK
Earlier test APKs were signed with the debug key; this one uses the upload key. Android won't update an app across different keys and says **"App not installed"**.
1. **Back up** any data you want to keep (Settings → Your data → Backup).
2. **Uninstall** the old Tithi.
3. **Install** `Tithi-1.1.0.apk`.
4. **Restore** your backup if you made one.

A signature clash like this is also the most likely reason an earlier APK wouldn't install on your own phone, if an older Tithi build was already on it.

## 4. Commands
```sh
flutter analyze
flutter test --coverage
flutter test tool/render_screenshots_test.dart
flutter build appbundle --release
flutter build apk --release
```
