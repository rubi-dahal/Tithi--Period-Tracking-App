# Copy review: inclusive and non-diagnostic

**Date:** 2026-12-16 · **Scope:** every string in `lib/l10n/app_en.arb` (653 strings) · **Reviewed for:** Phase 4, 5, 6 and 7 Quality Gates

## Rules the copy follows

1. **No gendered words.** The app is for anyone who has periods. We say "you", "people", "your body". We never say woman, women, she, her, girl, lady, female, feminine, mother or wife.
2. **No judgement words.** We never call a period or a cycle "normal" or "abnormal". We avoid "sanitary" and "hygiene" for products, which suggest periods are unclean.
3. **No diagnosis.** The app describes what the user logged and suggests a doctor when it is worth one. It never says "you have X". Every alert card ends with "This is not a diagnosis."
4. **Facts, not alarm.** Notices start with what was logged ("You logged…", "It has been N days…"), then say what to do. Only real red flags use the urgent style.
5. **Not contraception.** Anything about fertility says the app is not a method of contraception.

## How it was checked

- **Word scan** over the whole ARB file (case-insensitive, whole words):
  `wom[ae]n|she|her|hers|girls?|lad(y|ies)|female|feminine|mother|mum|mom|wife|sanitary|hygiene|abnormal|normal|diagnos(e|is|ed)|you have|disorder|infertil*`
  - **Result (Phase 4, 318 strings):** 6 matches. All 6 are disclaimers ("not a diagnosis", "does not diagnose", "only a doctor can diagnose PMDD") plus "You have been trying…" in the TTC check-in, which describes the user's own goal. **No gendered or judging words.**
  - **Result (Phase 5, 416 strings):** 9 matches. The same 6, plus "You have a reminder." (the discreet notification) and the two "you have {have} so far" lines on the Insights "needs more data" rows. **No gendered or judging words.**
  - **Result (Phase 6, 496 strings):** 15 matches. The 9 above, plus 4 "you have / once you have N" data counts, Ask Tithi's "It cannot diagnose anything" and its disclaimer "Tithi is not a doctor, and this is not a diagnosis." **No gendered or judging words.**
  - **Result (Phase 7, 653 strings):** 18 matches. The 15 above, plus three report disclaimers: "Tithi does not diagnose any condition.", "Only a clinician can diagnose PMDD." and "It is not a diagnosis." **No gendered or judging words.**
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

## Phase 5 strings

### Alerts and insights

| Key | Where | Text | Verdict |
|---|---|---|---|
| noticeCyclesVary | Today notice card | Your recent cycles varied by {days} days. Cycles that vary this much are worth mentioning to a doctor. | ✅ It sits on `_NoticeCard`, so "This is not a diagnosis." is always shown under it. One outlier cycle is ignored before measuring, so a single late period does not trigger it. Off for PCOS and perimenopause, where wide variation is expected. |
| insightsCyclesVary | Insights, cycle card | Your cycle lengths vary by {days} days. Some variation is common; cycles that often vary by more than 7 to 9 days are worth mentioning to a doctor. | ✅ Says "common". "This is not a diagnosis." is rendered directly under it, and `insights_screen_test.dart` asserts that. |
| insightsSymptomInPhase | Insights | {symptom}: mostly in the {phase} ({count} of {total} cycles) | ✅ Describes the logs and shows the count it is based on. |
| insightsHowMeasured | Insights footer | How this works: the phases of past cycles are estimated from your logged period starts… Only finished cycles are used. | ✅ Explains the method. It is followed by "This is not a diagnosis." |
| insightsNeedsCycles / insightsNeedsDays | Insights | Needs {need} finished cycles; you have {have} so far. Keep logging your periods. | ✅ States the minimum honestly instead of guessing from too little data. |

Every insight card shows a confidence chip (low, medium, high) and a "Based on…" line.

### Notifications

| Key | Text | Verdict |
|---|---|---|
| notifPeriodTitle / Body | Period coming up · Your period may start in about {days} days. | ✅ "May" and "about", not a promise. |
| notifFertileTitle / Body | Fertile window · Your estimated fertile window starts in {days} days. It is an estimate, not a method of contraception. | ✅ Includes the contraception disclaimer. `reminder_planner_test.dart` asserts it. |
| notifMedicationTitle / Body | Time for {name} · Open Tithi to mark it taken. | ✅ Neutral. |
| notifProductTitle / Body | Time to check your period product · It has been about {hours} hours. Changing regularly helps prevent irritation and infection. | ✅ Practical, not alarming. Doesn't say "hygiene". |
| notifDiscreetTitle / Body | Tithi · You have a reminder. | ✅ With **discreet mode** on, every notification uses only this text, so nothing about periods, fertility or medication names appears on the lock screen. Notifications are also posted with lock-screen visibility "private". |

### Widget and planner

- **Widget:** "Cycle day {day}", "{phase} · period in about {days} days", "Period · day {day}", "Period expected". In discreet mode it shows only "Day {day}" and "Tithi".
- **Planner reasons (planWhy\*):** "often", "many people" and "based on your own energy logs". These are suggestions, not rules. The planner never hides a day or stops the user picking one.
- **Phase names** already end in "phase" ("Follicular phase"), so no string adds the word again. An earlier draft said "Follicular phase phase"; it was fixed and the widget and planner tests check the exact text.

## Phase 6 strings (on-device AI)

### Every AI insight shows a "why" and a confidence level

| Card / answer | Why (shown) | Confidence (shown) |
|---|---|---|
| Next period (Today) | "Personal estimate from your last N cycles." plus "It also uses the ovulation sign you logged this cycle.", or the standard "Based on your last N cycles." | Confidence chip |
| How your next period is predicted | Which estimate is used and why: personal; "the personal model starts once you have 3 cycles"; "your recent cycles vary too much for the personal model to be sure"; or the standard weighted average. Also the user's own luteal length when it was used. | Chip and "Based on N cycles" |
| Unusual for you | "Your last cycle was 45 days. Yours are usually 28 to 29 days." It compares the cycle with the user's own range and says how many cycles that range comes from. | Chip, "Based on N cycles" |
| When symptoms start | "(4 of 5 cycles)" on every line | Per line and for the card |
| Links in your logs | "Strong / Moderate link · N days" | Chip, "Based on N logged days" |
| Mood and energy forecast | "Checked on your past cycles: N% closer than just using your average." | Chip, "Based on N logged days" |
| Ask Tithi | Each answer repeats the why lines above; the next-period answer states its confidence | In the answer text |

### Wording checks

- **Unusual for you:** it starts from the fact, then "One unusual cycle is often nothing to worry about. If it keeps happening, or you feel unwell, consider talking to a doctor.", then "This is not a diagnosis." It says "unusual for you", never "abnormal".
- **Links:** "tends to", always followed by "A link is not proof that one causes the other."
- **Forecast:** "likely better than usual" and "may be lower than usual", plus "A forecast, not a promise". No day is called "bad".
- **Ask Tithi:**
  - It is opt-in, and the opt-in text says it "does not use the internet and does not keep your questions. It cannot diagnose anything."
  - Every answer ends with "Tithi is not a doctor, and this is not a diagnosis."
  - Fertility answers add "An estimate only. Not a method of contraception."
- **Safety answers:**
  - Crisis words (for example "end my life", "self-harm") give a supportive message pointing to local emergency services, a crisis line or someone the user trusts. No country-specific number is given, because the app does not know where the user is.
  - Urgent symptoms (soaking a pad hourly, fainting, severe pain, high fever, bleeding in pregnancy) say to contact a doctor now.
  - Both are checked before any other matching, and `assistant_test.dart` asserts that order.

## Phase 7 strings (reports, backup, export, partner share)

156 new strings. Choices made:

- **The doctor report speaks about "the patient"**, in the third person, because a clinician reads it. It says where the numbers come from ("Made by the patient from their own logs in the Tithi app") and ends with "It is not a diagnosis."
- **PMS and PMDD:** the report says "A pattern similar to PMDD … Only a clinician can diagnose PMDD.", never "has PMDD". Unusual changes are "compared with the patient's own history".
- **Cycle flags describe, not judge:** "Short cycle (under 21 days)", "Long cycle (over 35 days)", "Probably a missed log", "Left out of averages by the patient".
- **Backup errors always say what happened and that nothing changed:** "This file isn't a Tithi backup. Nothing was changed."; "Couldn't open the backup: the password is wrong, or the file was changed or damaged. Nothing was changed."; "The backup opened, but its data couldn't be restored. Your data was kept exactly as it was." AES-GCM cannot tell a wrong password from a changed file, so the message names both instead of guessing.
- **Honest warnings:** the backup warns "If you forget this password, nobody can open the backup, not even us."; the CSV screen says "The file is not encrypted: anyone who gets it can read it."; the notes switch says "Notes can be personal. Leave this off unless you want your doctor to read them."
- **Partner share:** the user picks every line; the fertile window line always adds "This is not a method of contraception." The intro says "Nothing is uploaded, and they only see what you pick, as it is today."

## Revision Phase 4 strings (weight)

53 new strings (English and Nepali) and 5 English-only PDF strings. Rules:

- **Neutral numbers only.** Changes are shown as "+0.4 kg" or "−1.2 kg". No "gain" or "loss" labels, no colours for good or bad, no "on track" or "off track".
- **No BMI, no "ideal", "healthy", "overweight" or "underweight"**, and no diet, calorie or exercise advice anywhere. The screen opens with "Just your own numbers over time. No BMI, no targets unless you set one."
- **A goal is optional** and described plainly: "No goal set. A goal is optional.", "2.4 kg to go", "Reached". There's no praise and no pressure, and moving away from it is not called out.
- **Normal changes are explained:** "Weight often goes up a little in the days before a period, mostly from water the body holds. That is common and usually passes once the period starts."
- **A sharp change is mentioned gently, once:** "Your weight has changed by more than 5% in about a month. If that was not expected, it may be worth mentioning to a doctor.", followed by "This is not a diagnosis."
- **The cycle pattern says how sure it is and why:** confidence, "Based on N cycles" and "How this works: …". With too little data it says what is missing instead of guessing.
- **Not told to weigh daily:** "Add one whenever you like; there is no need to weigh every day."
- **Never in notifications or the widget**, whatever the setting.

Checked: none of the new strings contain BMI, ideal, healthy, overweight, obese, diet, calorie, fat or slim, in either language.

## Revision Phase 5 strings (partner share)

27 new strings (English and Nepali); the intro was updated. Choices made:

- **Neutral wording never names the topic.** "A quick update", "Next rest days likely…", "Today: a rest day (day 3)", "This week: rest days / energy building / high-energy days / winding down", "Today: not feeling 100%" or "nothing to flag". A test checks every combination for period, menstrual, fertile, ovulation, contraception, cycle, symptom names and "Tithi".
- **The fertile window is not offered in neutral wording,** because its safety line ("This is not a method of contraception.") cannot be kept without giving the topic away, and must not be dropped. The box says "Not available with neutral wording".
- **"How to support"** is general, gender-neutral and practical: "ask what would help today, and listen. Small things count, like a warm drink, a quiet evening or taking a chore off the list." It has no "moody" or "hormonal", no "she", no diagnosis, and it doesn't depend on the data. A test checks the stereotype and diagnosis words.
- **The name is the user's choice:** "Include my name", off, with "Adds "Asha" to the message"; without a saved name: "Add your name in Settings to use this."
- **Nepali** uses "पार्टनर" as the existing strings do, "आरामका दिन" for rest days, and "कसरी साथ दिने" for "how to support".

## Revision Phase 6 strings (look and logo)

5 new strings (English and Nepali):

- **"Colour"** with the hint "One soft colour in light and deep tones." It describes what the choice does; "theme" would suggest more changes than it makes. The palette names are **Dusty Rose, Plum, Lavender**. Nepali uses "धूमिल गुलाबी" for Dusty Rose and loan words for the other two, as people say them.
- **No colour words in instructions.** With one hue, no string says "the pink days" or similar. The calendar legend names each marker by meaning (period, predicted period, fertile window, today), and the shapes do the rest.
- The lock screen keeps its plain lock icon, not the logo, so a locked phone shows nothing about the app's topic.

## Revision Phase 7 strings (import, late prompt, Today card, haptics)

About 100 new strings (English and Nepali). Choices made:

- **"Is your period here?", not "Your period is late".** The question invites an answer instead of announcing a problem. The body states a fact with "about": "It was expected about 5 days ago." There is no "missed" or "overdue" (a test checks the card), and no count of days in the notification.
- **The answers are everyday words:** "Yes, it started today", "It started earlier", "Not yet", "Remind me tomorrow". The confirmations say what happens next: "Okay. Tithi will ask again in 2 days."
- **The info card is calm and complete:** "Cycles can be late for many reasons", then stress, poor sleep, travel, illness, weight or exercise changes, hormones and pregnancy in one list, with none singled out. It suggests a home pregnancy test only "if you could be pregnant", and a doctor only "if your period is often late or doesn't come". It ends with "This is not a diagnosis." and offers "Ask Tithi about this".
- **When the card appears:** 7 days past the expected date (10 when the prediction is unsure). Before that, only the question. Pregnancy, postpartum, menopause, and a hormonal patch, ring or injection never see it.
- **The notification is off until turned on**, comes at most once a day, and stops once a period is logged. Its words are "Is your period here?" and "Tap to log it, or let Tithi know it hasn't started yet." In discreet mode it uses the same neutral title and body as every other reminder, and it never includes the user's name.
- **Discreet mode on the Today card:** "Has it started?", "About 5 days past the usual date.", "Add a date", "Something to take today" (no medication name), and a general wellbeing tip instead of the phase tip. The info card stays folded behind "Learn more", because it names pregnancy. A test checks the card for "period", "phase" and "pregnan".
- **The planner note uses "may":** "Your period may start around then." and "This may be in your estimated fertile window. It is not a method of contraception." It adds "This is a rough estimate." when confidence is low or the day is beyond the next prediction. It never blocks saving.
- **Import copy promises only what is true:** "The file is read on this phone and never uploaded. Nothing already in Tithi is changed." Each skipped row gets a plain reason ("date not recognised", "overlaps a period already in Tithi, which is kept as it is"). An estimated end date is announced: "…saved with your typical length (5 days). You can change it in the calendar." Undo explains that "Anything you have changed or logged yourself since stays."
- **The ambiguous date question shows, never guesses:** "These dates can be read two ways. Which is right?", with examples "Day first (31/12/2025)" and "Month first (12/31/2025)" and a live reading of the file's first dates.
- **Haptics are "Gentle vibrations"**, with the hint "A light tap when you save a log, add a period or flip a switch."
- **Nepali** keeps "महिनावारी" in the full wording and "के सुरु भयो?" in discreet mode. The info card uses "गर्भ परीक्षण" and "डाक्टरसँग कुरा गर्ने विचार गर्नुहोस्", and ends with "यो रोग निदान होइन।", as the other alerts do.

## Result

**Pass.** No gendered or judging words were found. Every alert describes what was logged, suggests a sensible next step and shows "This is not a diagnosis." Every fertility-related string, including the fertile-window notification, says it is not a method of contraception.
