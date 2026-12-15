# Copy review: inclusive and non-diagnostic

**Date:** 2026-12-16 · **Scope:** every string in `lib/l10n/app_en.arb` (318 strings) · **Reviewed for:** Phase 4 Quality Gate

## Rules the copy follows

1. **No gendered words.** The app is for anyone who has periods. We say "you", "people", "your body". We never say woman, women, she, her, girl, lady, female, feminine, mother or wife.
2. **No judgement words.** We never call a period or a cycle "normal" or "abnormal". We avoid "sanitary" and "hygiene" for products, which suggest periods are unclean.
3. **No diagnosis.** The app describes what the user logged and suggests a doctor when it is worth one. It never says "you have X". Every alert card ends with "This is not a diagnosis."
4. **Facts, not alarm.** Notices start with what was logged ("You logged…", "It has been N days…"), then say what to do. Only real red flags use the urgent style.
5. **Not contraception.** Anything about fertility says the app is not a method of contraception.

## How it was checked

- **Word scan** over the whole ARB file (case-insensitive, whole words):
  `wom[ae]n|she|her|hers|girls?|lad(y|ies)|female|feminine|mother|mum|mom|wife|sanitary|hygiene|abnormal|normal|diagnos(e|is|ed)|you have|disorder|infertil*`
  - **Result:** 6 matches. All 6 are disclaimers ("not a diagnosis", "does not diagnose", "only a doctor can diagnose PMDD") plus "You have been trying…" in the TTC check-in, which describes the user's own goal. **No gendered or judging words.**
- **Code check:**
  - `_NoticeCard` in `home_screen.dart` always shows `noticeNotDiagnosis`, and so does the PMS card.
  - `home_modes_test.dart` asserts that "This is not a diagnosis." appears on the notice card and inside the PMS card.
- **Read-through:** every alert string below was read in full.

## Every alert and insight string

| Key | Style | Text | Verdict |
|---|---|---|---|
| noticeLongPeriod | Gentle | Your last period lasted {days} days. Bleeding for more than a week is worth mentioning to a doctor. | ✅ States the fact, suggests a doctor. |
| noticeVeryHeavyDays | Gentle | You logged {count} very heavy days this period. Very heavy bleeding is worth mentioning to a doctor. | ✅ |
| noticeManyProducts | **Urgent** | You logged {count} period products in one day. If you are soaking through a product every hour or two, please talk to a doctor. | ✅ Uses a recognised heavy-bleeding sign, not a label. |
| noticeSeverePain | Gentle | You logged severe pain on {count} days this cycle. Pain that gets in the way of daily life is worth talking to a doctor about. | ✅ Doesn't name endometriosis. |
| noticeCyclesShort / Long | Gentle | Two of your last three cycles were shorter/longer than {days} days. Consider mentioning this to a doctor. | ✅ The limit depends on the mode (for example 60 days for PCOS). |
| noticeNoPeriod | Gentle | It has been {days} days since your last period started. If you could be pregnant, a test can tell you; otherwise consider talking to a doctor. | ✅ Doesn't assume the user's situation. |
| noticeMenopauseMilestone | Gentle | It has been {days} days since your last period. Twelve months without a period is how menopause is usually recognised. A doctor can talk it through with you. | ✅ "Usually recognised", not "you are in menopause". |
| noticeBleedingInPregnancy | **Urgent** | You logged bleeding. Bleeding during pregnancy should always be checked: please contact your midwife or doctor. | ✅ Clear action, no cause guessed. |
| noticeBleedingAfterMenopause | **Urgent** | You logged bleeding. Bleeding after menopause should always be checked by a doctor. | ✅ |
| noticeTtcCheckIn | Gentle | You have been trying for about {months} months. Many people talk to a doctor after 12 months of trying, or after 6 months if they are 35 or older. | ✅ No "infertile". Gives common guidance as what "many people" do. |
| pmsPattern | Insight | In {count} of your last {total} cycles, your logs show symptoms in the week before your period that ease after it. | ✅ About the logs, not the person. |
| pmsPmddPattern | Insight | …strong mood symptoms… This pattern can be similar to PMDD. If it affects your daily life, a doctor can help; only a doctor can diagnose PMDD. | ✅ "Can be similar to", with an explicit "only a doctor can diagnose". |
| pmsHowMeasured | Insight | Compares the 7 days before each period with days 4 to 10 of the cycle. | ✅ Explains the method. |
| pregnancyHint | Info | Counted from the start of your last period. The dates from your midwife or doctor come first. | ✅ Defers to clinicians. |
| postpartumHint | Info | Bleeding for several weeks after birth is common. If you soak through a pad in an hour or less, contact a doctor straight away. | ✅ Says "common", not "normal". Gives a clear red flag. |
| homeLateBody | Gentle | Cycles naturally vary. If you're concerned, or this keeps happening, consider talking to a doctor. This is not a diagnosis. | ✅ |

The card titles are "Worth knowing" (gentle) and "Please check this" (urgent).

## Other wording choices

- **Products:** "Period products", "Pads", "Tampons", "Cup", "Disc", "Period underwear", "Liners". None of them say "feminine" or "sanitary".
- **Symptoms:**
  - Excess hair growth and hair thinning are described plainly ("Extra hair growth", not "hirsutism").
  - "Pain during sex" is listed with the other pain symptoms, without euphemism.
- **Modes:** called "Mode" in settings, with the goals "Track my cycle", "Trying to conceive", "Pregnant", "Postpartum", "Perimenopause" and "Menopause". Conditions are listed by name only. Choosing one changes thresholds and copy; it never tells the user they have it.
- **Colour is never the only signal:** urgent notices use the error colour **and** the "Please check this" title **and** a different icon.

## Result

**Pass.** No gendered or judging words were found. Every alert describes what was logged, suggests a sensible next step and shows "This is not a diagnosis."
