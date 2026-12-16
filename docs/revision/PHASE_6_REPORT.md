# Revision, Phase 6: monochrome look and the logo

Items 1 and 4 of [REVISION_BRIEF.md](REVISION_BRIEF.md). The logo is **A. Crescent Bloom**, the concept picked in Phase 1.

## 1. What changed

### Design tokens (item 1)
- **One token file:** `lib/core/theme/tithi_tokens.dart` holds every colour role, font, radius (12/16/20/24/28), spacing step, elevation, motion value and the 48 dp touch target.
- **Generated palettes:** the tonal ramps live in `tithi_palettes.g.dart`, made by `tool/gen_tokens.py` from three seed colours in CIELAB. The same script writes the Android colours, the adaptive icon, splash, notification icon, widget backgrounds and layouts, and `assets/brand/tithi_mark.svg`, so the app and Android can't drift apart.
- **Three palettes**, each light and dark: **Dusty Rose** (default), **Plum** and **Lavender**.
  - Each is one hue family. Secondary and tertiary roles are tints of the same hue, and the neutrals are warm.
  - Errors use the palette's deepest tone, always with an icon and words.
- **Picker:** Settings → Appearance → **Colour** (`PalettePicker`). It shows each palette's own tones, marks the chosen one with a check and tells screen readers which is selected.
- **Fonts:** Fraunces for headings, **Nunito** (replacing Inter) for body text and Noto Sans Devanagari for Nepali. All are bundled.
  - Static Nunito Regular and Bold were cut from the variable font with fontTools, because the PDF library draws a variable font at its default weight (200).
- **Components** (`tithi_theme.dart`):
  - cards: 24 dp corners, soft low shadow;
  - sheets and dialogs: 28 dp;
  - buttons: 20 dp; fields: 16 dp;
  - chips, segmented buttons, the navigation bar, snack bars, progress bars and the date picker all take their colours from the scheme;
  - page transitions use the fade-forwards builder.
- **Calendar: shape before colour.**
  - logged period day: filled disc;
  - predicted period day: dashed ring;
  - fertile window: dotted ring on a faint fill;
  - today: solid ring;
  - logged-something: small dot.
  - The legend shows the same shapes.
- **Everything else:** the moon, PDF report, notification accent and QR code all read from tokens. The QR code stays pure black on white so every scanner reads it.
- **Migration v8:** `settings.theme` now holds `dustyRose`/`plum`/`lavender`. Old `dusk`, `highContrast` (and anything unknown) become `dustyRose`. Restoring an older backup applies the same mapping.

### Logo (item 4)
- **Crescent Bloom:** a crescent moon cradling a four-petal flower with a heart-shaped centre. One geometry (`TithiMarkGeometry`) drives:
  - the in-app mark (`TithiMark`: Today's header and the welcome page);
  - the Android vectors;
  - `assets/brand/tithi_mark.svg`;
  - the PNG renders.
- **Android adaptive icon:** background, foreground and a **monochrome** layer for Android 13 themed icons. There are also PNG fallbacks in every density.
- **Splash:** Android 12+ uses the splash-screen API (`values-v31`, `values-night-v31`). Older versions use a layer-list.
- **Notification icon:** `ic_stat_tithi`.
- **Play Store icon:** `docs/brand/play_store_512.png` (512×512). Also in `docs/brand/`: the mark at 512, and 48 and 192 px renders in light and dark.
- **Brand colour:** the launcher icon, splash and notification accent always use Dusty Rose. The **home-screen widget** follows the chosen palette (one layout per palette, picked from the payload's `palette`).
- **Lock screen:** keeps its plain lock icon rather than the logo, for discretion.

### Bug found and fixed
Flutter's template `drawable-v21/launch_background.xml` overrode the generated splash on every supported Android version (minSdk 26). The new splash would never have shown on Android 8–11. It is removed, and a test makes sure only one launch background exists.

### Code
| | Files |
|---|---|
| New | `lib/core/theme/tithi_tokens.dart`, `tithi_palettes.g.dart`<br>`lib/core/widgets/tithi_mark.dart`, `palette_picker.dart`<br>`tool/gen_tokens.py`, `tool/render_brand_test.dart`<br>Android: `values(-night)/tithi_colors.xml`, `values(-night)-v31/styles.xml`, the icon, splash and widget drawables, `layout/tithi_widget_plum.xml` and `tithi_widget_lavender.xml`<br>`assets/brand/tithi_mark.svg`, `docs/brand/*.png`<br>Fonts: `Nunito-Variable.ttf`, `Nunito-Regular.ttf`, `Nunito-Bold.ttf`, `Nunito-OFL.txt` |
| Changed | `tithi_theme.dart` (rewritten)<br>`app.dart` (palette)<br>`calendar_screen.dart` (cell painter, legend)<br>`home_screen.dart` (header mark)<br>`onboarding_screen.dart`<br>`moon_phase.dart`<br>`pdf_report_renderer.dart`<br>`notification_gateway.dart`<br>`partner_share_screen.dart` (QR tokens)<br>`settings_screen.dart` (Colour)<br>`widget_payload.dart` and `TithiWidgetProvider.kt` (palette)<br>`app_settings.dart`, `tables.dart`, `app_database.dart` (v8)<br>`database_dump.dart` (theme mapping)<br>`raw/keep.xml`<br>ARB: 5 new strings |
| Removed | `tithi_colors.dart`, the Inter font, `drawable-v21/launch_background.xml`, the old `widget_moon.xml`, `widget_background.xml` and `values-night/colors.xml` |
| Tests | **New:**<br>`test/core/theme/tokens_test.dart` (contrast in all 6 variants, single hue, phase tones)<br>`test/core/theme/no_hard_coded_colors_test.dart` (colour literals, Android colours and drawables, adaptive icon, widget layouts, launch background)<br>`test/goldens/brand_golden_test.dart` (mark at 48 px light/dark, calendar in all 6 variants, calendar in grayscale)<br>**Extended:**<br>migration v7→8 (5 tests, plus pairs 1→8, 6→8, 7→8)<br>backup restore of retired themes (3)<br>widget payload palette<br>palette picker (Settings)<br>`accessibility_test` loops over every palette in light and dark |
| Schema | v8: `settings.theme` values remapped (see above). |

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | A search confirms no hard-coded colours outside the theme file | ✅ **Pass** | `no_hard_coded_colors_test` scans every `.dart` file in `lib/` outside `lib/core/theme/` for `Color(0x`, `Colors.`, `Color.fromARGB/RGBO`, `PdfColor(` and `PdfColors.`: **0 found**.<br>The Android side is generated: every `@color/` used is defined, and light and dark define the same set. |
| 2 | Contrast 4.5:1 or better for all text in all 6 variants | ✅ **Pass** | `tokens_test`, 3 palettes × light/dark:<br>• every on-colour on its fill (primary, secondary, tertiary, error and their containers, inverse surface, primary-fixed, text on a period day);<br>• body and secondary text on all six surface levels;<br>• primary and error text on the page and cards;<br>• the phase name on Today.<br>All ≥ 4.5:1. Outlines and calendar markers are ≥ 3:1. |
| 3 | Phases distinguishable without hue (grayscale calendar) | ✅ **Pass** | `test/goldens/calendar_grayscale.png`: the calendar passed through a luma-only filter. I checked it by eye: period days are filled discs, predicted days dashed rings, fertile days dotted rings and today a solid ring. The legend uses the same shapes and names. |
| 4 | 200% text and 360 dp: no overflow on any screen | ✅ **Pass** | `layout_test.dart` runs every screen and dialog in English and Nepali, at 100% and 200% text, 360 dp wide: no overflow and no clipped text.<br>One fix: at 200% Nepali the delete dialog's checkbox now sits below the fold inside the dialog's scroll area, so the test scrolls to it as a user would. |
| 5 | Golden or screenshot tests updated for key screens | ✅ **Pass** | `test/goldens/`: the mark at 48 px (light and dark), the calendar in all six variants, and the grayscale calendar. Every other screen is exercised in all palettes by `accessibility_test` and in both languages and text sizes by `layout_test`. |
| 6 | Logo works at 48 px, as adaptive and monochrome icons, on light and dark launchers | ✅ **Pass** (on a real launcher: ⏳ **pending phone test**) | The 48 px renders in light and dark (`docs/brand/icon_48_*.png`, the goldens) are legible: the crescent, four petals and heart centre all read.<br>`ic_launcher.xml` has background, foreground and monochrome layers, and PNG fallbacks exist for mdpi–xxxhdpi (test). The vector paths were checked by rendering them as SVG.<br>Themed icons on a real launcher: `PHONE_TEST_GUIDE` §5e. |
| 7 | 60 fps in profile mode on a mid-range emulator | ⏳ **Pending phone test** | No emulator here (skipped earlier at your request). The calendar's cell painter only repaints when its inputs change, and the dashed and dotted rings are a few arcs each. Smooth scrolling is a step in `PHONE_TEST_GUIDE` §5e. |
| – | Copy review | ✅ **Pass** | [COPY_REVIEW.md](../COPY_REVIEW.md#revision-phase-6-strings-look-and-logo). No string relies on a colour name. |
| – | `flutter analyze` / `flutter test` | ✅ **Pass** | **No issues found.** **978 passed, 0 failed** (923 after Phase 5). |

### Decisions to check
- **Launcher icon, splash and notifications stay Dusty Rose** whatever palette you pick, so the app is recognisable. Only the in-app look and the home-screen widget follow your palette.
- **The lock screen shows a lock, not the logo**, so a locked phone gives nothing away.

## 3. Commands
```sh
python tool/gen_tokens.py                 # palettes, Android resources, SVG
flutter test tool/render_brand_test.dart  # PNG icons and docs/brand renders
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test --update-goldens test/goldens   # only after checking a change by eye
```
