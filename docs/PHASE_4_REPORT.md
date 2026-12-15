# Phase 4 Report: Extended tracking, conditions, life stages

**Date:** 2026-12-16

## 1. What was delivered

### Tracking

| Area | Where | What it does |
|---|---|---|
| **Symptoms** | `tracking/domain/symptom.dart`, `daily_log/presentation/log_sections.dart` | 31 built-in symptoms, up from 18, in six groups: pain, digestion, skin, body, mood, other. New ones include irritability, anxiety, low mood, mood swings, feeling overwhelmed, poor concentration, pelvic pain, pain during sex, painful bowel movements, clots, vaginal dryness, extra hair growth and hair thinning. **Custom symptoms:** "Add a symptom" names one, saves it and logs it straight away; custom symptoms appear under "Your own". |
| **Wellbeing** | `log_sections.dart` (`MoreDetailsSection`) | Mood and energy as before, plus sleep hours (stepper), sleep quality 1–5, stress 1–5 and libido 1–5, in a "More details" panel. The panel starts open if anything in it is already logged. |
| **Fertility signs** | same | Discharge (none, dry, sticky, creamy, watery, egg white, unusual colour or smell), ovulation test (negative, positive, peak) and **BBT** in °C or °F (set in Settings). The temperature is always stored in °C, and the field accepts 34–43 °C. |
| **Products** | `tracking/domain/product.dart`, `data/drift_product_repository.dart` | Pads, tampons, cup, disc, period underwear, liners. Tap to add one; delete clears it. 1–50 per product per day. |
| **Medications & birth control** | `medications/presentation/medications_screen.dart` | List, add, edit and stop. Kinds: pill, patch, ring, injection, supplement, other. Schedules: daily, cyclic (for example 21 on, 7 off), every N days, as needed, each with a time. "Today" lets you mark each dose taken or skipped. The reminder **data** is complete; the notifications that use it arrive in Phase 5. |

### Modes

The user chooses a **life stage**: track, trying to conceive, pregnant, postpartum, perimenopause or menopause. They can also turn on any **conditions**: PCOS, endometriosis, fibroids, perimenopause, menopause. Both are in Settings.

`conditions/domain/mode_rules.dart` turns those choices into one set of thresholds. When choices conflict, the most careful value wins. For example, PCOS + fibroids gets PCOS's 60-day cycle range and fibroids' lower bleeding limits. Postpartum turns off the long-period and heavy-day alerts, because bleeding for weeks after birth is expected.

| Mode | What changes |
|---|---|
| Track (default) | Typical cycle 21–35 days. Long period alert after 7 days, very heavy after 2 days, products after 10 a day, severe pain after 3 days, no period after 90 days. |
| Trying to conceive | Adds a gentle check-in after 12 months of trying. |
| Pregnant | No predictions. Shows the week of pregnancy and an estimated due date (LMP + 280 days). **Any bleeding is an urgent notice.** |
| Postpartum | No predictions. Shows weeks since birth and a hint about when bleeding needs a doctor. Bleeding alerts are off. |
| Perimenopause | 21 days of grace before "late". Cycles from 18 to 60 days count as typical. Shows a milestone notice after 365 days with no period. |
| Menopause | No predictions. **Any bleeding is an urgent notice.** |
| + PCOS | 14 days of grace before "late". Cycles up to 60 days count as typical. |
| + Endometriosis | The severe-pain notice comes after 2 days instead of 3. |
| + Fibroids | Very heavy after 1 day; the product notice comes after 8 a day. |

`conditions/domain/mode_advisor.dart` checks the logs against these rules and gives the notices shown on Today, each with "This is not a diagnosis." The **urgent** ones (bleeding in pregnancy or after menopause, very high product use) use the error colour, a different icon and the title "Please check this".

### PMS / PMDD

`insights/domain/pms_analyzer.dart` compares the **7 days before each period** with **cycle days 4–10**, cycle by cycle.

- **Symptomatic cycle:** the "before" average is at least 1.5 and at least 1.3 × the "after" average. Only cycles of 17–90 days count, and only when each window has at least 3 logged days.
- **PMDD-like pattern:** at least 5 different symptoms including a core mood symptom, at least 2 days of moderate or worse mood symptoms, and mood symptoms that mostly clear after the period.
- **Result:** the pattern needs 2 or more symptomatic cycles. Confidence is high with 4+ cycles analysed, medium with 3 and low below that.

The Today card says "your logs show…", lists the top symptoms, explains how it is measured and says only a doctor can diagnose PMDD.

### Database (schema v3)

- **New table:** `product_logs`. The pair (date, product) is unique.
- **New column:** `settings.stage_started_on`. It records when the current life stage began; onboarding fills it in. Pregnancy and postpartum fall back to it when there is no period to count from. Choosing the same stage again does not reset it.
- **Migration:** the v2 → v3 step creates the table, adds the column and seeds the 13 new built-in symptoms. It keeps every existing row.

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Unit tests for PMS/PMDD scoring and per-mode thresholds | ✅ **Pass** | `test/features/insights/pms_analyzer_test.dart` (14 tests): not enough data, PMS pattern, symptoms all month (no pattern), a rise below the minimum score, 1 of 3 cycles, PMDD-like vs PMS, low mood from the mood scale, mood that continues after the period, windows with too few logs, custom symptoms not scored, very short or long cycles skipped, and cycle order not mattering.<br>`test/features/conditions/mode_rules_test.dart` (13 tests): the standard limits, each stage and condition, most careful value wins, a switched-off notice stays off, order does not matter, and every stage × condition combination gives valid limits.<br>`test/features/conditions/mode_advisor_test.dart` (31 tests): each notice at its threshold and one below it (for example 8 vs 7 period days, 10 vs 9 products), the mode-specific limits (fibroids, endometriosis, PCOS, perimenopause), postpartum and pregnancy suppressions, old or future data ignored.<br>`stage_progress_test.dart` (7 tests): pregnancy week and due date, postpartum weeks. |
| 2 | Switching modes never loses or corrupts data (migration and integration tests) | ✅ **Pass** | **Migration:** `test/drift/default/migration_test.dart` checks the schema after v1→2, v1→3 and v2→3 against the generated snapshots. A data test fills a v2 database with every kind of row, upgrades it to v3 and checks each row is unchanged, plus the 13 new symptoms.<br>**Integration:** `test/app/mode_switch_integrity_test.dart` snapshots every data table, then switches through **all 6 stages × all 32 condition combinations (192 switches)** at the repository level. Every row of every table must be equal afterwards. A widget test then does the same through the real Settings screen: it taps each stage, turns each condition on and off, visits every screen in each mode and checks the snapshot again. |
| 3 | Copy review done: inclusive and non-diagnostic | ✅ **Pass** | [`docs/COPY_REVIEW.md`](COPY_REVIEW.md): a word scan of all 318 strings found no gendered or judging words. Every alert is listed and checked. `home_modes_test.dart` asserts that the disclaimer appears on notices and inside the PMS card. |

### Standing checks

| Check | Result |
|---|---|
| `flutter analyze` | ✅ No issues found |
| `dart format --set-exit-if-changed` | ✅ Clean |
| `flutter test` | ✅ **404 passed, 0 failed** (Phase 3: 292) |
| Coverage, generated code excluded | ✅ **92.2%** (3368 / 3652 lines) |
| `flutter build apk --debug` | ✅ Built in 23 s (incremental), 220.2 MB |

### New UI tests

- `log_sections_test.dart` (11): symptom groups, custom symptoms, products, more details, BBT in both units.
- `medications_screen_test.dart` (7): add, edit, stop, every schedule, dose marking, as-needed has no "skipped".
- `home_modes_test.dart` (8): pregnancy and postpartum cards, gentle and urgent notices, the PMS card.
- `settings_screen_test.dart` (+4): conditions, temperature unit, stage start date, medications.
- `product_repository_test.dart` (6).
- `layout_test.dart` (+3 per screen size): daily log with every section open, the medications list and editor, and Today with the pregnancy card. Each runs at 360 × 640 dp, with text at 1.0× and 2.0×.

### Bugs found by the tests

- **Medication dose card overflowed by 99 px** at 360 dp with 2× text. The name and chips were in one Row. Now the name sits above a wrapping row of chips.
- **Postpartum + fibroids would have flagged normal postpartum bleeding.** Long-period and heavy-day limits are now nullable, and "off" wins when combining.

## 3. Pending on the phone

No Phase 4 checks need a device. The Phase 1 and Phase 3 device checks (encryption at rest and the 60 fps profile run) are still pending the phone test.

## 4. Next

Phase 5: insights, reminders (medication and period notifications using the schedule data from this phase), home-screen widget and planner.
