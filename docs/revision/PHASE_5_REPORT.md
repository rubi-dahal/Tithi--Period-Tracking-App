# Revision, Phase 5: share with a partner

Item 5 of [REVISION_BRIEF.md](REVISION_BRIEF.md). Per the answer to question 2 in [PHASE_1_AUDIT_PLAN.md](PHASE_1_AUDIT_PLAN.md), this improves the existing screen (Settings → Your data → Share with a partner) rather than adding a new one. The QR code stays.

## 1. What changed

- **Nothing is picked by default.**
  - Before, "next period" and "cycle phase" were pre-ticked; now every box starts empty.
  - The name and the support line are off too.
  - With nothing picked there is no preview, QR code or share button, just "Pick at least one thing to share." A name or a support line on its own isn't a message.
- **Summary card**, which replaces the plain-text preview:
  - a heading, one line per picked field, and the support line set apart in a tinted box;
  - drawn with the theme's colours, so it follows light and dark mode.
- **Share as an image:** the card is drawn as a PNG at 3× (`RepaintBoundary`) and sent through the Android share sheet. "Send as a message" (text) and the QR code still work. All three carry the same words.
  - The file is `tithi-update.png`, or `update.png` with neutral wording.
  - `share_plus` writes it to the app's own cache; nothing goes to shared storage and no permission is asked for.
- **Neutral wording:** a switch that starts **on when discreet mode is on**.
  - It leaves out every word that gives the topic away:
    - "A quick update" instead of "From Tithi";
    - "Next rest days likely…";
    - "Today: a rest day (day 3)";
    - "This week: rest days / energy building / high-energy days / winding down";
    - symptoms become "Today: not feeling 100%" or "nothing to flag".
  - **The fertile window isn't offered** with neutral wording. Its line always carries "This is not a method of contraception", which would give the topic away, and dropping that caveat would be unsafe. The box is greyed out and says why. The domain drops the field too, so it can never slip through.
- **Include my name:** off by default.
  - Shows "Adds "Asha" to the message".
  - If no name is saved, it is disabled with "Add your name in Settings to use this."
  - The name appears only in the heading ("From Asha, via Tithi" or "A quick update from Asha"). It is never read into the share unless chosen.
- **"How to support" line:** off by default. When on, it adds: "How to support: ask what would help today, and listen. Small things count, like a warm drink, a quiet evening or taking a chore off the list."
  - It's general: it doesn't depend on the data, so it can't reveal a field that wasn't picked.
  - It's gender-neutral, with no stereotypes and no diagnosis.

### Code
| | Files |
|---|---|
| Changed | `lib/features/data_export/domain/partner_share.dart`: `neutral`, `supportLine` and `name` on `PartnerShare`; `notInNeutralWording`; a blank name counts as none<br>`lib/features/data_export/presentation/partner_share_screen.dart`: `partnerLines`, `neutralPhase`, `PartnerCard`, `capturePng`, the three switches, empty defaults, Share as an image<br>ARB: 27 new strings (English and Nepali); `partnerIntro` updated in both |
| Tests | **New:** `test/features/data_export/partner_share_screen_test.dart` (7)<br>**Extended:** `partner_share_test.dart` (6 → 15)<br>**Moved:** the old partner group out of `data_screens_test.dart`<br>**Layout:** `layout_test.dart` adds "partner share with every field, the name and support" (4 variants) |
| Schema | None. |

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Nothing is selected by default, and the card contains only the picked fields | ✅ **Pass** | `partner_share_screen_test` "nothing is picked by default": all six boxes and three switches are off, with no card, QR or buttons; a name or support line alone is still nothing.<br>"the card shows only the picked lines": exactly heading + 2 lines, then + the fertile line.<br>`partner_share_test` checks all **64 combinations** of fields in both wordings: one line per picked field, and unpicked values are never read into the share. |
| 2 | Discreet wording works; the name is excluded unless chosen | ✅ **Pass** | **Neutral:** all 64 combinations × with and without a name contain none of period, menstrua(l), fertile, ovulat(ion), contracept(ion), cycle, symptom names or "Tithi". The full neutral message is checked line by line. Each phase has its own neutral label. Discreet mode turns it on, the fertile box is disabled, the image file name is neutral, and turning it off restores everything.<br>**Name:** not in the message unless passed; heading only; blank ignored; switch disabled with no saved name; appears only after turning it on (widget test). |
| 3 | The share sheet opens, and the card renders in light and dark | ✅ **Pass** (share sheet on the phone: ⏳ **pending phone test**) | Widget test: "Send as a message" shares exactly the card's text. "Share as an image" shares a real PNG (checked by its signature) at 3× the card's width.<br>"the card in light and dark": it renders on both app themes with no errors, on each theme's `surfaceContainerLow`, lighter in light mode.<br>The system share sheet itself needs the phone (`PHONE_TEST_GUIDE` 5d). |
| 4 | No network calls | ✅ **Pass** | `no_network_test.dart` (unchanged) passes. Sharing uses only Android's share sheet; the QR code is drawn on the device. |
| – | Copy review | ✅ **Pass** | [COPY_REVIEW.md](../COPY_REVIEW.md#revision-phase-5-strings-partner-share). A test checks the support line contains no stereotyped or diagnostic words. |
| – | Layout | ✅ **Pass** | English and Nepali, 100% and 200% text, 360 dp. Every field, a long name and the support line in both wordings: no overflow, no clipped text. |
| – | `flutter analyze` / `flutter test` | ✅ **Pass** | **No issues found.** **923 passed, 0 failed** (906 before, plus 17). |

### Decision to check
- **The fertile window is not offered with neutral wording** (explained above). If you'd rather offer it with the caveat reworded, say so; the safety line would need a neutral form that still clearly says "not contraception".

## 3. Commands
```sh
flutter gen-l10n
flutter analyze
flutter test
```
