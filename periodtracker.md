You are a senior Flutter engineer, ML engineer, cloud security engineer, and product designer. Help me build Tithi, a privacy-first, AI-assisted period and cycle tracking app for Android, ready for Google Play release.

App name: Tithi
Package ID: com.tithi.periodtracker
Store title: "Tithi: Period & Cycle Tracker"
1. PRODUCT VISION

A calm, modern, trustworthy tracker for women and anyone who menstruates. It tracks the whole picture (cycle, symptoms, mood, sleep, health conditions), learns from the user's own data for personal predictions and insights, and keeps all data on the device by default.

Visual theme: moon phases represent cycle phases ("Tithi" means lunar day). Calm dusk palette (deep indigo, soft lavender, warm cream, muted rose accents), crescent-based logo, selectable color themes. Avoid stereotypical all-pink design.

2. TECH STACK

App

Flutter (Dart, null-safe), Material 3, Android first (iOS-ready code)
Riverpod (state), go_router (navigation)
Drift + SQLCipher encrypted database. Keys in Android Keystore (flutter_secure_storage)
Offline-first, no account required
flutter_local_notifications, local_auth (biometrics), pdf + printing, home_widget
Testing: flutter_test, integration_test, mocktail. CI: GitHub Actions (analyze, test, build)

ML

TensorFlow Lite for on-device inference
Python (scikit-learn / TensorFlow) for offline training on synthetic data only

Optional cloud (Part B only): serverless, Firebase by default

Anonymous Auth, Cloud Firestore, Cloud Functions 2nd gen (TypeScript), Cloud Storage, App Check (Play Integrity), Secret Manager, Remote Config, Firebase Hosting, Emulator Suite
Client crypto: Argon2id key derivation + AES-256-GCM or XChaCha20-Poly1305 via a vetted library. Never write custom crypto
Google Analytics and advertising ID disabled
3. COMPLETE FEATURE LIST

3.1 Core tracking

Period start/end, flow intensity, spotting
Cycle prediction that learns from history, shown as a date range
Symptoms: cramps, headaches, bloating, acne, breast tenderness, nausea, plus custom symptoms
Mood, energy, sleep, stress, libido
Discharge / cervical mucus, basal body temperature, ovulation test results
Medications, supplements, and birth-control reminders (pill, patch, ring, injection)
Free-text notes

3.2 Smart and standout features

Phase-based insights: daily tips for the current phase (workouts, food, focus, social energy)
Pattern detection: e.g. "Your headaches start 2 days before your period"
PMS / PMDD tracker: severity scoring and a printable report
Condition modes: PCOS, endometriosis, fibroids, perimenopause, menopause, each with its own symptoms, tips, and irregularity thresholds
Life-stage modes: track, trying to conceive, pregnancy, postpartum, perimenopause
Irregularity alerts: missed periods, very heavy flow, unusually short or long cycles, with a "talk to a doctor" nudge (never a diagnosis)
Pain map: tap a body diagram to log where it hurts
Product and flow tracking: pad/tampon/cup counts and a change reminder
Mood and energy forecast: predicted good and low days
Cycle-synced planner: schedule workouts, meetings, and events around phases
Doctor report export: clean PDF of cycle history, symptoms, PMS/PMDD, and irregularities
Wearable sync (optional): temperature, heart rate variability, sleep via Health Connect
Partner sharing (optional): limited, user-controlled, encrypted
AI assistant (optional, opt-in): answers questions like "why is my cycle late?" using the user's own summarized data

3.3 Trust and privacy

All data on-device and encrypted. Anonymous mode, no email or account
PIN / biometric lock, discreet app icon, discreet notification text
One-tap delete all data. No ads, no trackers, no data selling

3.4 Engagement and quality of life

Gentle, customizable reminders: period start, ovulation, pill time, product change
Home screen widget showing cycle day and phase
Dark mode, localization-ready (English plus one more language for testing)
Large text, TalkBack/screen reader support, high contrast
Inclusive language (irregular cycles, non-binary users)

3.5 Later / roadmap only (plan, do not build now)

Anonymous community groups with moderation (needs backend)
Expert-written article library
Premium tier (advanced insights, extra reports, themes). Basic logging always stays free
iOS release
4. AI / ML SPECIFICATION

Build ML in layers. Each layer must beat or match the simple baseline, or the app falls back to the baseline.

Layer	Purpose	Approach
A. Baseline predictor	Next period and fertile window as a date range	Weighted moving average of recent cycles + variability-based window
B. Personalized predictor	Better accuracy for irregular cycles	Small on-device model (gradient boosting or tiny neural net via TFLite) using cycle history, symptoms, sleep, BBT/HRV when available
C. Anomaly detection	Flag unusual cycles or flow for a doctor visit	Statistical thresholds (z-score / IQR) first, optional isolation forest later
D. Pattern / correlation engine	"Symptom X tends to occur N days before the period"	Lagged correlation and conditional frequency on the user's logs, with minimum-data rules and confidence labels
E. Mood / energy forecast	Predict good and low days	Phase-aware regression on past mood/energy logs
F. Assistant (opt-in)	Natural-language answers about the user's own data	On-device templates and rules by default. Optional LLM (e.g. Claude API) through a serverless proxy in Part B, with explicit consent and a minimal de-identified payload

ML rules

Cold start: with fewer than 3 cycles, use baseline only and say so in the UI
Show uncertainty: ranges and confidence (Low / Medium / High), never a single certain date
Explainability: every insight shows why ("Based on your last 6 cycles")
No medical claims: informational only, never a diagnosis, never a contraceptive method
Privacy: training and inference on-device. Nothing leaves the device unless the user opts in
Fairness: test on irregular, PCOS-like, perimenopausal, and short/long cycle profiles, not only 28-day averages
Evaluation: report Mean Absolute Error (days) for period-start prediction against baseline. Target: personalized model is no worse than baseline overall and better on irregular profiles
Safe fallback: if the model is missing, errors, or has low confidence, silently use the baseline
5. PLAY STORE COMPLIANCE REQUIREMENTS
Target the latest required Android API level
Request only necessary permissions (notifications, biometrics, optional Health Connect). No location, no contacts
Public privacy policy URL plus an in-app privacy screen
Accurate Data Safety form and Health apps declaration
In-app medical disclaimer: informational only, not a diagnosis or contraceptive method
In-app data deletion (and account deletion plus a public web deletion URL if cloud accounts exist)
Signed AAB, versioning, closed-testing checklist (new personal developer accounts need about 12 testers for 14 days, so verify current rules)
No medical, diagnostic, or contraceptive claims in the listing
6. DESIGN GUIDELINES
Log a day in under 10 seconds: big tap targets, no long forms
Short, skippable onboarding: last period date, average cycle length, goal
Material 3, dark mode, smooth animations, clear empty states, moon-phase iconography
7. WORKING RULES (every phase)
Give complete, working code, never placeholders or "TODO"
Show the folder structure and every file path
Give exact commands to run, build, and test
End every phase with the Quality Gate filled in with real results (test output, analyzer output, measurements)
Flag any decision I must make before continuing
Stop after each phase and wait for me to say next
Never hide a failure. If a check fails, say so and fix it before continuing
PART A: LAUNCH VERSION (offline app with on-device AI)
PHASE 0: Planning and decisions

Deliver: architecture overview (text diagram), feature-first folder structure, data model plan, color palette and typography for the Tithi moon theme, risk list.
Quality Gate:

[ ] I approved the architecture and design direction
[ ] Open questions resolved
PHASE 1: Project setup, data layer, CI

Deliver: Flutter project, encrypted Drift database, models (Cycle, DayLog, Symptom, Medication, Settings), repositories, Riverpod providers, lint rules, GitHub Actions workflow.
Quality Gate:

[ ] flutter analyze shows 0 issues
[ ] flutter test passes (repository CRUD and migration tests)
[ ] App launches on an emulator
[ ] Database file confirmed encrypted (not readable as plain SQLite)
PHASE 2: Cycle engine (baseline predictor)

Deliver: cycle logic, baseline predictor with date ranges and confidence, fertile window, irregularity handling, edge cases (first-time user, skipped logs, very long cycles, pregnancy/postpartum pause).
Quality Gate:

[ ] 30+ unit tests pass, including irregular, PCOS-like, and short/long cycle fixtures
[ ] Predictions are deterministic and under 50 ms
[ ] Engine test coverage is 90% or higher
[ ] Output always includes a range and a confidence level
PHASE 3: Core UI

Deliver: skippable onboarding, home (cycle day, phase, phase tip, moon-phase visual), color-coded calendar, daily log (under 10 seconds), pain map, dark mode.
Quality Gate:

[ ] Widget tests for each screen pass
[ ] Integration test: onboarding, log a day, see it on the calendar
[ ] Daily log takes 10 seconds or less (tap count documented)
[ ] Works at 360 dp width and at 200% font scale with no overflow
[ ] Profile mode shows smooth 60 fps on a mid-range emulator
PHASE 4: Extended tracking, conditions, life stages

Deliver: all symptoms (with custom), mood/energy/sleep/stress/libido, discharge, BBT, ovulation tests, medications and birth-control reminders data, product tracking, PMS/PMDD scoring, condition modes (PCOS, endometriosis, fibroids, perimenopause, menopause), life-stage modes (TTC, pregnancy, postpartum).
Quality Gate:

[ ] Unit tests for PMS/PMDD scoring and per-mode thresholds
[ ] Switching modes never loses or corrupts data (migration and integration tests)
[ ] Copy review done: inclusive and non-diagnostic
PHASE 5: Insights, reminders, widget, planner

Deliver: rule-based pattern detection, irregularity alerts, notifications (period, ovulation, pill, product change) with discreet text, home screen widget, cycle-synced planner.
Quality Gate:

[ ] Notifications still fire after reboot, timezone change, and battery optimization (steps documented)
[ ] Pattern detection enforces minimum data and shows confidence
[ ] Widget updates correctly and respects discreet mode
[ ] Every alert includes "not a diagnosis" wording
PHASE 6: On-device AI / ML

Deliver (in this order):

Python scripts with a synthetic cycle data generator (regular, irregular, PCOS-like, perimenopausal)
Layer B personalized predictor exported to TFLite, integrated with safe fallback
Layer C anomaly detection
Layer D advanced correlation engine
Layer E mood/energy forecast
Layer F assistant using on-device templates and rules
Evaluation report: MAE against baseline for each cycle profile

Quality Gate:

[ ] Personalized MAE is no worse than baseline overall and better on irregular profiles (numbers shown)
[ ] Fallback to baseline works when the model is missing, errors, or has low confidence (tested)
[ ] Inference is under 100 ms and the model file is under 2 MB
[ ] Network inspection shows no data leaves the device
[ ] Every AI insight shows a "why" and a confidence level
[ ] Bias check: results reported separately for each cycle profile
PHASE 7: Reports and local backup

Deliver: doctor report PDF, encrypted backup/restore file, CSV export, optional local partner share (user-selected fields, encrypted export or QR).
Quality Gate:

[ ] Backup, wipe, restore round-trip gives identical data (automated test)
[ ] Wrong password or corrupted backup fails safely with a clear message
[ ] PDF renders correctly on long histories
[ ] Partner share contains only the fields the user selected
PHASE 8: Wearables (optional)

Deliver: Health Connect integration for temperature, HRV, and sleep, with permission handling, feeding data into Layer B.
Quality Gate:

[ ] App works fully when permission is denied or Health Connect is missing
[ ] Imported data is deduplicated and labeled by source
[ ] Permission rationale screen and Health Connect declaration notes ready
PHASE 9: Security, privacy, accessibility, localization

Deliver: PIN and biometric lock, auto-lock, hidden app preview in recents, discreet icon option, delete-all-data, privacy screen, medical disclaimer, TalkBack labels, contrast fixes, localization setup.
Quality Gate:

[ ] Lock cannot be bypassed via back button, task switcher, or notification
[ ] Delete-all-data removes the database, keys, backups, and cached files (verified)
[ ] TalkBack walkthrough of main flows works
[ ] Text contrast is at least 4.5:1 everywhere
[ ] Second language displays with no clipped text
PHASE 10: QA hardening and performance

Deliver: full test run, edge-case sweep, performance profiling, app size reduction, low-end device guidance, error handling and logging (no personal data in logs).
Quality Gate:

[ ] flutter analyze: 0 issues. All tests pass. Coverage report shown
[ ] Cold start under 2 s on a mid-range device or emulator
[ ] Release AAB size reported, with reduction steps applied
[ ] Manual test matrix done (Android 8 to latest, small/large screens, dark mode, offline)
[ ] Crash-free in a 30-minute monkey test
PHASE 11: Release preparation

Deliver: app icon (adaptive and monochrome), splash screen, keystore and signing steps, versioning, R8/ProGuard config, signed AAB, target API check.
Quality Gate:

[ ] Signed release AAB builds and is smoke-tested on a device
[ ] Target API level meets the current Play requirement
[ ] Permission list contains only what is necessary
[ ] Keystore backup instructions given to me
PHASE 12: Play Store assets and launch

Deliver: privacy policy (ready to host), Data Safety answers, Health apps declaration guidance, content rating answers, store listing (title, short description, full description, keywords), 5 to 8 screenshot plan with captions, feature graphic brief, closed-testing checklist (about 12 testers for 14 days), staged rollout plan, post-launch monitoring and review-reply templates.
Quality Gate:

[ ] Data Safety answers match the app's real behavior (cross-checked)
[ ] Listing makes no medical, contraceptive, or diagnostic claims
[ ] Privacy policy URL works and covers data, deletion, and retention
[ ] Final pre-submission checklist all green

Milestone: Tithi v1.0 can be submitted to Google Play after Phase 12.

PART B: OPTIONAL SERVERLESS CLOUD LAYER (v1.1 and later)

Principles (non-negotiable)

Local-first: the app must still work 100% offline with no account. Every cloud feature is opt-in and off by default
Zero-knowledge: data is encrypted on the device before upload. The server stores ciphertext only
Minimal data: no email, phone number, location, advertising ID, or third-party analytics
Serverless only: no servers to manage, pay-per-use, hard budget limits
Safe degradation: if the backend is down, the app keeps working and syncs later
Kill switch: a Remote Config flag disables all cloud features instantly

Cloud features

Encrypted sync and backup: passphrase-derived key (Argon2id) plus one-time recovery key, per-record encryption, offline queue, conflict handling with tombstones, restore on a new device. The UI must clearly warn that data is unrecoverable if the passphrase and recovery key are both lost
AI assistant proxy: Cloud Function calls the LLM, API key in Secret Manager, App Check, rate limits, schema validation, injection-safe system prompt, safety filter (no diagnosis, redirect red-flag symptoms to a doctor), no content logging, consent screen showing exactly what is sent
Partner and doctor sharing: encrypted snapshot with expiry, key only in link fragment or QR, revoke anytime, cleanup Function
Content and model delivery: static articles and tips via Hosting/Remote Config. Signed TFLite model updates verified on the device with bundled-model fallback
Account and data deletion: in-app button plus public web page, both wiping all cloud data
PHASE C1: Cloud architecture and threat model

Deliver: architecture, data flows, "what the server can and cannot see" for each feature, threat model, key management design, Firestore data model, cost estimate for 1k / 10k / 100k users.
Quality Gate:

[ ] I approved the threat model and cloud region
PHASE C2: Firebase setup, rules, anonymous auth

Deliver: project and Emulator Suite config, dev/prod separation, analytics and ad ID disabled, anonymous auth, App Check, deny-by-default Firestore and Storage rules, CI.
Quality Gate:

[ ] Rules tests prove a user cannot access another user's data, unauthenticated access is denied, and oversize writes are rejected
[ ] Built APK contains no analytics SDK or advertising ID (verified)
[ ] CI runs lint and tests on every push
PHASE C3: Client-side encryption and encrypted sync

Deliver: key derivation, recovery key flow, versioned encryption envelope, sync engine, restore flow.
Quality Gate:

[ ] Encrypt then decrypt round-trip passes. Wrong key and tampered ciphertext are rejected. Known-answer test vectors pass
[ ] Data in the Firestore emulator is unreadable ciphertext
[ ] Two devices editing offline converge with no data loss
[ ] Airplane-mode and interrupted-sync tests pass
[ ] Sync failure never blocks or corrupts local data
PHASE C4: Sharing

Deliver: share creation, expiring links, key-in-fragment/QR, revoke, cleanup Function.
Quality Gate:

[ ] Server data is unreadable without the fragment key
[ ] Expired and revoked shares return nothing
[ ] Shared fields match exactly what the user selected
PHASE C5: AI assistant proxy

Deliver: Function, consent screen, client integration with offline fallback to on-device answers.
Quality Gate:

[ ] Payload inspection shows only the de-identified summary
[ ] Rate-limit and oversize-payload tests pass
[ ] At least 15 prompt-injection tests cannot leak the system prompt or produce a diagnosis
[ ] Red-flag inputs (e.g. very heavy bleeding, pain with fainting) produce a "seek medical care" response
[ ] Logs contain no message content (verified)
[ ] Feature is off by default and the kill switch works
PHASE C6: Content, model delivery, and account deletion

Deliver: article hosting, Remote Config tips, signed model download with verification, in-app and web deletion, scheduled cleanup of expired data.
Quality Gate:

[ ] Tampered model is rejected and the bundled model is used
[ ] Content loads offline from cache, with no user identifiers in requests
[ ] After deletion, Firestore, Storage, and Auth hold nothing for that user (automated check)
[ ] Web deletion page works without the app installed
PHASE C7: Hardening and compliance update

Deliver: budget alerts, quotas, max instances, load test, secret and dependency scans, abuse tests, updated privacy policy, updated Data Safety answers, updated Health apps declaration, deletion URL, staged rollout of cloud features (flag-controlled).
Quality Gate:

[ ] Load test shows acceptable latency and cost. Budget alert and kill switch tested
[ ] npm audit and secret scan are clean
[ ] Spam, replay, oversized-request, and stolen-token tests are blocked
[ ] Data Safety answers cross-checked against real network traffic
[ ] Privacy policy lists every processor and retention period
[ ] Release build tested with cloud features on and off
8. START NOW

Begin with Phase 0. List any decisions you need from me, then stop and wait for next.