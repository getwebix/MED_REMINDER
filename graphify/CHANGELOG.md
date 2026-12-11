# Graphify changelog (append only)

- 2026-11-12 — Initial graphify created from code review. Baseline: M0–M7 done/mostly done, M8–M12 partial (M11 stub), M13–M14 early, Phase 2/3 UI-only.
- 2026-11-12 — Added HANDOFF.md. M12: `customers/{uid}` rule + 4 tests (30 rules tests green). Corrected: prod firebase options file is gitignored, not missing.
- 2026-11-12 — Ran real Graphify tool (`graphify update .`) → `graphify-out/`; added `.graphifyignore`; HANDOFF §8 documents usage.
- 2026-11-12 — M12 step 2: cancelSubscription now opens Play Store/App Store subscription page instead of writing customers/{uid}.
- 2026-11-12 — M12 step 3: RevenueCat skipped when REVENUECAT_API_KEY missing/placeholder; purchase calls throw SubscriptionUnavailableException; screens show a friendly message.
- 2026-11-12 — M12 step 4: UI-tested all subscription states on Android emulator; fixed hasPremiumAccess for canceled-but-paid subscriptions. M12 ≈ 75% (key + webhook pending).
- 2026-11-12 — Graph rebuilt after M12 steps 1-4 (4,903 nodes / 6,222 edges / 207 communities); README/HANDOFF snapshot refreshed.
- 2026-11-13 — M13 step 1: Remote Config terms/privacy/disclaimer keys, AppGate force-update/maintenance screen, AppInfoService (real version), About shows real version, debug cleartext for emulators, 10 new tests.
- 2026-11-13 — M13 step 1 fully verified on emulator (gate screens, About, Settings trailing version); found Settings 'About'/Allergies label bug.
- 2026-11-13 — M13 step 2: legal re-consent (LegalGate/LegalService/LegalReconsentScreen), signup uses Remote Config versions, shared LegalDocSheet, 12 new tests (33 rules tests). Verified on emulator.
- 2026-11-13 — Fixed Settings Allergies row label; added 10 s timeout to re-consent accept (offline spinner bug). Found: main() hangs on native splash when Firestore is unreachable (pre-existing).
- 2026-11-13 — M13 step 3: language/accessibility prefs synced to users/{uid}.settings (AppPreferences, PreferencesSyncService, dotted-path saves incl. notifications), toggles persisted, Notifications dropdown crash fix. 15 new tests (36 rules). Verified on emulator.
- 2026-11-13 — M13 step 4: remote FAQ (config/faq rule + FaqItem/FaqRepository + Help screen with bundled fallback), example payload docs/config-faq.example.json, 11 new tests (39 rules). Verified on emulator.
- 2026-11-13 — M13 step 5: supportTickets rules + SubmitRequestScreen + mailto email button, real versions in Help/Settings footers, 15 new tests (47 rules). Verified on emulator (validation, send, offline queue, mailto).
- 2026-11-13 — M13 step 6: biometric app lock (local_auth, device-only, cold start + >30 s background), Privacy switch wired, FlutterFragmentActivity + AppCompat LaunchTheme, 28 new tests. Verified on emulator with device PIN. Reverted NormalTheme AppCompat change (dimmed rendering).
- 2026-11-13 — M14 step 1: ExportBuilder (JSON/CSV/file layout) + 25 tests.
- 2026-11-13 — M14 step 2: export data collector (FirestoreValueConverter, ExportDataSource + paged FirestoreExportSource, ExportCollector with per-collection error notes, truncation, nested inventoryEvents) + 11 tests. Real Firestore read verified in step 3.
- 2026-11-14 — M14 step 3: real on-device data export (ExportService + ExportZip + share_plus/archive), Data Export screen rewired, fake email/HIPAA claims removed (5 locales), verified on emulator with real Firestore reads. 4 new tests.
- 2026-11-14 — M14 step 4: account deletion request/cancel (rules validDeletionChange + 8 tests, AccountDeletionPolicy/Service, Account screen sheet + pending card, 16 l10n keys x5). Verified on emulator.
- 2026-11-14 — M14 step 5: client-side account purge (rules accountDeletionDue/canPurgeProfile + 12 tests, AccountDeletionEngine, AccountPurgeService, purge screen, post-auth hook, 6 l10n keys x5). Verified on emulator end-to-end.
- 2026-11-14 — M14 step 6: shared-profile handling (rules validSelfLeave + 10 tests, engine leaves other profiles first, DeletionSummary + sheet summary, subscription note + button, 5 l10n keys x5). Verified on emulator. M14 Spark-feasible scope complete.
- 2026-11-14 — M15 step 1: pure vitals logic (VitalKind/VitalSource, VitalValidator, VitalUnits + document ids, VitalAnalysis trend/daily summary, SymptomValidator) + 53 tests.
- 2026-11-14 — M15 step 2: Firestore write rules for vitals, symptoms and vitalsDaily (canWriteHealth, range/shape/id checks, note-only edits) + 28 rules tests (105 total).
- 2026-11-14 — M15 step 3: VitalReading/SymptomEntry models + VitalSyncPlanner, FirebaseVitalsRepository + FirebaseSymptomRepository, vitals composite index, integration_test run against emulators (7 pass), 22 unit tests.
- 2026-11-14 — M15 step 4: Add Vitals screen saves real readings (VitalInput parser + 16 tests, no pre-filled dummy values, real 'Last' reading, 13 localised error keys x5). Verified on emulator.
- 2026-11-14 — M15 step 5: Vitals List + Chart on real data (VitalsData.fromReadings, chart fromReadings/fromDaily, 365D from vitalsDaily), dummy history removed, 4 l10n keys x5, 14 tests. Verified on emulator; full suite 246 pass / 3 old smoke tests fail.
- 2026-11-14 — M15 step 6: Side Effects list + Add Symptom on real data (symptoms collection, real medication picker from the M5 repository, no demo data), honest privacy footer, 11 l10n keys x5, 8 tests. Verified on emulator.
- 2026-11-14 — M15 step 7: health sync (health pkg; mapper + service + plugin adapter + Vitals List card, Pro gate, Android manifest/minSdk 26, iOS usage string), 26 tests, verified on Android emulator up to the Health Connect permission and read. M15 Spark scope complete.
- 2026-11-14 — M15 final re-test of all 7 steps: unit 280 pass (3 old smoke fail), rules 105/105, integration 7/7, emulator UI pass OK.
- 2026-11-14 — M16 step 1: lib/core/doctors (prescriber/appointment/doctor-note validators + models, ReminderPlanner), 25 unit tests.
- 2026-11-14 — M16 step 2: write rules for prescribers/appointments/doctorNotes + 21 rules tests (125 total green).
- 2026-11-14 — M16 step 3: prescriber/appointment/doctor-note repositories + 9 emulator integration tests; rules deployed to staging.
- 2026-11-14 — M16 step 4: Doctors list / Add / Edit / Delete on Firestore, real linked medications, 22 l10n keys, link-diff helper + tests; verified on emulator.
- 2026-11-14 — M16 step 5: appointments on Firestore (list/add/edit/delete), phone reminders via flutter_local_notifications with sync, dose scheduler no longer cancels appointment reminders, 60 l10n keys, dummy data files removed; verified on emulator.
- 2026-11-14 — M16 step 6: Notes for Doctor on Firestore (add/tick/edit/delete/clear, optional link to next appointment), real open-notes count, note_day helper + tests, edit-dialog crash fixed; verified on emulator.
- 2026-11-14 — M16 step 7: Solo Pro gate for prescribers/appointments/notes (rules read customers/{ownerUid}; reads+deletes stay open), app gate + banner + dialog, 8 rules tests (133), 6 gate tests, free-plan integration test; rules deployed to staging. M16 complete on Spark except real Pro users (needs M12 webhook / Blaze).
- 2026-11-16 — M17 step 1: lib/core/reports (range validator, options, models, adherence calculator), 30 unit tests.
- 2026-11-16 — M17 step 2: report data source (dose mapper with the screen's rules, injected reads, per-section failure handling, read stats), repository wiring, 24 unit tests + 5 emulator integration tests.
- 2026-11-16 — M17 step 3: CSV report builder (single file with sections, BOM, CRLF, CSV-injection guard, labels for translation), csv package added, 24 unit tests.
- 2026-11-16 — M17 step 4: PDF report builder (pdf package, bundled Noto fonts, day strip, charts, tables, multi-page, RTL), shared ReportFormat, 14 tests. Visual check of Hindi/Arabic pending.

- M17 Step 5: Report Builder screen on real data (range, sections, Generate → PDF+CSV built on phone), controller + widget tests; dummy report data removed.

- M17 Step 6: PDF preview (printing) and PDF/CSV share via share sheet with temp-file cleanup; 7 l10n keys; tests.

- M17 Step 7: Free users limited to a 7-day report, longer ranges need Pro (app-side gate, upgrade dialog, lock icons); 3 l10n keys; tests. M17 complete on Spark.

- M18 Step 1: AI consent (aiConsentAt rules, controller, consent screen, gate on Home, Settings switch), 13 l10n keys, jest + unit + widget tests.

- M18 Step 2: privacy-safe AI context (meds, 30-day adherence, allergies; no name/DOB/contact), text scrubber, wiring, chat screen switched to it, old Drift/dummy context removed; unit + integration tests.

- M18 Step 3: AI safety layers (question guard, system-prompt rules, reply checker + disclaimer), 91-prompt risky/normal test set in 6 languages, fixed safe answers in 5 languages, wired into the chat; unit + widget tests.

- M18 Step 4: AI chat storage (users/{uid}/chatThreads + messages) with rules, models, title maker, ChatRepository, index, account purge and data export coverage; jest, unit and emulator integration tests.

- M18 Step 5: openFDA label client (rxcui then ingredient-matched name search, cleaned sections without dosage, citations, 7-day cache), consent line about the FDA lookup; unit tests on a real response fixture + optional live test.

- M18 Step 6: chat + history screens on real data (ChatController, FDA-label answers with sources, safe messages, saved history with delete), AiChatBackend interface (unavailable on Spark), Gemini/.env/flutter_dotenv removed, 33 l10n keys, 38 new tests. M18 Spark part complete.

- M19 Step 1: community data model and rules (random community id, pseudonym profiles, groups, posts, comments, votes with rules-checked counters, bookmarks, blocks, reports, moderator claim), Dart models + validator, account purge covers community; 43 jest + unit tests.
- M19 Step 2: pseudonym community profile (create/edit screen, preset avatars, name suggester, email/phone/link check, gate with loading/offline/retry, Settings > Community entry, 23 l10n keys x5); id saved first, profile second (rules read the id before the write); 21 unit/widget + 4 emulator tests.
- M19 Step 3: groups list + read-only post feed (hidden never shown, 20 per page, newest first, pull-to-refresh, load more, authors cached, deleted authors "[deleted]", loading/empty/offline/retry), composite index hidden+createdAt, `tools/seed_community.js` (groups; demo posts on the emulator only), 6 l10n keys x5 + 5 jest tests (202 total); 28 unit/widget tests.
- M19 Step 4: write posts and comments (compose/edit screen with safety note, post screen with comments oldest-first, `count()` aggregate, edit/delete only on own items with confirm, "post no longer available" handling), dummy `community_data.dart` / `community_screen.dart` removed, 21 l10n keys x5; 71 unit/widget tests + 4 emulator tests against the real rules.
- M19 Step 5: upvotes (vote doc + voteCount +/-1 in one batch, instant update with rollback, conflict handling, own post not votable), save posts (bookmarks) with a "Saved posts" screen (gone/hidden posts shown as unavailable with remove), 9 l10n keys x5; 30 unit/widget tests + 4 emulator tests against the real rules.
- M19 Step 6: report (reason dialog, fixed id so one report per person per item) and block (confirm, private list, hidden from feed/comments/saved, Blocked people screen with unblock), content filter before posting (abuse + e-mail/links refused; self-harm wording and risky medicine advice get a warning with "Post anyway"; abusive names/bios refused), 26 l10n keys x5; 34 new unit/widget tests + 4 emulator tests against the real rules.
- M19 Step 7: moderation. `tools/set_moderator.js` (custom claim `moderator`, emulator `--create`), `tools/cleanup_community.js` (+ `tools/test_cleanup_community.js`) removes comments/votes/reports of deleted posts (dry run by default, `--apply`), moderator screen (reports grouped per post/comment with reasons, hide/show, delete, dismiss; button only for moderators), unused `communityGroupsSoon` key removed, 12 l10n keys x5; 25 unit/widget tests, 6 + 1 emulator tests (real rules, real AccountDeletionEngine). M19 Spark scope complete.
- M20 Step 1: audit of 126 screens written into HANDOFF §16; `AsyncState` (loading / data / empty / failure) + `AsyncController`; `AppErrorText` (localized messages, retry and session decisions); `AppException.fromAny` maps timeouts / dropped connections to network and expired tokens to permission; 8 l10n keys x5; 28 tests.
- M20 Step 2: offline banner. `connectivity_plus` added; `ConnectivityService` (online / offline / unknown, follows changes, a change during the first read wins); `OfflineBannerHost` in `MaterialApp.builder` (thin "Offline: changes will sync when you are back online" bar, "Back online" for 2 s, never blocks or resets the screens, no double status-bar space); 2 l10n keys x5; 19 tests.
- M20 Step 3: startup no longer hangs offline. Reproduced first (signed-in app, wifi/data off, cold start: still on the native splash after 60 s; cause: `registerToken` awaited a Firestore write, which never finishes offline). New `AppStartup` (`lib/core/app_startup.dart`): network tasks (Remote Config fetch, profile restore, RevenueCat) are skipped at once when offline, bounded (4-5 s, in parallel) when online, the FCM token write runs after the first screen, and skipped / slow / failed tasks run again when the network is back (plus up to 3 timed retries). `RemoteConfigService.initialize(fetch: false)`; `resolvePostAuthHome` skips its network checks when offline; 14 tests.
- M20 Step 4: shared `SkeletonBox/SkeletonList`, `ErrorRetryView`, `EmptyStateView`, `AsyncStateView`; `queuedWrite` + `SaveGuard` (a save no longer spins for ever offline: after 3 s it is reported as saved-on-phone); 2 l10n keys x5; pilot on community blocked list and assistant history; 17 tests.
- M20 Step 5: shared loading/error/empty states and `queuedWrite` applied to Home (doses), Meds list + detail + add/edit/archive, Calendar, Profiles, Received invites; no more endless spinners offline, no more raw error text, errors no longer shown as an empty list. Verified on the emulator offline/online. Mock-only screens (invite, permissions) left as they are.
- M20 Step 6: community error states on the shared `ErrorRetryView` (and public writes give up with a clear "no connection" after 10 s), vitals / symptom / doctor / appointment / doctor-note / allergy saves via `queuedWrite` (repos got `newId` + optional `id`), `ErrorRetryView` no longer overflows in small boxes. Verified offline on the emulator (add doctor + medication link, then synced).
- M20 Step 7 (M20 complete): lost session -> Login screen with a notice (`SessionGuard`, intentional sign-outs excluded); access removed from the profile on screen -> own profile + notice (`AccessGuard`); a save refused AFTER it was reported "queued" now tells the user (`QueuedWriteErrors`); home doses follow profile switches that are not in the member bar. 21 tests; verified on the emulator (refused queued write, access removed, disabled user + clock +5 h). Suite 880 pass (+ the known M22 failure).
- Tests: `widget_test.dart` no longer fails (Firebase faked, real splash runs, 3 tests); full suite 883 pass, 0 fail.
- M21 Step 1: security audit of `firestore.rules` (31 match blocks) with an emulator probe (`tools/audit_rules_probe.js`: 161 probes, 14 gaps). Found: profile list and medications / doses list readable by any signed-in user (HIGH), unvalidated dose create / client `missed` / free-form allergies, pharmacies, inventoryEvents (MEDIUM), no rules for `invites`; proven fix for the list rules (0 gaps on 133 read probes). No rule or app change yet.
- M21 Step 2: Firestore rules hardened: profile list only for own profiles, medications / doses list members only (closes the HIGH holes of the audit), dose create / update validation (sweep to `missed` only when overdue, 24 h undo window), bounded client stock writes (the old rules refused the app's own stock decrement), shape rules for allergies / pharmacies / inventory events / settings / devices. 209 new rules tests (413 total, role x collection x get / list matrix), probe 0 gaps, seed `r8` fixed, dead collectionGroup repository removed. Rules not deployed yet.
- M21 Step 3: no personal or health data in logs or crash reports: `SafeLog` (redacts e-mails, numbers, long ids in every release / profile `debugPrint`; reduces errors to kind + code), Crashlytics gets only the safe description (no raw message, no user id, no keys), real leaks removed (e-mail, uid, OCR medicine text, notification payload, sign-up name), analytics / ad-id / IDFV switched off in Android and iOS config, source-scan test that fails on risky log calls; 16 tests.
- M21 Step 4: lock screen and device privacy: reminders no longer name the medicine, dose or doctor on a locked phone (generic text, private visibility, default ON with a Settings switch, 5 languages), the Settings notification values are read with the user id (escalation setting now works), recent-apps screen is blank on Android (FLAG_SECURE in onPause + recents flag) and covered on iOS, Android Auto Backup off (health data does not travel to Google Drive / new phone); 14 tests incl. native-file guards; verified on the emulator (real notification record: PRIVATE + generic text, recents blank).
- M21 Step 5: App Check app side: `AppCheckSetup` chooses Play Integrity / DeviceCheck for production and the debug provider for debug, emulator and staging test builds (never in production), never blocks startup; 8 tests; verified the debug provider on the emulator. Enforcement is NOT on: step-by-step console runbook (Play Integrity, DeviceCheck, debug tokens, rollout and rollback) written in HANDOFF.
- M21 Step 6: secrets scan (clean: tree, 89 commits, local files; Gemini key only in the gitignored `.env`) + guard test; daily limits enforced by the Firestore rules without a server (community posts 20, comments 100, reports 20, support tickets 5 per UTC day, counter written in the same batch as the action), app writes the batches and shows a friendly message, account purge removes the counters; 30 new rules tests (443 total), 15 new Dart tests, 1 emulator integration test; Blaze items (Secret Manager, server rate limits for AI / SMS / invites) written down.
- M21 Step 7: `docs/PRODUCTION_RUNBOOK.md` (pre-launch checklist, Blaze move in order, backups, heartbeat alert, monitoring, data map + HIPAA-style checklist, final-check commands), schema doc updated, CI now runs all rules test files; final retest: analyzer 0 errors, Flutter 935, rules 443, probe 0 gaps, 12 emulator integration files green. M21 complete for everything Spark can do; the Blaze / real-device / console items are in the runbook.
- M22 Step 1: testing audit. Core loop coverage is ~0 % (`DoseEngine`, dose / medication repositories, reminder scheduler, action queue, streaks); whole app 18.6 % of loaded files (13.2 % overall). Ten findings written down for the next steps, the most serious: doses are generated only once for 14 days and never rolled forward (no reminders from day 15), DST breaks the day loop, the notification switches and quiet hours are ignored by the scheduler, a schedule change can reset today's taken doses. No code changed.
- M22: the three open decisions are settled from the PDF (M6 / M8): doses are generated in the PROFILE's time zone (DST: gap -> 03:30, ambiguous -> first occurrence, id from the intended slot), the 14-day window is topped up on app start / resume / edit without overwriting existing doses, and the notification switches follow M8 (quiet hours never block the person's own dose reminders; the Dose Reminders switch must work; quiet hours delay appointment reminders). Finding 4 corrected, finding 5 reclassified, new finding 12 (iOS 64-notification cap).
- M22 Step 2: `DoseEngine` now generates in the PROFILE's time zone (PDF M6: gap -> 03:30, ambiguous -> first occurrence, id from the intended slot), walks calendar days (fixes the DST bug that dropped or doubled a day, proved with the old loop), counts cyclical days exactly; `DoseZone` resolves IANA names (old "PKT" profiles fall back to the phone zone); profiles and device tokens store an IANA zone; 66 unit tests + 3 emulator integration tests (Flutter 1001 pass).
- M22 Step 3: pure `DoseAlarmPlanner` (48 h window, 3 escalations, iOS 64 / Android 200 alarm cap, `doseEnabled` switch now works), `QuietHours` for appointment reminders + hint on Notifications screen (5 languages), one tested `StreakCalculator` (Home shows the real streak, not 12), overdue sweep fixed (queries pending only, new index) + pure rule, `ReminderActionQueue` tests; +59 tests (Flutter 1060 pass).
- M22 Step 4: `topUpDoses` keeps the 14-day dose window filled on app start/resume (was never extended), dose writes never overwrite existing doses and a schedule change regenerates only future doses (a taken dose of today survives); +5 unit tests, +3 emulator tests (Flutter 1065 pass).
- M22 Step 5: widget tests for Paywall (9), Invite Member (6), Add Medication (7) and Home / dose quick-log (7) with small test seams; fixed two layout overflows (Invite Member advanced-permissions button, payment-success pill); Flutter 1094 pass.
- M22 Step 6: emulator integration tests for the caregiver loop (owner adds, caregiver logs / snoozes, owner sees who, viewer and stranger refused), the overdue sweep, and one end-to-end run medicine -> doses -> taken -> streak -> reminder plan (4 tests, all pass).
- M22 Step 7: scheduler emulator test (real OS alarms counted, switch off = 0, alarm fires on time without the medicine name), `docs/REMINDER_DEVICE_MATRIX.md` (emulator results + real-phone checklist), final retest all green (Flutter 1094, rules 443, probe 0 gaps, 16 integration files). M22 complete.
- M23 Step 1: audit of `graphify/` and the generated graph against commit `727ebd7`: all docs are from 2026-11-12 (M12), M13-M22 missing or wrong; list of fixes and of what the graph must say is NOT built written in HANDOFF section 19. No code changed.
- M23 Step 2: rewrote graphify README, modules-progress, feature-map, firebase-map, architecture and progress.json to the real state at commit `727ebd7` (M0-M22 done for Spark, server parts listed as not built); fixed HANDOFF sections 2-6 and 8. Docs only.
- M23 Step 3: rebuilt the code graph with `python -m graphify update .` from commit `727ebd7`: 455 files, 8,605 nodes, 11,447 edges, 388 communities (was 4,949 nodes at `211a0ffc`); M13-M22 classes verified present. HANDOFF section 8 numbers updated.
- M23 Step 4: re-counted every number in the docs against the code (fixed `lib/features` 167 -> 127, repositories 33 -> 32), checked index claims, links and the PDF M23 checklist; M23 marked done. Docs + graph rebuilt, no app code changed.
- Reminder permissions from inside the app: guided card + sheet for notifications, exact alarms, battery and vendor autostart (Android 12-16, iOS prompt), native channel, 17 strings x 5; one past alarm no longer aborts the reschedule; new email accounts run the first-time setup. Flutter 1110 pass.
- Scan label: Add Medication now opens the in-app camera scanner (`ScanLabelScreen`) instead of the phone's stock camera; its result pre-fills the M5 add-medication form. Not yet tried on a device.
- Home optimisation step 1: member bar from real Firestore profiles (no made-up Sarah / Mom / Jake), closing the skip sheet no longer skips the dose, Home re-reads at midnight and after resume, late doses refresh each minute, today cut in the profile time zone; +16 tests (Flutter 1126 pass).
- Home optimisation step 2: removed dead `dashboard_screen.dart`, `dose_action_sheet.dart` and the made-up `HomeData` models (about 1,140 lines); Home dose sheet, empty text and the skip-reason sheet are translated (15 keys x 5, stored reason stays English); fixed a progress-card label overflow; +3 tests (Flutter 1129 pass).
- Home optimisation step 3: one dose-time helper (phone 12/24 h + language), pure HomeDoseFilter, accessible 48 px Taken/Skip/Snooze buttons, AnnotatedRegion for the status bar; +11 tests (Flutter 1140 pass).
- Home optimisation step 4: counts and the filtered list computed once per change (`HomeSummary`), minute tick rebuilds only when numbers change, sliver list with keys (only visible doses built), overdue dose no longer counted twice; +19 tests (Flutter 1154 pass).
- Home optimisation step 5: Home streak reads the past days once per profile and day (`StreakHistory`), today's doses cost no read, long streaks are no longer capped at 60, days cut in the profile zone; +13 tests.
- Home optimisation step 6 skipped (decision, see HANDOFF 22); step 7 final check: Flutter 1165, rules 443, probe 0 gaps, 4 emulator integration files pass; Home looked at on the emulator (real members, permission sheet, live doses, skip sheet dismiss does not skip).
- Streaks screen: shares one StreakHistory per profile with Home (90 days read once a day, reopening reads only today), days cut in the profile zone, same profile as Home, past-dose changes invalidate the cache; +11 tests (Flutter 1176 pass); checked on the emulator (Home and Streaks agree).
- Home + button opens Add Medication for the shown profile (was the Meds list); +1 test.
- Full project audit PDF (`docs/PROJECT_AUDIT_2026-11-18.pdf`); corrected the size of `meds_screen_restored.dart` (2,009 lines) in the docs.
- Home bell opens a Notifications screen with two chips (App / Medicine), computed from live data (`NotificationFeed`); fixed Inventory repository filter (`status`, not legacy `active`) and the MISSED badge; +31 tests (Flutter 1208 pass).
- Wave 0 (screens clean-up): deleted 6 dead files, about 6,300 lines (`meds_screen_restored`, `add_manual_screen`, `review_scan_screen`, `schedule_screen`, `add_medication_scan_screen`, `firebase_dose_repository`); moved `MedicationScanResult` to `lib/models/medication_scan_result.dart`. Flutter 1241 pass, analyzer 0 errors, debug build OK, Add Medication / Manual / Scan opened on the emulator.
- Wave 1 step 1, Reset password screen: all text in 5 languages (10 `reset*` keys); a `sendReset` seam so it tests without Firebase; clear 'Enter a valid email address.' message (was only a red border); keyboard Done sends; an unknown e-mail looks like a known one (no account enumeration); errors read through `AppErrorText` (was the raw `$e`); the success banner grows with big text (was a fixed 64 px); 48 dp back controls. Shared `CustomButton`: height is now a minimum and the label wraps (long translations / big fonts overflowed; fixes Login and Signup too). +25 tests (Flutter 1266).
- Wave 1 step 2, Login screen: all text in 5 languages (23 `login*`/`resend*` keys); seams `signIn` / `resendVerification` / `resolveHome` / `signUpBuilder`; failures are classified (`LoginFailures`: bad credentials, not verified, too many attempts, disabled, other) and shown in a plain inline panel under the form (a SnackBar action overflowed with big text); wrong password and unknown account read the same; the duplicate Firestore read after sign-in was removed (`AuthRepository` already loads the profile); the Resend dialog is its own widget (the password controller leaked before; Resend is off until a password is typed); empty-field messages; keyboard Done logs in; Google/Apple buttons removed (they did nothing); fixed Sign Up / back crashing with nothing to go back to (Login is the only screen after sign-up or a lost session). `AuthRepository` now KEEPS the Firebase error code (was dropped) and gives not-verified / already-verified their own codes. +43 tests (Flutter 1309).
- Wave 1 step 3, Sign Up screen: all text in 5 languages (22 `signup*` keys, the agreement sentence keeps each language's word order); seams `signUp` / `onAccountCreated` / `loginBuilder` / `openLegalDoc`; removed the dead `_createUserDocument` / `_createSelfProfile` and the whole Google sign-up handler (the buttons did nothing; it also read Firestore directly and fell back to `memberId = uid`); Google/Apple buttons removed; new pure `PasswordPolicy` (8-64 characters, was 8-16; strength needs length as well as variety) and shared `isValidEmailFormat` (Sign Up used to accept any non-empty e-mail); field messages; failures classified (`SignupFailures`: e-mail in use, weak password, invalid e-mail) and shown inline; shared `AuthFieldError` / `AuthMessagePanel` now used by Login too; back arrow only when there is a screen behind; 48 dp controls; the brand row overflowed with big text (fixed). Auth folder: 0 analyzer notes (Sign Up had 9). +50 tests (Flutter 1359).
- Meds clean-up step 1: one `MedicineType` in `lib/core/medicine_type.dart` (enum + `medicineTypeFromForm` + icon + label in the user's language); `meds_data.dart` re-exports it (12 files unchanged) and `meds_screen.dart` no longer has its own copy, so the Meds card now shows 'Tablet / Cápsula / ...' translated (it was hard-coded English). Removed the dead `DiscontinueMedicationScreen` (no caller) and the unused `localizedFrequency`, `medFormLabel`, `MedsData.search/archived/allergiesCount`, `Medicine.typeLabel/typeIcon/typeImageAsset/endsOnLabel`. Truthful header comments. +8 tests (Flutter 1367).
- Meds list: the round picture on each card is now the photo of the medicine's kind (`assets/images/tablet.jpg`, `capsule.jpg`, `liquid.jpg`, `injection.jpg`) instead of a drawn icon; drops use the dropper-bottle photo (`liquid.jpg`, there is no drops file); the tablet photo is zoomed 1.6x (lots of empty space), the icon stays as the fallback if a photo cannot load; a low-stock medicine gets a thin warning ring. `MedicineType.imageAsset` / `photoZoom` in `lib/core/medicine_type.dart`. +2 tests (every photo file exists). Checked on the emulator with tablet, injection and drops.
- Meds list: the four tools under the search box (Inventory, Allergies, Side Effects, Pharmacy) show their pictures (`inventory.png`, `allergys.png`, `side_effects.png`, `pharmacy.png`, paths in `MedsToolAssets`) instead of drawn icons; the icon is the fallback; tile height 66 -> 84 for a 44 dp picture. +2 tests (files exist, all different). Flutter 1371.
- Meds screen: removed the big empty gap between the dark header and the search box (the body was centred vertically, so a short list floated to the middle; it is now aligned to the top). Checked on the emulator with a 2-medication list.
- Inventory, Pharmacy and Refill screens are on REAL data (they ran on sample data: fake Metformin / Amlodipine / Amoxicillin and a fake 'Green Cross Pharmacy'). Inventory: live list of the profile's stock through `InventorySource` (`FirebaseInventorySource` joins the stock records with the medications' schedules; `UnitsPerDay` works out units per day when the stock has none), loading / empty / error+retry states; 'Adjust Count' SAVES (`adjustQuantity`: the DIFFERENCE, an inventoryEvents record, reason `manual_adjustment`; a failed save says so and keeps the list); unknown daily use shows no '~0 days' and only an empty stock counts as low; the do-nothing 'Auto-Sync Pharmacy' card is gone; filter chips wrap instead of overflowing (chip min height 44). Pharmacy: `PharmacySource` (the primary pharmacy, else the first; empty state with 'Add Pharmacy'; the first one added becomes primary), Call opens the dialer (`tel:`), Directions opens maps, opening hours / 'open now' are shown only when the pharmacy HAS hours (the form does not collect them, so nothing is made up); Add/Edit saves through the caller and stays open with a message when the save fails. Refill: the pharmacy that supplies the medicine (else the primary one), 'Mark as Refilled' saves a full package with reason `refill`, the no-op 'Snooze' button is gone, Call only with a phone number. Deleted `meds_data.dart` (sample data) and the sample providers. +62 tests (Flutter 1431).
- Add Medication (manual form, which Search and Scan also fill in): a new 'In stock' field, 'How many do you have now?'. It is optional (empty = not told, 0 = 'I have none' and IS saved), digits only, 0 to 100000. After the medicine is created the count is saved as its own write with reason `initial_setup` (the rules do not accept `quantityOnHand` on create), so Inventory shows the real count at once. If only the stock write fails the medicine is kept and the person is told to set it in Inventory. Also fixed the 'Manual entry' badge overflowing with big text. 6 new texts in 5 languages, +9 tests (Flutter 1440). Checked on the emulator against the real rules: 'Stocktest' with 12 -> `quantityOnHand` 12, source `initial_setup`, event +12, Inventory '12 tablets · ~12 days'.
- Meds clean-up step 2 (data): `meds_screen.dart` no longer reads Firestore itself (it read `users/{uid}` and even WROTE `selectedMemberId` back; `AuthRepository` already does that at sign-in). The profile comes from `ProfileController`; the lists come through a `MedsSource` seam (`FirebaseMedsSource`); the screen is read again ONLY when the selected profile changes (before, any controller notification, e.g. a new name, re-subscribed both streams); a new name only redraws the header. The search is a pure `MedsListFilter` (every typed word must be in name + strength, any case / order, extra spaces ignored: 'metformin 500' finds Metformin 500mg). New `medsNoProfile` (the programmer text 'No Firestore profile found' is gone) and `medsNoMatches` ('No medicines match your search.' instead of 'No archived medicines' while a search hides them). Tabs and the 'Manage / Quick Tools' row now wrap instead of overflowing; tab touch height 44. First Meds screen tests: 33 widget/unit tests (list, tabs, search, empty, loading, error+retry, no profile, live list, profile change / same-profile rename / fixed profile, 5 sizes, text x1.3 / x2, 4 languages). Flutter 1473. Checked on the emulator (list, search, Archived tab).
- Meds clean-up step 3 (real data on the card): the card shows only what is KNOWN. New pure `MedCardInfo` (reuses `DoseEngine`): next dose = the earliest scheduled dose from now (35 days ahead, so a 'weeks on / weeks off' pattern is found), generated in the PROFILE's zone (`MedsSource.zoneOf`) and SHOWN in the phone's local time like Home ('Next: 8:30 AM', 'Next: Tomorrow, 8:30 AM', 'Next: Mon, 8:30 AM', 2 new texts in 5 languages); days of supply and the bar come from the real stock (`InventorySource`), low stock from the stock (the badge and the Inventory tile count no longer use `flags.lowStock`, which nothing sets); a course (schedule with an end date) shows 'Day X of Y', 'Ends <date>' and 'ACTIVE'. As-needed, finished and archived medicines have no 'Next' line (it used to say 'Next: —'). Refreshed every minute. A bug the tests found: the engine lists times in saved order, so the 'first' dose could be the wrong one: the earliest is now chosen. A never-set count is now its own state end to end: the stock record has `countKnown` (was: 0), Inventory shows 'Count not set' + a 'Set count' button instead of '0 tablets, LOW', and a counted 0 is still LOW. +88 tests (Flutter 1521). Checked on the emulator with the real data (m16_b '30 days left', m16_a 'LOW STOCK' and 'Inventory 1 LOW', a timed capsule 'Next: 9:00 PM, 20 days left').

## Meds screen - step 4 (texts, header, bell, duplicate "+")
- The card's schedule line is now worded in the person's language (`ScheduleLabel`: "2x daily", "As needed", "Schedule not set", ...) instead of the English `Schedule.description`.
- The header bell opens Notifications (Medicines tab when something is low on stock); its red dot shows only when a medicine is low, no longer always.
- Removed the duplicate header "+" (the floating "+" stays) and the search "tune" icon that did nothing.
- Tooltips: add button, bell, clear-search (new key `medsClearSearch`, 5 languages).
- Tests: 11 new in `test/meds_screen_test.dart`; full suite 1,532 pass.

## Meds screen - step 5 (touch targets, Arabic swipe)
- Swipe-to-discontinue now follows the reading direction: swipe left in LTR, right in Arabic; the red action sits at the end of the card.
- Screen readers get a "Discontinue" custom action on each card (no swipe needed).
- Header bell touch area is now 48 dp. Tabs (44 dp) and tiles (84 dp) were already fine.
- Tests: 5 new swipe/semantics tests in `test/meds_screen_test.dart`.

## Meds screen - step 6 (card tap, real Discontinue)
- Tapping a card (active or archived) opens its Detail screen instead of Edit; Edit is reached from Detail.
- Discontinue (swipe or screen-reader action) now works for real: a localized confirmation naming the medicine, optional reason, then archive (future doses removed) with a "moved to Archived" message, an offline-queued notice, or a clear error. New `MedsSource.archive` seam.
- l10n: medsDiscontinueTitle/Body/ReasonLabel/ReasonHint in 5 languages.
- Tests: 6 new; full suite 1,543 pass.

## Meds screen - step 7 (emulator pass) + rules fix
- Checked on the Android emulator: header (one "+", bell with dot only when low), search, tool tiles, tabs, cards with localized schedule, bell -> Notifications (Medicine tab), swipe -> Discontinue dialog, confirm -> moved to Archived, counts and dot update.
- Found and fixed: Firestore rules blocked ANY change of `status`/`archivedReason`, so Discontinue (here and in Detail) always failed with "no access". Added `validMedicationArchive()` in `firestore.rules`: an owner/editor may turn an active medicine into archived with a 1..200 char reason, changing nothing else.

## Reports tab
- The bottom-bar Reports tab no longer says "Reports - coming soon": it now shows the Build Report screen (`ReportPreviewScreen(embedded: true)`: no back arrow, no second bottom bar). Removed the placeholder tab from `main_shell.dart`.
- Checked on the emulator: form, Generate, Report ready (Preview/Share PDF/CSV). 3 new tests; full suite 1,546 pass.
- Known small thing: the ready card says "1 doses with an outcome" (plural wording, not fixed).

## Meds tool tiles: bigger Inventory and Allergies pictures
- Inventory and Allergies pictures drawn at 54 dp (others 44 dp); every picture sits in a 54 dp slot so labels still line up. Meds tests pass (72), checked on the emulator.

## Home: medicine photos on dose cards
- Home dose cards show the same round tablet/capsule/liquid/injection photo as the Meds list (shared `MedicinePhoto` widget in `lib/widgets/medicine_photo.dart`; Meds now uses it too).
- `HomeDoseSource.watchMedicineTypes` (medication id -> kind, live; default empty so fakes need no change). Until it answers, or if it fails, the card keeps its plain icon.
- Cost: one extra live read of the profile's medications on Home.
- 3 new Home tests; full suite 1,549 pass; checked on the emulator.

## Meds bell: red dot only for NEW notifications
- New `NotificationSeen` (SharedPreferences, per profile): which notification ids were looked at. The Notifications screen marks everything on its list as seen when it loads.
- Meds bell dot = at least one notification not yet seen. Checked when Meds opens / profile changes, when the list is closed, and every 10 min (4 small reads each; no live listener). A failed check keeps the dot as it was.
- A seen id that disappears from the list (stock refilled) is forgotten, so if it comes back it is new again.
- Shared `loadFeed` (lib/features/home/notification_loader.dart) is now used by both the list and the dot.
- Home's bell dot is NOT changed (still "a dose was missed today").
- Tests: 9 seen-store, 1 inbox, 4 Meds dot; full suite 1,562 pass; checked on the emulator (dot -> open -> gone).

## Meds card code optimized
- Card code moved out of `meds_screen.dart` (1,567 -> 1,132 lines) into `lib/features/meds/med_card.dart` (`MedCardData`, `SwipeMedicineCard`, `MedicineCard`, `MedicineCardContent`).
- Swipe: finger drives an `AnimationController` directly; the card content is built once and passed as `child` (only moved, inside a `RepaintBoundary`). Before, every drag tick did `setState` + a 180 ms animation per tick (laggy, whole card rebuilt).
- `DateFormat`s are built once per language (they were rebuilt per card per rebuild).
- Removed a pointless Padding. Gesture area moves with the card (a first version of the refactor covered the Discontinue button; caught by the existing tests).
- 2 new tests (tap on an open card closes it; half swipe springs back, long swipe stays open). Full suite 1,564 pass. NOT re-checked on the emulator (emulators were not running).
- Not done: the list is still built eagerly inside a scroll view (fine for tens of medicines; very long lists would want a lazy sliver list).

## Allergies - step 1 (right profile, real edit/remove, tests)
Found while reading the code:
- The list and Add used "the FIRST profile that contains my uid", not the selected profile (wrong person's allergies for family members).
- Tapping a card opened an Edit sheet that saved/removed in an in-memory store (`AllergiesData`), not Firestore: edits and removals did nothing real. The in-memory store and its `local_sarah` demo seed are deleted.
- Raw "Error: <exception>" text was shown on failure.
- "Allergy data encrypted on device" and "HIPAA-Compliant Encrypted Vault" (not claims the app can make) and a fake phone home-indicator bar were on screen: removed.
Done:
- `AllergiesSource` seam (`allergies_source.dart`, Firebase impl; list newest first; save create/update; remove) used by the list, the Edit sheet and Add Allergy, all for ONE profile (given, else the selected one).
- Edit sheet saves/removes through the source; Remove asks first (new l10n `allergyRemove*`, 5 languages); failures keep the sheet open and say why; offline writes say "Saved on this phone".
- List: single subscription (was two StreamBuilders), calm error view with Try again, no profile = Try again.
- `AllergyRecord.fromMap` tolerates damaged documents.
- Overflow fixes in Add Allergy (severity chips, save button, intro pill).
- Rough comments (Roman Urdu, TODO, M3/M4 notes) removed from the three files.
- Tests: 21 new in `test/allergies_screen_test.dart`; full suite 1,585 pass. NOT checked on the emulator (Firebase emulators were not running).
Still open (steps 2-4): English text in the screens (5 languages), Add Allergy always saves category "medication" (no category choice), skeleton loading, "Step 1 of 1" filler text.

## Allergies - step 2 (5 languages, states)
- Every word on the Allergies list and the Edit sheet is now localized (25 new keys in en/es/fr/ar/hi): title, count (plural), empty state, notes, severity names, "Added <date>" with a localized date, sheet labels/hints/buttons. `AllergyLabels` (allergy_labels.dart) builds the severity and summary text; the English-only helpers on the data class and the English month table are gone.
- Fixed a claim that was not true: "New medications are automatically checked against this list". The only check today happens when a medicine's detail screen is opened, so the text now says that ("When you open a medicine, it is checked against this list.").
- Loading is a skeleton, not a spinner.
- Overflow fixes found by the new size/language tests (add button, Save button, date row, severity chips).
- Tests: 24 new (5 languages x 3 sizes incl. the sheet, wording, skeleton, no English left); full suite 1,609 pass. NOT checked on the emulator (Firebase emulators not running).
- Open: Add Allergy screen text (step 4), category choice, Settings has a SECOND allergy screen (`features/settings/allergy_screen.dart` + `AllergyRepository`) writing to the same collection: worth merging later.

## Side Effects - step 3 (no more "coming soon", 5 languages, errors shown)
- Tapping an entry used to show "<symptom> details - coming soon". It now opens a details sheet (symptom, severity, medicine, when, note; read only). Editing/deleting an entry is NOT built (the rules only allow note edits and own-entry deletes).
- "Export Doctor Summary - coming soon" now opens the real Report Builder with the Side effects section already chosen (`ReportPreviewScreen(initialOptions: ...)`), which produces the PDF/CSV and sharing.
- `SideEffectsSource` seam (side_effects_source.dart) for ONE profile (given, else selected). A failure to read the symptoms is now shown with Try again (before: only a debugPrint and a generic message); medicine-name failures still only drop the medicine line.
- All text in 5 languages (19 new keys): title, month count (plural), severity names, "Moderate (3/5)", Today/Yesterday/older dates via intl, empty state, export card, hints, details sheet. The English-only severity helpers, date/time/month tables are gone (`SideEffectLabels`).
- Loading is a skeleton; add button has a 48 dp touch area and tooltip; overflow fixed in the card rows (found by the new tests).
- Tests: 29 new (`side_effects_screen_test.dart`: profile, states, cards, details, export, 5 languages x 3 sizes); full suite 1,638 pass. NOT checked on the emulator (Firebase emulators not running).
- Open (step 4): Add Symptom screen (text, validation, profile), "(entry) edit/delete".

## Allergies and Side Effects - step 4 (the two forms)
Add Allergy:
- All text in 5 languages (25 new keys). New "Type of allergen" chips (Medicine / Food / Environment / Other): before, every allergy was saved as "medication" whatever it was. Picking a drug suggestion sets Medicine.
- Name capped at 100 characters (the rules' limit).
- Removed claims that were not true: "Drug class - flags all related medications" (the check is an exact name match, only when a medicine's detail opens), and "Automated Interaction Guard ... screens future prescription additions, scans, and scheduled dosages". The banner now says a medicine is checked against the allergen when you open it. Removed the filler "Step 1 of 1".
Add Symptom:
- `AddSymptomSource` seam (add_symptom_source.dart) for ONE profile (given, else selected).
- Starts EMPTY (it used to be pre-filled with "Nausea", easy to save by mistake). Name length limited by the validator's limit.
- Text in 5 languages (20 new keys): title, labels, hints, suggestion chips, "Level n of 5", the five severity names, Save. The time label is localized and read at build time (was an English string frozen at open).
- Removed the fake "CAREGIVER LOG" pulsing tag, and the "Synced" word on the success toast (a queued offline save is not synced).
- Overflow fix in the severity header (found by the new tests).
Tests: 21 new Add Allergy tests (type, severity, length, claims, 5 languages x 3 sizes) and 26 Add Symptom tests; full suite 1,682 pass. NOT checked on the emulator (Firebase emulators not running).
Not done: splitting the two long form files (add_allergy ~1,150 lines, add_symptom ~1,380) into smaller widgets; Settings still has a second allergy screen.

## Emulator pass: Allergies, Side Effects, Add forms (real screens)
Checked on the Android emulator with a fresh test account (tester1@example.com / Test1234!, signed up through the app): empty Allergies, Add Allergy (Food, Mild), the card with the food icon, Edit (severity + symptoms saved), Remove (confirmation, then gone), empty Side Effects, Add Symptom (starts empty, chip, slider, note), the entry in the list after a restart, the details sheet, and Export opening the Report Builder with only "Side effects" ticked and generating a report.
Found and fixed on the real screens:
- Side Effects: a short list floated in the middle of the screen (a `Center` instead of top alignment).
- Side Effects details sheet shrank to its content width (now full width).
- Side Effects card: the date was not flush right.
- Allergies: the count row sat tight under the header (more top padding).
Tooling: new optional `--dart-define=EMULATOR_HOST=...` in main.dart for PCs where the Android emulator cannot reach 10.0.2.2.
Notes for next time: (1) an Auth-emulator user created by REST has no `users/{uid}` document and the app then fails writing it ("permission-denied"): sign up through the app instead. (2) The AVD lost its default route once; `adb reboot` fixed it.

## Calendar - step 1 (right profile, profile-zone days, source seam)
Found:
- Calendar and Adherence Detail each read `users/{uid}` and `profiles` straight from Firestore to find "the" profile (and wrote `selectedMemberId` back, "self-heal"), instead of using the selected profile like Home and Meds. A profile switch was not followed. The logic was copied in both screens.
- Days were cut in the PHONE's time zone, while doses are generated and Home cuts its day in the PROFILE's zone: a dose just after midnight in the profile's zone could sit on the wrong day, and "today" could be wrong.
- Week/range maths used `DateTime.add/subtract(Duration(days: n))`, which can land on the wrong day across a clock change.
- Adherence Detail showed raw text such as "Failed to load: <exception>".
Done:
- `CalendarSource` seam (calendar_source.dart; Firebase impl reuses `HomeDoseSource.zoneOf`) and `CalendarRange` (calendar_range.dart: `dayOf`, `today`, `days` in a zone).
- Calendar and Adherence Detail use ONE profile (given, else selected; Calendar follows a change of profile; a new name for the same profile does not re-read). No self-heal writes any more.
- Month and range queries, "today", the selected day, the per-day colours and the adherence day are all in the profile's zone. Time shown on a dose is still the phone's local time, like Home.
- Calendar arithmetic uses `DateTime(y, m, d +/- n)`.
- Adherence Detail: skeleton while loading, `ErrorRetryView` on failure, the zone is read once.
- Rough comments removed from the touched code.
- Tests: 10 range, 13 Calendar screen, 9 Adherence Detail; full suite 1,714 pass. Not on the emulator yet.
Still open (steps 2-6): bell, English text, reason modal, dummy code in adherence_data, long files, medicine photos.
- Calendar step 1 emulator check: the month renders from the new source for the selected profile (tester1; no doses yet). Found and fixed on the real screen: a large blank gap between the weekday names and the first row of days (the GridView took the status-bar padding): `padding: EdgeInsets.zero`.

## Calendar - step 2 (the bell)
- The Calendar bell did nothing and its red dot was always on (the same as Meds before). It is now the shared `NotificationBell` (lib/widgets/notification_bell.dart): opens the Notifications of the profile shown, and the dot shows only while there are notifications not yet looked at (same rule as the Meds bell: checked on show, on a change of profile, after the list closes, every 10 minutes; a failed check keeps the dot as it was). Semantics label "Notifications (n)".
- The Meds screen now uses the same widget (its own copy of the logic is gone; keys `meds-bell` / `meds-bell-dot` kept).
- Tests: 10 for the bell, 4 for Calendar; full suite 1,728 pass. NOT checked on the emulator this time (the AVD had been killed by low memory).
- Not changed: Home's bell still shows its dot for "a dose was missed today".

## Calendar - step 3 (5 languages)
- All text of the Calendar screen is localized (22 new keys, en/es/fr/ar/hi): title, Month/Week, Today, legend, day card ("Today · <date>", plural "1 dose / n doses"), "View Full Adherence Report", empty day, no-profile message, reason hints, saved-reason message, status labels, previous/next tooltips.
- Months, weekdays and dates come from `intl` for the language (header, week range, day card, dose time as `jm`): the English tables and the English 12-hour formatter are gone.
- The week now starts on the language's first day (`MaterialLocalizations.firstDayOfWeekIndex`): Sunday in English and Hindi, Monday in Spanish and French, Saturday in Arabic. It was always Monday. Month grid, week grid and week header follow it.
- The "View full report" arrow is an icon (it mirrors in Arabic); month arrows have a 44 dp touch area and tooltips.
- Text sizes of 7 to 9 sp (weekday names, legend, status, time, hints) raised to 9.5 to 12 sp so they are readable in every language.
- Status label removed from `DoseHistoryItem` (it was English).
- Tests: 28 new (language and week start, plural, status, hints, no English left in es/fr/ar/hi, 5 languages x 3 sizes with a week-view switch); full suite passes. NOT checked on the emulator (it was not running).
- Still English: Adherence Detail (step 5) and the missed-dose reason modal (step 4).

## Calendar - step 4 (missed-dose reason dialog)
- The dialog had its own reason enum and the Calendar turned it into the real `MissedDoseReason` by looking for words in the enum's NAME ("contains('forgot')" ...). Both are now one: the dialog returns the real `MissedDoseReason` (`MissedDoseReasonResult.reason`), no name matching.
- Before, the stored `reasonText` held English words ("Forgot - note"), whatever the person's language. Now the code is stored as the code, and `reasonText` holds only what was typed ("Other" text and the note, joined) or null.
- `DoseRepository.updateMissedReason` now writes `reasonText` even when null, so a plain "Forgot" clears words typed earlier for "Other" (the rules allow null).
- Calendar: a saved CODE counts as "has a reason" (the hint says "update"; before, a code without text still said "add"); the saved reason is pre-selected when it is changed; the confirmation uses the localized name or the typed words.
- Texts limited to what the rules allow (500 in all): Other 100, note 300 (a longer text would have been refused by the rules).
- All text in 5 languages (16 new keys). Date via intl. Text sizes of 7.5-11 sp raised to 11-16 sp; close button 44 dp with a tooltip; chips and buttons 44-48 dp; the medicine picture is the shared `MedicinePhoto`.
- Removed "Running low on <medicine>? Tap to set up a refill reminder": it was not tappable and there is no such reminder.
- Removed the TODO / Roman Urdu comments.
- Tests: 36 for the dialog, 7 for the Calendar flow; full suite 1,795 pass. Not on the emulator (it was not running).

## Calendar - step 5 (Adherence Detail)
Found:
- The "vs prior period" line compared with a CONSTANT 82% ("dummy baseline"): every person was told they were, say, "-14% vs prior period" whatever their history. It was made up.
- The screen had its own adherence classes (records, summaries) and a block of generated dummy history, next to `AdherenceCounts` / `DoseReportMapper` that the report uses: the same rules written twice.
- Medicines were grouped by name text; as-needed (PRN) doses counted in the Detail and in the report but not in the Calendar.
Done:
- `AdherenceFigures` (adherence_figures.dart) builds every number from the doses with the SAME code as the report (`DoseReportMapper.statusOf` + `AdherenceCounts`): only doses with an outcome count (overdue pending = missed), percent = taken / (taken + missed + skipped). Medicines are told apart by id. PRN doses are left out here and in the report (`report_data_source.dart`), as in the Calendar.
- The comparison is REAL: the screen also reads the period just before (as long as the chosen one; `AdherenceData.previousPeriod`) and shows "+17% vs previous period". If that period had no doses with an outcome, or could not be read, the line is simply not shown.
- `adherence_data.dart` is now only the range enum, the range maths and the goal (80 % is the app's default target, a named constant). All the dummy history and the duplicate classes are deleted.
- The medicine filter works by medicine id and resets if the medicine is not in the new period.
- All text in 5 languages (25 new keys), range names and the custom range via intl; the dose counts are localized; text sizes raised (9-11 sp to 11-14 sp); back button 48 dp with a tooltip; the medicine picture is the shared `MedicinePhoto`.
- Overflow fix found by the tests at 320 px (the Taken/Missed/Skipped boxes had a fixed height).
- Tests: 19 for the figures, 20 new for the screen (comparison, filter, 5 languages x 3 sizes); the two report tests that used the old screen classes as their reference now use `AdherenceFigures` (same numbers); full suite 1,834 pass; not on the emulator.

## Calendar - step 6 (medicine pictures, per-day index, smaller files)
- Dose tiles on the Calendar, the rows of Adherence Detail and the header of the missed-dose dialog now show the medicine's photo (shared `MedicinePhoto`), as Home does. The kind comes from `CalendarSource.medicineTypes(profileId)` (medicines of the profile, `medicineTypeFromForm`). The picture is decoration: if the kinds cannot be read, `MedicineAvatar` shows a plain medicine icon instead of a wrong photo.
- Doses are grouped by day ONCE per load (memoized `_doseIndex`, keyed by day in the profile zone) instead of being filtered again for each of the 28-42 cells and for each selected day.
- Big widgets moved out: `calendar_parts.dart` (legend, month error bar, dose tile) and `adherence_parts.dart` (goal ring, summary box, medicine row, colour rule). Calendar screen and Adherence Detail are much shorter; no behaviour change.
- Tests: new picture tests for Calendar and Adherence Detail, day-colour test; 121 tests in the three calendar files pass.
- Emulator: signed up and logged in on the staging emulators and reached Home. The Calendar tab was NOT checked on the emulator: another session (Zamindar project) was driving the same AVD and kept taking the screen. Still to look at: Calendar tile with a photo.

## Reports - step 1 (colour, text sizes, file sizes, bell)
- Found: the "Skipped" figure used a hardcoded colour (`0xFFE67E22`); 12 texts were 11 sp; file sizes ("2 KB") were built by hand with Western digits; the header had no notification bell (Calendar and Meds have it).
- Done: Skipped uses `AppColors.adherenceSkipped` (same as Calendar/Adherence); all 11 sp texts are 12 sp; file sizes use `NumberFormat` of the app's language; the header has the shared `NotificationBell` (keys `report-bell`, `report-bell-dot`) for the selected profile.
- Tests: bell present, file sizes in English and Arabic; 22 tests in the report screen file pass; analyzer clean. Not yet checked at 320 px or in other languages (step 3) and not on the emulator (step 5).

## Reports - step 2 (smaller files)
- `report_preview_screen.dart` was 1,399 lines (form, chips, option rows, summary, messages, generate button and the finished card all in one State class). Now 770 lines; the pieces are stateless widgets in `report_parts.dart` (`ReportLabel`, `ReportNote`, `ReportProfileCard`, `ReportDaysBadge`, `ReportRangeChip`, `ReportDateCard`, `ReportOptionRow`, `ReportSummaryCard`, `ReportMessageCard`, `ReportReadyCard`, `ReportActionButton`, `ReportGenerateButton`, one shared `reportCardDecoration`). No behaviour change; the old milestone notes ("M17 step 5/6") in the comments are gone.
- Tests: the 52 tests of the report screen and report logic pass; analyzer clean. Not on the emulator yet (step 5).

## Reports - step 3 (5 languages x 3 sizes)
- New `report_builder_languages_test.dart`: for en/es/fr/ar/hi at 320x568, 390x844 and 768x1024 it opens the form, generates a report (with a "section not included" note), checks the error message too, fails on any overflow, and for the 4 non-English languages checks that none of 10 English texts is left (30 tests).
- Found and fixed by them: the "Data" heading row and its "N selected" count (and the Date range heading row with the days pill) overflowed at 320 and 390 px, in every language including English; the heading is now `Expanded` and the count `Flexible`.
- 52 + 30 tests pass; analyzer clean. The text INSIDE the PDF/CSV is step 4; emulator is step 5.

## Reports - step 4 (PDF and CSV in 5 languages)
- New `report_files_languages_test.dart` (14 tests). For en/es/fr/ar/hi: every CSV and PDF word is filled (none empty, the page label has both numbers); in the 4 other languages no word is still the English one (French shares "Date, Type, Min, Max, Notes" with English, listed on purpose); the PDF and the CSV are really built with a local name and medicine (Arabic, Devanagari, accents) and the pdf package reports NO "Unable to find a font" warning (checked that the check can fail: with the Arabic font swapped out it reports 17).
- Found: `ReportPdfLabels.latestToEarliest` ("Newest first") was never used or translated: removed.
- Comments: the old "M17 step N" notes in lib/core/reports are gone.
- Report tests: 188 pass; analyzer clean. The look of the PDF itself (Arabic right-to-left layout on a real device) is step 5, on the emulator.

## Reports - step 5 (emulator pass) + Calendar photo fix
Checked on the Android emulator with the staging emulators (tester2). Dose data was written straight into the emulator Firestore (1 medicine, 7 daily doses: 5 taken, 1 missed, 1 skipped); nothing here touches production.
- Reports tab: opens with the bell, profile, range chips, options and summary; "Generate" with no doses shows the honest "No data in this range"; with the data it shows 71% (= 5 / (5+1+1)), 5 Taken / 1 Missed / 1 Skipped / 0 Pending, "PDF 15 KB / CSV 782 B"; Preview PDF shows a real, correct page (header, 71%, day-by-day colours matching the doses, Metformin 500 mg row, reasons, Vitals "No data in this range", disclaimer, "Page 1 of 1").
- Found on screen and fixed: the 4th range chip ("Custom") was hidden off the right edge of a horizontal list, so the custom range could not be found: the chips now wrap to a second line. "N selected" floated in the middle of the heading row: now at the end.
- Found on screen and fixed (Calendar): the Calendar tab stays alive in the tab bar and read the medicine kinds only once at start, so a medicine added later showed the plain icon on its dose tiles until the app was restarted. When doses arrive for a medicine that is not known yet the kinds are read again (once per unknown medicine; a deleted medicine is not looked for again and again). 2 new tests. After the fix the Calendar tile shows the tablet photo, same as Home and Meds.
- Share (the Android share sheet) was not opened in this pass.
- Seen, not changed: a day with only a skipped dose is painted red like a missed day in the Calendar grid (Calendar counts skipped as not taken; Reports shows Skipped separately). To decide.
- Another Claude session working on a different app kept bringing its app to the front of the same emulator during this pass.

## Settings - step 1 (main screen tells the truth)
Found in the main Settings screen and fixed:
- The Allergies row opened a SECOND allergy screen with a made-up profile id (`'current_profile'`), English-only, outside the selected profile. It now opens the same Allergies page as Meds (selected profile, 5 languages, tested). `settings/allergy_screen.dart` is deleted (`AllergyRepository` stays: Medication Detail and the AI context use it).
- The Language row always said "English (US)" and the Notifications row always said "Chime & Vibrate", whatever the person had chosen: the Language row now shows the real language in its own name (and follows a change while the screen is open); the Notifications row has no made-up value. "ZIP" (true: the export is a ZIP) and the real version stay.
- Unprovable claims removed: "Caregiver Sync Active" (shown to everyone) and the footer "HIPAA Compliant & Encrypted"; the green "online" dot on the avatar too. Their 4 ARB keys are deleted in 5 languages.
- With no sign-in email the card invented `name@email.com`: now nothing is shown.
- A failed sign out showed `Failed to sign out: <raw exception>` in English: now a localized message (`settingsSignOutFailed`, 5 languages). The "coming soon" branch for rows without a page is gone (every row has a page).
- Row height at least 56, log out button grows with its text, 11 sp texts raised to 12, long email/language names are cut with "...".
- Split: `settings_parts.dart` (card, profile card, group, row, log out button, footer); `settings_data.dart` rows now use a `SettingsTrailing` enum instead of string ids; Roman-Urdu and milestone comments removed. settings_screen.dart 729 -> about 230 lines.
- Tests: new `settings_screen_test.dart`, 40 tests (rows, email, no false claims, language row in 5 languages, every row opens its page, log out cancel/confirm/failure, 5 languages x 3 sizes without overflow or English).
- Seen, not changed: `ProfileController` starts with the demo name "Sarah" until the real profile is read (Settings shows it for a moment). Sub-screens are step 2 onward. Not yet on the emulator.

## Settings - step 2 (Subscription screen)
Found:
- Everything on the screen was English only (no l10n at all).
- Two rows "Upgrade to Family Pro / Downgrade to Free" only said "coming soon" (with made-up details: "Up to 5 profiles", "Basic reminders only"); a second "Restore Purchase" link also said "coming soon" next to the working Restore button; Cancel existed twice.
- The plan card showed raw enum words (`monthly_premium`, `active`), a hand-made d/m/y date and a "Billing: Premium/Free" line that is not billing.
- If the plan could not be read, the screen showed the FREE plan (a paying person would see "Free"); `getSubscription` turned every error into null. Errors were shown as raw text (`Restore failed: $e`).
- A spinner while loading; the footer said "App Store Settings" on Android; texts of 10-11 sp; fake plan data in `subscription_data.dart` (Solo Pro, $6.99, 01 Oct 2026) not used by the screen.
Done:
- `SubscriptionSource` seam (subscription_source.dart; Firebase source reuses the repository) and `FirebaseSubscriptionRepository.loadSubscription` that THROWS on a failed read (`getSubscription` still fails closed to null for "does this person have Pro" checks).
- The screen shows the real plan in the person's language (Free / Solo Pro Monthly / Solo Pro Annual / Family Pro), the real status (none, active, free trial, cancelled with access until, expired, payment problem), and one date row: "Renews on" / "Access until" / "Expired on" with the language's date format. PRO badge and the manage button only while Pro access is real.
- Loading is a skeleton; a failed read shows the shared error view with Try again (never the free plan).
- One Restore button (found Pro -> "Purchases restored", nothing -> "No earlier purchases were found", store not set up and other failures -> localized messages); one "Manage or cancel in the store" with an explanation dialog (a subscription can only be cancelled in the store); the footer no longer names one store.
- Dead rows, the duplicate links and `subscription_data.dart` are deleted. 21 new ARB keys in 5 languages.
- Tests: new `subscription_screen_test.dart`, 34 tests (every plan and status, loading, failure and retry, restore results, manage dialog, no invented price or "coming soon", nobody signed in, 5 languages x 3 sizes without overflow or English).
- Not done here: Compare plans (its quote "- Sarah M., Family Pro Subscriber" looks like a made-up review) and Upgrade / Payment success demo data are step 3. Not on the emulator yet.

## Settings - step 3 (Upgrade, Compare plans, Payment success told the truth)
Found:
- Upgrade bought the WRONG plan: the choice ids were 'solo'/'family' but the purchase switch looked for 'monthly'/'annual'/'family', so Solo always bought MONTHLY even with Annual selected. If the store had no family package, Family bought "the first package" (a different plan).
- Prices were hard-coded USD ($39.99, $6.99, $79.99, "was $83.88"), not the store's, and "Save 52%" (Upgrade) disagreed with "Annual Save 40%" (Compare). Trial promises ("7-Day Free Trial", "Nothing due today. Reminder sent on Day 5.") were not read from the store (the reminder does not exist).
- Made-up content: a user card with "Sarah Jenkins", a review "- Sarah M., Family Pro Subscriber", "30-Day Money Back Guarantee", "256-bit Encrypted / HIPAA Ready / Auto-sync", "Most Loved", "up to 5 profiles" (no such limit in the app), "Popular" on Family.
- Payment success showed a made-up order: "Sarah", order id MRN-2026-08417, Apple Pay, sarah.mitchell@email.com, "PDF . 142 KB", a next billing date computed as today + 7, and a "View full receipt" button that said "coming soon".
- "Continue with Free" on Compare showed "Free basic plan selected" while nothing was selected; closing the store's purchase sheet was reported as a failed purchase; messages were English with raw errors (`Purchase failed: $e`).
Done:
- Purchase mapping fixed: Family -> the family plan; Solo -> annual or monthly as selected. `FirebaseSubscriptionRepository`: a family package is never replaced by "the first one" (`PlanNotOfferedException`), closing the store sheet is `PurchaseCancelledException` (silent), and `loadPrices()` reads the STORE's price text.
- Upgrade shows a price only when the store gave one (Solo with /yr or /mo by the toggle, Family as given); otherwise no price and a note that the store shows the exact price and any free trial before confirming. The button says "Subscribe". No trial, save, was-price, popular, user card, or comparison sheet (it links to Compare plans). One double-tap guard; messages localized (5 languages).
- Payment success: the plan that was bought, the real profile name, Start using Pro. No order, receipt, card or date (the store sends the receipt). Confetti and demo data file removed.
- Compare plans: the feature matrix and the two Choose buttons only (no prices, quote, guarantee, security badges, "Most Loved"); "Continue with Free" goes back; "up to 5" removed from 3 texts; subtitles are neutral.
- 12 ARB keys removed/changed in 5 languages and 5 new ones; `payment_success_data.dart` deleted; upgrade/compare data files cut to what is used; Roman-Urdu comments gone.
- Tests: `upgrade_screen_test.dart` rewritten (37), new `payment_compare_screens_test.dart` (38): plan mapping, store prices, errors, cancel, double tap, restore, no made-up content, 5 languages x 3 sizes.
- Not on the emulator (no store is configured there, so no prices appear: the "no price" state is what it will show). Whether the app's family limit is really 5 profiles is for the owner to confirm before it is advertised.

## Settings - step 4 (Account screen)
Found:
- "Google Account - Connected / LINKED" was shown to everyone, whatever they signed in with; "Apple ID - Link" only flipped a word to "Connected" in memory (nothing was linked).
- Made-up lines: "Updated 3 months ago" (password), "Caregiver sync active", a verified tick next to the name, and the email always marked "Verified".
- The screen showed and SAVED the name of the SELECTED PROFILE: with a family member's profile selected, "Save changes" renamed that member and also the account (sign-in name).
- Everything was English (title, labels, dialogs, buttons) with raw errors (`Failed to save: $e`), and every message, errors too, was shown in the green "success" style; "Manage subscription" in the delete sheet did nothing visible when the store could not be opened; Save could save an empty name or the same name; the name was written to `users/{uid}` twice (screen and repository).
- 1,561 lines in one file, Firebase calls inside the screen, 11 sp texts, small tap targets, fixed-height buttons.
Done:
- `AccountSource` seam (account_source.dart): name of the ACCOUNT (sign-in name, falling back to the profile name), email, real `emailVerified`, REAL sign-in methods from the provider list (password / Google / Apple), save name (account + users doc once; the selected profile is renamed only when it carries the account's old name, i.e. it is the account's own), password reset, sign out, store page, and the deletion status/summary/request/cancel.
- The Security section lists only the methods the account really has (with "In use"); Change password only when a password is one of them; no link buttons, no invented lines; email state is Verified / Not verified; "No email on file" when there is none.
- Save is disabled until the name changed, refuses an empty name with a message, guards against double taps, keeps the old name on failure. Errors are red and localized (no raw text); the store link tells the person when it cannot open.
- Split: account_screen.dart (flows, about 400 lines) + account_parts.dart (profile card, info, security, buttons, danger zone, delete sheet); `account_data.dart` deleted; 26 new ARB keys in 5 languages; text 12 sp, tap targets 48.
- Tests: new `account_screen_test.dart`, 46 tests (what it shows, real sign-in methods, saving, password reset, log out, deletion: sheet, schedule, failure, scheduled/due status, store and export links, photo, 5 languages x 3 sizes). The 320 px run found the "Export data" button overflowing in French and Hindi: fixed.
- Not changed / for the owner: deleting an account runs 7 days after the request when the app is next opened (Spark plan has no server job) - the sheet already says so. Not on the emulator yet (Step 6).

## Settings - step 5a (Notifications, Privacy & Security)
Notifications - found:
- 12 texts of the screen (title, section names, "Re-remind after", Save, minutes ...) had NO Spanish, French or Arabic translation: those users saw English. The alert names ("Dose Reminders", "Refill Alerts", "Caregiver Alerts") were English constants in a data file.
- "Refill Alerts" and "Caregiver Alerts" switches did nothing: no code reads `refillEnabled` / `caregiverEnabled` (caregiver alerts need a server push, which the Spark plan does not have); "Alert family if a dose is missed" promised something that cannot happen.
- A failed read showed the DEFAULT settings as if they were the person's own (`getSettings` never throws), and Save could then write them over the real ones. No retry. The error screen showed the raw exception and had no back arrow. `late final AppLocalizations l10n` was assigned in `didChangeDependencies`, which runs again when the language changes (a crash waiting to happen).
- Save wrote 22:00-07:00 over the stored quiet hours and a made-up quiet-hours label; it did nothing (silently) when nobody was signed in; the failure message showed the raw error on a green background; it was always enabled.
Notifications - done:
- `NotificationsSource` seam; `SettingsRepository.loadSettings` THROWS on a failed read (`getSettings` still fails soft for the scheduler). Skeleton while loading; a failed read shows "Could not load settings" with Try again; no sign-in does the same.
- Only what the app acts on is offered: dose reminders, the repeat time, quiet hours (with the SAVED times in the phone's time format) and hiding names on the lock screen. Saving keeps the values that have no switch (refill, caregiver, quiet times) exactly as stored and applies the choice at once (names on the lock screen, reminders re-scheduled). Save is disabled until something changed, guards a double tap, shows a localized red message on failure.
- 12 texts translated into es/fr/ar; new ones for the dose row; 3 unused texts removed; `notifications_data.dart` deleted; 12 sp texts, 48 dp menu.
Privacy & Security - found:
- An "ACTIVE SESSIONS" list that was invented for everybody ("iPhone 15 - this device", "iPad Pro - last active 2 days ago") with a "Sign Out" button that only changed a word on screen ("Device signed out securely.") - a false security assurance.
- "Your health data is end-to-end encrypted with zero-knowledge keys and never sold": not true of this app. "Privacy Policy & HIPAA Terms" (a compliance claim) opened "coming soon" although the real Privacy Policy and Terms exist.
- English only (title, labels), "Face ID" on Android, an unreadable-choice crash path for the assistant permission (a failed read left the switch dead), small texts and a 32 dp button.
Privacy & Security - done:
- `PrivacySource` seam. The screen offers the app lock (real, this phone only), the AI assistant permission (a failed read is shown as off and stays usable) and two rows that open the REAL Privacy Policy and Terms of Service sheets. The fake sessions, the sign-out button, the encryption/never-sold claim and "HIPAA" are gone. 7 new texts in 5 languages; `privacy_security_data.dart` deleted.
Tests: new `notifications_screen_test.dart` (31) and `privacy_security_screen_test.dart` (29): shown values, no dead switches, odd stored values, loading/failure/retry, save preserves untouched values, failure, double tap, app lock results, assistant permission paths, legal rows, 5 languages x 3 sizes. Not on the emulator yet (Step 6).

## Settings - step 5b (Help & Support, Data Export, Accessibility, Language)
(About, the legal sheet and Account Purge are step 5c; the reminder-readiness card already has its own seam and tests.)
Help & Support - found: a pulsing "Live Team Online" badge (support is by email), "Average response under 2 hours" (not a promise anyone can keep), a footer "Encrypted Caregiver Network - HIPAA Compliant", a "Was this page helpful? Yes / No" that stored and sent NOTHING and answered "Thanks for your feedback", and an FAQ answer ("If a crucial dose is missed for over 30 minutes an escalated notification is automatically sent to the caregiver") that the app cannot do. A spinner while the FAQ loads, a 36 dp Email button, a 18 px clear-search icon, 10-11 sp texts.
Help & Support - done: those claims and the fake feedback widget are removed; "We reply by email"; the FAQ question about caregiver alerts is replaced by "How do I get a copy of my data?" (answer: Settings > Data Export; texts in 5 languages); skeleton instead of spinner; 48 dp Email button and a real clear button; 12 sp; test hooks for the FAQ read, the email app and the request page.
Data Export - found (the export itself is real: ZIP of JSON + CSV made on the phone): "Last export: Never" was shown every time the screen opened even if the person had exported yesterday (the app keeps no history); a pulsing dot; an unused made-up retention id ("#EXP-8849-MED"); a 56 dp custom button with no ripple; the "Created on this device only" badge overflowed.
Data Export - done: "Last export" appears only after an export made on this visit; no pulse; retention id and 2 unused texts removed; InkWell button, badge fixed; test hooks for the export file and the share sheet.
Accessibility - found: every text on the screen was English (title, labels, sizes, preview, note); the High Contrast, Simplified Mode and Voice Input switches did NOTHING (the controller says it only stores them; no code reads them), while the note claimed "high-contrast and simplified modes adjust dosage cards and alerts immediately" and the voice row promised "Say 'taken' to confirm a dose"; the size "slider" was a 24 px tap strip without drag or screen-reader support.
Accessibility - done: only the text size (the one that is real, applied app-wide) as four 48 dp choices with names and selected state for screen readers, a preview, and a note; the three dead switches are gone (their stored values are untouched); 9 new texts in 5 languages; `accessibility_data.dart` deleted.
Language - found: a line "Device default: System Language (English - US)" in every language (not the device's language at all); 11 sp; no keys. Done: line removed, 12 sp, back tooltip, comments in English.
Tests: new `help_support_screen_test.dart` (30) and `export_access_language_test.dart` (60): FAQ (bundled, server, skeleton, search, open/close), contact (mail with version, no mail app, request page), export (share, failure, double tap, no "never"), text sizes applied to the controller and named in Spanish, language choice reaches `LocaleController`, 5 languages x 3 sizes (the 320 px run found the export badge overflow).
Not on the emulator yet (Step 6).

## Settings - step 5c (About, the legal sheet, Account Purge)
Found:
- THE LEGAL SHEET (`LegalDocSheet`, opened from About, Sign up, the re-consent screen and Privacy & Security) showed the SAME generic text for Terms, Privacy and Licenses, including: "conform strictly to NLM and FDA standards", "caregiver dispatch alerts and dosage logs remain cryptographically bound to your family vault", "not monetized or shared with advertisers", and "Compliance & Audits: SOC-2 Type II Certified - HIPAA Security Safeguards - Verified 2025". None of it is true or provable, and it was what people were shown when asked to accept the Terms. The real Terms / Privacy texts are not in the repo (only their version numbers are in Remote Config).
- About: an "UP TO DATE" pill (with a pulsing dot) shown to everyone although the app never checks for updates; a hidden 3-tap spinning icon; the credit "Drug data: RxNorm . OpenFDA" (only openFDA is used); rows 14 dp padding, 11 sp.
- Account Purge: no way to test it (singletons), buttons with fixed height.
Done:
- `LegalDocSheet`: "Open Source Licenses" opens Flutter's real license page. "Terms of Service" and "Privacy Policy" show the full text only as a link to where it is published: new Remote Config keys `terms_url` and `privacy_url` (https only; empty until the owner sets them). Until a link is set the sheet says plainly that the full text is not available in the app yet and to write to support for a copy. No made-up text, no certifications. Five texts removed from the language files, 4 added (5 languages).
- About: version, the three document rows (48 dp+), credits (openFDA only); the "up to date" pill, the pulse and the easter egg are gone; stateless now.
- Account Purge: test hooks (run / cancel / sign out / pages), keys, 52 dp wrapping buttons; comments in English.
- Tests: new `about_legal_purge_test.dart` (62): About rows and no "up to date"; the sheet with no link (says so, support email), no made-up text for either document, with a link (opens it), link cannot open (message in Spanish), https-only check (http, javascript:, file:, empty rejected); Account Purge in all 5 outcomes (running, done, not due, needs sign-in, failed + retry, cancel, cancel fails); 5 languages x 3 sizes.
FOR THE OWNER BEFORE RELEASE: set `terms_url` and `privacy_url` in Firebase Remote Config to the published Terms of Service and Privacy Policy (https). Until then Sign up and the re-consent screen ask people to accept documents they can only ask support for. Whether the credit lines (Design: "MedRemind Team", Icons: "Open source sets") and support@medremind.app are right is also for the owner to confirm. Not on the emulator yet (Step 6).

## Settings - step 6 (emulator pass)
Checked on the Android emulator (staging Auth + Firestore emulators, a fresh account created through the app: "Tester Three", email verified through the Auth emulator). Nothing here touches production.
Seen working on the real app:
- Sign up: the Terms of Service link opens the new sheet that says the text is not available in the app yet and where to ask for a copy (no certifications).
- Settings: real name and email, real language ("English"), "ZIP", version. In Spanish everything is Spanish; in Arabic the screen is right-to-left (labels, chevrons, bottom bar).
- Account: real email with "Verified", only the sign-in method the account really has ("Email and password - In use"); Save is disabled until the name changes, then saves: the sign-in account name and `users/{uid}.displayName` both became "Tester Three B" (checked in the emulators); the Settings card and Home greeting follow. The Delete Account sheet lists what is deleted and the 7-day wait; Keep Account closes it.
- Notifications: only Dose reminders, Re-remind after, Quiet Hours and "Hide details on the lock screen"; turning Quiet Hours on and saving wrote `quietHoursEnabled: true` and kept refill, caregiver and the 22:00-07:00 times exactly as stored; "Preferences saved".
- Privacy & Security: App lock, AI assistant, Privacy Policy, Terms (no fake devices, no encryption claim). Subscription: "Free - No active subscription" for an account without a record. Data Export: a real ZIP (`medremind-export-20261123-1145.zip`) was created on the phone and the Android share sheet opened; the screen then shows "Export Ready!" and "Create Again". Help & Support: FAQ with the data-copy question, "We reply by email", no live/feedback/HIPAA lines. About: version, three documents, credits (openFDA only); Open Source Licenses opens Flutter's real license page. Accessibility: choosing Extra large made the whole app's text bigger at once.
Found on screen and fixed:
- Values at the end of a row ("English", "ZIP", "v1.0.0" in Settings; "Verified" and "Export data" in Account; the credit values in About) floated in the middle of the row because a loose `Flexible` shared the space with the `Expanded` label: now a capped width at the end of the row (also right in Arabic).
- The four text-size choices each stretched to the full width: now sized to their text.
Not checked: Upgrade / Payment success / Compare plans (no store is set up on the emulator, so they only show the "no price" state); App lock (the emulator has no screen lock); the other languages on each sub-screen (the tests cover all 5 languages at 3 sizes); Account deletion was not confirmed (it would schedule a real deletion of the test account).
Seen, not changed (outside Settings): the splash footer says "Secure & Private"; the Spanish bottom bar cuts "Medicamentos" to "Medicament..."; the Home "Reminders may not ring on time" card is the real permission check (the emulator has none granted).
Open for the owner: set Remote Config `terms_url` and `privacy_url`; confirm support@medremind.app and the credits; confirm the family plan limit before advertising "up to 5 profiles"; the flag images (assets/images/*_flag.*) and four pictures are still untracked in git although the code uses them.

## Settings - row pictures
- Settings list: Notifications (new blue bell, `assets/images/notification_bell.png`), Allergies (`allergys.png`) and Community (`family.png`) show their pictures in the chip instead of an icon; the Language row shows the flag of the current language and follows a language change. Rows with no matching picture (Accessibility, Privacy & Security, Subscription, Data Export, Help & Support, About) keep their icons.
- Language screen: the flags are the pictures from `assets/images` (not drawn), all shown as the same round size; the drawn flag stays only as a fallback if a picture cannot load.
- Tests: pictures per row, flag per language, flag follows a language change. Full suite passes (2,297); checked on the emulator.
- For the owner: `allergys.png` has a visible watermark mark - check its licence. The flag pictures and the new pictures (allergys, bell, inventory, pharmacy, side_effects) are still untracked in git until committed.

## Settings - row pictures (all rows)
- Every Settings row now has its picture from `assets/images` (copied from Downloads): accessibility, allergy2 (Allergies, replaces allergys.png), community, privacy, subsciptions (file name spelled so), data_export, help_support, about; Language keeps the flag of the current language. The old family.png/allergys.png are no longer used by Settings.
- Test updated: all 8 picture rows + flags. Checked on the emulator.

## Home - step 1a (Streaks & Stats)
- Every word on the screen is now in the app language (en/es/fr/ar/hi): title, current/best streak, goal text, this month, trend title and 30D/90D, chart target and dates (written by the app language), achievements, empty and error texts. Day counts use proper plurals (Arabic included).
- The Share button now opens the real share sheet with a short text of the real numbers (current streak, best, this month's adherence; no name). It was a "sharing integration pending" message. It is disabled while there are no numbers, and a failed share says so.
- No more "Sarah": without a name the lines are written without one. With no streak the banner no longer says "You're building a strong routine" - it encourages a start. "Personal best" shows only when there is a best streak ("No streak yet" otherwise).
- Errors: a failed load shows the plain app error text (no raw exception text such as "Failed to load: ..."), "Try again" only when trying again can help; "no profile selected" is its own message. The direct Firestore profile look-up (and its write) is gone: the screen uses the profile Home passes or the selected one.
- Removed the fake adherence generator and the old dummy data classes that nothing used, and the Roman-Urdu / TODO comments. The 1,402-line screen is now 4 files: screen (load + share), parts (cards), chart, data (numbers).
- Back and Share buttons are real 48px buttons with tooltips; the 30D/90D switch is at least 36px tall and read by screen readers; the chart has a spoken summary and stays left-to-right in Arabic.
- Tests: 5 languages x 320/390/768 (no overflow, right words), achievements tiers, trend length and percents, no invented name, banner states, share text and failed share, failed load + retry, no profile. Checked on the emulator (English).
- Not changed (next steps): the default name "Sarah" in ProfileController (a profile step), the rest of Home (1b-1d).

## Home - step 1b (Vitals Chart)
- Every word is now in the app language (en/es/fr/ar/hi): trend title, series names, legend, reference band labels, 7D/30D/90D/365D, average, hint, latest reading and its status, "Today, ..." time, trend sentence and detail, buttons, empty / error texts. Dates and times follow the app language (they were hardcoded English months and AM/PM). The chart stays left to right in Arabic.
- Removed a made-up value: the blood pressure card always showed "Pulse 72 bpm". It now shows the pulse that was really logged with the reading, and nothing when none was.
- Trend text made honest: "increased slightly" / "decreased slightly" (said for any size of change) is now "rose" / "fell" or "stable", weight counts as a change from 1 kg (others 3); "comfortably within your reference range" and "follow your care plan" are gone: the text says only whether the latest reading is inside or outside the band shown on the chart, and "If you are worried, talk to your doctor" when outside. "Elevated Normal" is now "Elevated".
- No profile selected has its own message (it showed an empty chart). Failed load: plain text + Try Again (as before, now tested). The "reading saved" message is translated.
- Code: the 1,229-line screen is 5 files (screen, parts, painter, data, source); the data file has no text now (statuses / trends are enums), the old Roman-Urdu / TODO comments are gone; loading goes through a seam so the screen is tested without Firestore. Range buttons are 44px tall, with a spoken selected state; the chart has a spoken summary.
- Tests (41): status bands, trend and detail rules, real pulse only, empty / failed / no-profile states, range switch loads the right range and vital, tap picks the nearest reading, 5 languages x 320/390/768 x blood pressure and weight. Checked on the emulator with seeded readings (English).
- Not changed (next, 1c): Vitals List, Vitals Data (old dummy VitalMetric / metrics()), Add Vitals Entry.

## Home - step 1c (Vitals List, Vitals Data, Log Vitals)
- All three screens are in the app language (en/es/fr/ar/hi): titles, card names, "N Metrics Tracked" (plural), "Last updated today, 7:47 PM", the card sub-lines (Target / Reference / Resting / First reading / change since last reading), field labels, usual-range pill, status (Normal / Elevated / Review / Recorded), timestamp section, tip, Save, messages. Dates and times follow the app language (no more hardcoded months and AM/PM). Small capital headings no longer have letter spacing in Arabic and Hindi (spacing breaks the letters apart).
- Removed false or made-up things:
  - "Caregiver Sync Live" (always shown, nothing behind it) and the meaningless "Active" badge.
  - "Bluetooth Monitor Ready" on Log Vitals (the app has no Bluetooth monitor support).
  - "Syncs automatically with care team" + the name (nothing is synced automatically).
  - "Target: Personal goal" for weight (there is no goal): the target pill is hidden for weight.
  - The "Trends >" link under the cards that only opened the first card: it is now a plain hint line.
  - Dummy data: `VitalsData.metrics()` (made-up 128/82, 95, 72.4, 74), `primaryDefault`, `secondaryDefault`, `previousReading`, the unused morning-log helpers, `caregiverSyncLive`.
- The advice card on Log Vitals no longer says "consistent morning vitals help your care team detect subtle trends": it is a short general tip (same time each day; for blood pressure, rest 5 minutes).
- No profile selected shows its own message on the list (it said "No readings yet"). Failed load: plain text + Try Again.
- The two vital enums were merged (Log Vitals now uses the same `VitalType` as the list and chart); the 1,090-line list is 2 files, the 1,162-line Log Vitals is 3 files (screen, parts, data); Roman-Urdu / TODO comments are gone; loading, saving, the newest reading and the health import go through seams so the screens are tested without Firestore. Type chips and the + / add buttons are at least 44 px with spoken labels.
- Tests (46 new): list cards and values, no invented cards or claims, empty / failed / no-profile, + and card navigation, Sync now (not Pro, denied), Log Vitals (nothing pre-filled, fields per type, status while typing, last reading, empty / valid / refused / no-profile saves), and both screens in 5 languages x 320/390/768. Checked on the emulator (English).
- Not changed: the rest of Home (1d).

## Home - step 1d (Home screen, Notifications inbox)
- The 1,957-line Home screen is 3 files: the screen (streams, profile, dose actions), `home_parts.dart` (header, family bar, progress card, quick links, filter chips) and `home_dose_card.dart` (dose card, action buttons, status badge). Old "M7" / Roman-Urdu comments and the one-line forwarding methods are gone; `HomeData` lost its unused photo helper.
- Found and fixed with the new 320 px tests: the "Today's Schedule" row (title + All / Pending / Taken) overflowed on a narrow phone and in French / Spanish / Arabic / Hindi: the filters now drop under the title when they do not fit; the time on a dose card could overflow next to a long status badge: it now shortens with "...".
- Snooze was 10 minutes on the card button but 15 on the sheet ("Snooze 15 min"): both are 10 now and the sheet says so in the app language (one shared value).
- Removed the "Shortcuts" label next to Quick Access: it looked like a link and did nothing.
- Screen readers: the profile photo, each family member, "Add", the four quick links and the + button are announced as buttons with a name (the + has a tooltip); the filter chips are 44 px tall to tap; quick links have a ripple.
- Notifications inbox: checked, no change needed (already in 5 languages, tested, 48 px chips).
- Tests: Home in 5 languages x 320 / 390 / 768 (with a pending, a taken and a skipped dose), the quick links and the + as real buttons, snooze 10 on the sheet. Checked on the emulator (English).
- Not changed: the default name "Sarah" in ProfileController (before a profile is stored) - to be removed in the Profile step.

## Meds - step 2 (Meds list)
- Checked first: the list was already in good shape (live lists, honest card lines, 77 tests that already cover 320 / 360 / 768 / 1280 px, larger text, es / fr / ar / hi layout and the swipe direction in Arabic), so this step is small. `meds_screen.dart` stays one file, as decided; the allergies picture (`allergys.png`) was left as it is.
- Discontinue with no reason typed no longer saves the English words "Discontinued by user" in Firestore. It saves a code (`discontinued_by_user`; the rules need a non-empty text) and the medicine screen shows "Discontinued by you" in the app language (en / es / fr / ar / hi). Records made by older versions (the old English text) are recognised and shown the same way. Both places that archive a medicine (the Meds list swipe and the medicine screen) use the code.
- Removed the "Quick Tools" label next to MANAGE: green like a link, it did nothing. The MANAGE heading has no letter spacing in Arabic / Hindi (it broke the letters apart).
- The Roman-Urdu comments at the top of the skip-reason sheet are now an English explanation of how to use it.
- The three tool pictures the Meds screen uses (`inventory.png`, `pharmacy.png`, `side_effects.png`) are now in git (they were untracked, so a clean checkout would have shown empty tiles). `allergys.png` is still NOT in git: it has a watermark; decide on its licence before release, or the Allergies tile is empty on a clean checkout.
- Tests: the archive reason code and the old text, and a text in every language. Full suite passes. Checked on the emulator (English).

## Meds - step 3a (Add Medication: search and choose)
- Removed things the screen claimed without any basis:
  - the green "FDA Approved" badge on every search result (the list is the bundled medicine catalog; nothing there says a product is approved);
  - the drug-class badge on each result (the catalog gives Acetaminophen the class "NSAIDs", which is wrong; the classes stay in the catalog only for the allergy check - the catalog data should be reviewed);
  - the line "Private and encrypted on this device" (medicines are stored in the person's Firebase account);
  - the tip "Most Metformin tablets have numbers like '500' or 'M' pressed on the front to guarantee the exact dosage match" shown for every medicine: it is now "Tip: Check the package - choose the entry that matches the name and strength printed on your medicine's package" in 5 languages;
  - a "..." (more) icon in the search box that did nothing.
- The duplicate / interaction check is no longer skipped silently. If the medicines the profile takes cannot be read, a dialog says so (en / es / fr / ar / hi) and the person chooses: Try again, Continue without check, or Cancel. Before, the check was quietly dropped and the medicine could be added with no warning. Medicines that were discontinued are no longer part of the check (they could cause a false warning).
- Search: only the newest search may show its answer (a slow old one used to overwrite the newer result); a failed search shows a plain message and Try again (it was unhandled); the Search button puts the cursor in the box when it is empty (it did nothing).
- Screen readers and tapping: back is a real button with a tooltip; the three buttons, the scan button, the clear button and each result are buttons with names; targets are at least 44 px; the whole result card selects it (the small "Select >" text pill that overflowed on a narrow phone is now a chevron); the tip card follows right-to-left.
- Removed the dead file `add_medication_data.dart` (a made-up medicine list nothing used) and 20 translation keys only it or the removed badges used. The Roman-Urdu / TODO comments are gone. The screen stays one file, as decided.
- Also fixed: the footer line "Your safety always comes first" on the warning screen could overflow on a narrow phone (found by the new tests).
- Tests (31): results without invented labels, the newest search wins, no results, failed search + retry, clear, choosing a result (clean, duplicate, interaction, unreadable medicines with Cancel / Try again / Continue), and the screen in 5 languages x 320 / 390 / 768 plus the translated dialog.
- Noted for Step 4 (interaction warning): the warning screen is English only, shows the form "Oral Tablet" for every medicine, and the interaction list matches exact lowercase names ("warfarin-aspirin"), so a catalog name like "Warfarin 5 MG Oral Tablet" matches nothing.

## Meds - step 3b (Schedule picker)
- The whole screen is in the app language (en / es / fr / ar / hi): title, the five kinds with their descriptions, times, days of the week, cycle fields, as-needed text, taper steps, meal relation, duration and every message. Times follow the language ("8:00 PM" or "20:00"), weekday names and dates too (dates were written "24/11/2026"; now "Nov 24, 2026" / "24 nov 2026" ...). The error messages come from the model as codes (`Schedule.problem`) and are written by the screen in the app language; the English `validate()` text stays for logs and tests.
- Bugs found while reading the screen and fixed:
  - **A taper schedule could never be saved**: the rules (and the model) want times on every schedule except as-needed, but the taper screen has no times of its own. The times of the steps are now saved as the schedule's times.
  - **Taper doses lost their decimals** (2.5 became 2, so a 0.5 dose became 0 and was refused). The dose field now takes decimals ("2.5" or "2,5").
  - **The end date could not be cleared** (the clear button did nothing). It works now.
  - **Leftovers of another kind were saved**: switching from "specific days" to "daily" kept the days, cycle and taper steps in the saved schedule. Only what belongs to the chosen kind is saved.
  - **Removing a taper step showed the next step's numbers in the wrong card** (the fields were not keyed). Each step keeps its own numbers now.
  - Times can no longer be added twice and are kept in order; an end date before the start date is refused in words; choosing "cyclical" fills the cycle start with the schedule's start date (shown, and changeable).
- Screen readers and tapping: the five kinds are announced as selectable buttons with their description; chips and the delete / add buttons are 48 px; the screen stays a readable column on a tablet. The screen stays one file, as decided.
- Tests (45): save paths for every kind, only-relevant-fields, messages, adding / removing / de-duplicating times, cycle, taper (decimals, step times, removing a step), end date clear and order, dates not as d/m/y, and every kind in 5 languages x 320 / 390 / 768 plus the translated message. Checked on the emulator (English).
- Not changed here (next, 3c): the Manual add and Edit screens still show the English kind name ("Daily") under "Schedule" and use their own English messages; the medicine screen's English "Type" / "Meal Relation" rows are Step 4.

## Meds - step 3c (details form, Edit, medicine search)
- Add Medication (details), Edit Medication and the medicine search picker are now in the app language (en / es / fr / ar / hi): every label, hint ("e.g., ..." with the example word translated), section, message, tooltip, the source badge ("From the medicine catalog" / "From a label scan" / "Manual Entry") and the schedule row, which showed the English kind name and an English line like "Daily at 08:00, 20:00" (or an ISO date for cycles): it now reads e.g. "Daily" and "8:00 AM, 8:00 PM". Raw errors ("Failed to load: $e", the server's English message, "Search failed: $e") are gone: failures use the plain app messages with Try again. The technical note "archive this medication and add a new one (RxNorm ID)" is now "To change which medicine this is, discontinue it and add a new one."
- Bugs fixed:
  - **Editing could not clear a field.** Emptying Strength, Form, Dose or Directions and saving kept the old value (the copy method ignores empty). The edit now sets the fields exactly as typed (`Medication.edited`).
  - **Changing the medicine kept the wrong catalog id.** Picking another medicine with the search icon (or a scan) saved the id of the first one, or none. The catalog id is now the id of the medicine picked, and it is kept only while the name is unchanged: if the name is typed over by hand, the medicine is saved as a manual entry with no catalog id (so allergy and interaction checks do not work on a wrong medicine).
  - **A dose like 1,5 was silently dropped** (and the field took no decimals on some keyboards). The field takes a point or a comma; a typed amount that is not a number above zero is refused in words instead of being lost.
  - The medicine search picker showed the drug class of each result (the catalog's classes contain mistakes, e.g. Acetaminophen as "NSAIDs") and a cryptic "PK" badge: both removed. Only the newest search shows its answer.
- Shared code: Add and Edit used two copies of the same form; they now share `medication_form.dart` (fields, sections, schedule row, source badge). Search results and buttons have names for screen readers and are at least 44-48 px; the forms stay a readable column on a tablet.
- Tests (63 new, 16 old updated): rxcui kept / dropped, manual source, dose parsing, failed save without raw error, Edit (filled fields, clearing, decimal dose, empty name, failed save, load by id with not found / failed / Try again), the search picker (results, newest wins, failure, no results, picking), `Medication.edited`, and the three screens in 5 languages x 320 / 390 / 768. Checked on the emulator (English).
- For Step 4: the medicine screen still shows the English "Type" and "Meal Relation" rows and its own English archive texts.

## Meds - step 3d (Scan label) and Step 3 as a whole
- Scan label was already in 5 languages; this step is about privacy, buttons and tests. The screen stays one file, as decided.
- **Privacy:** the text read from a prescription or label was written to the phone's log (`debugPrint` of the whole OCR text, also with a stack trace on errors): removed. A photo taken (or copied from the gallery picker) for a scan stayed in the phone's temporary folder for ever: it is now deleted when the photo is retaken or the screen is closed. Only files inside the temporary folder are deleted, never a picture in the person's own gallery.
- **Honest status:** while the text was being read the bar said "Capturing document..." (the capture flag stayed on): it now says reading.
- **Buttons:** back is a real button with a tooltip; Flash, Scan (shutter) and Gallery are announced as buttons with their names; "Enter manually" is 48 px tall; the status chip text is 10 px (was 8) and has no letter spacing in Arabic / Hindi; the title cannot overflow.
- The screen can now be tested without a camera: the camera and the text reader can be given to it (`camera:` / `ocr:`).
- Tests (33): camera starts / no camera + Try again / closing it closes the camera, a photo with a medicine found (details shown, chosen, returned), text without a medicine, no text, a failed reading without the raw error, a capture with no photo, Retake and closing delete the photo, a file outside the temporary folder is never deleted, Enter manually, flash, buttons have names, and every state in 5 languages x 320 / 390 / 768. Checked on the emulator (its test camera: the screen opens, takes a photo, shows "Reading prescription...").
- **Step 3 as a whole (3a-3d):** Add Medication (search), the schedule picker, the details form, Edit, the medicine search and Scan label are now in 5 languages with tests; the bugs found: interaction check silently skipped, a taper schedule that could not be saved, taper decimals lost, end date that could not be cleared, edit that could not clear a field, a wrong catalog id after changing the medicine, a dose like 1,5 dropped, an OCR text logged and photos left on the phone, and false claims (FDA approved badge, "private and encrypted", a tip that "guarantees" the dose).
- Not checked / left for later: the OCR reading itself (`core/services/ocr_service.dart`, how medicine names are found in text) belongs to Step 12; a scan always goes to the details form for the person to check before anything is saved. The catalog data (`assets/data/drugs.json`) has classes that look wrong (Acetaminophen as "NSAIDs"): the owner should have it reviewed.

## Meds - step 4a (interaction checker and warning screen)
- **The check now finds interactions.** It compared whole lowercase names ("warfarin-aspirin"), so a catalog name like "Warfarin 5 MG Oral Tablet" matched nothing and almost no interaction was ever shown. It now reads the medicine: strength, form and salt words are ignored, brand names count as their generic name (Coumadin, Brufen, Prozac, Glucophage, ...), and the classes in the rules (SSRIs, MAOIs, NSAIDs, ACE inhibitors, beta blockers, sulfonylureas, quinolones, contraceptives, diabetes medicines) match the medicines of that class. Words must match whole ("Ironwood" is not iron). Duplicates are found across strength, form and brand ("Glucophage 500 MG" is "Metformin").
- **The check also runs for typed and scanned medicines.** Before, it ran only when a result was picked from the search, so Manual Entry and Scan Label added a medicine with no check at all. It now runs when the details form is saved (not again for a catalog medicine that was just checked). If the profile's medicines cannot be read the person is told and chooses Try again / Continue without check / Cancel. One shared function does it for both screens (`medicine_safety_check.dart`).
- **Removed things that are not medicines from the rules:** grapefruit juice, alcohol, contrast dye, tyramine foods, dairy products (they can never be in a medicine list).
- **The warning screen is in 5 languages** (title, "Possible Drug Interaction", severity, the explanation with the real names, buttons) and says the check is not complete: "no warning does not mean there is no risk; ask your doctor or pharmacist". It no longer invents anything: the made-up blurred "Add Medication" background with Metformin HCl / Amlodipine cards, a fake profile picture, a fake phone home-indicator, the line "Your safety always comes first", and the form "Oral Tablet" written for every medicine are gone. A duplicate has its own title and button ("Add It Anyway"); severe is red, moderate amber; a long list of medicines wraps. Close is a real button with a tooltip. Roman-Urdu comments are gone.
- Tests (52 new): matching with strength / salt / brand / class, order, part-words, removed rules, severity, duplicates, the warning screen (facts, limits sentence, nothing invented, buttons return the choice, both kinds in 5 languages x 320 / 390 / 768), and the details form's check (typed interaction, back / proceed, duplicate, nothing found, catalog medicine not checked again, a changed name is checked, unreadable medicines).
- **Owner TODO before release:** the list of interactions (about 65 pairs) is short and hand-written; a pharmacist should review and extend it. The warning says it is not a complete check. The medicine catalog (`assets/data/drugs.json`) has none of warfarin, clopidogrel, digoxin, tramadol, fluoxetine, naproxen and others used in the rules, so those can only be typed in by hand (they are now checked when typed).
- Not checked on the emulator: this machine's emulator could not reach the Firestore emulator today (the app said "client is offline"), so the warning was verified by the widget tests only.

## Meds - step 4b: medicine details screen (2026-11-24)
- `medication_detail_screen.dart` rewritten (still one file): all text in 5 languages (32 new `medDet*` keys), dates and times in the phone's format, no more English-only rows.
- Removed what users should never see: the developer notes ("Phase A", "Blaze plan", "M6"), the RxNorm ID row, the server-flags section, and the fake "Doses - No doses generated yet" section.
- Safety section is now worked out on the phone from facts: allergy on file, known interaction with another medicine of the profile (same checker as the add flow), low stock from the real count. The old version read server flags that nothing ever sets, so it always said "No known safety issues". If allergies or medicines cannot be read it says so and offers Try again. It always shows the "not medical advice, covers only some interactions" sentence.
- "Doses" replaced by a "Next dose" line from the schedule in the profile's zone (as-needed medicines say so; a finished course says there is no dose; unknown zone leaves the line out).
- Discontinue reuses the localized dialog, snackbar and archive reason code of the Meds list (the English duplicate dialog is gone); archived medicines no longer show a Discontinue button or safety section.
- The stream is opened once (it used to re-subscribe on every rebuild); read failures show Try again, never the raw error.
- Tests (36 new): details, next dose cases, safety cases (allergy, interaction, low and plenty of stock, failure + retry, archived), discontinue flow (reason, default code, cancel, failure), not found / error, 5 languages x 320 / 390 / 768, large text. Full suite: 2,688 pass.
- Not checked on the emulator: it could not reach the Firestore emulator on this machine today, so the screen was verified by widget tests only.

## Meds - step 4c: details screen checked on the emulator (2026-12-05)
- Checked on the Android emulator against the Firebase emulators (auth + Firestore), with a test profile holding Warfarin, Aspirin and an allergy to Warfarin.
- Details screen: all rows in plain language, "Next dose: Today 9:00 PM" matches the Meds list, Safety shows "Allergy on file" and "Possible interaction" (with Aspirin) plus the "not medical advice" sentence. No developer notes, no fake Doses section.
- Discontinue: localized dialog, "Warfarin moved to Archived", Active 1 / Archived 1. The archived medicine shows "Archived - Discontinued by you", no Discontinue button and no safety section.
- Not checked on the emulator: low-stock notice (no stock count was seeded; covered by widget tests), the safety "could not be checked" state, other languages (widget tests cover 5 languages x 320 / 390 / 768).
- Setup notes: the emulator needs `adb reverse` for ports 8080 and 9099 and `--dart-define=EMULATOR_HOST=127.0.0.1`. The Android SDK is now on D:\Android\Sdk. One Gradle build failed in the `jni` plugin's CMake step; it passed after clearing the plugin's `.cxx` folder.

## Meds - step 5a: Inventory and Adjust Count (2026-12-05)
- **Fixed a lost input:** the "reason" the person typed in Adjust Count was never saved (the screen dropped it). The stock rules only take a short code (up to 40 characters), so the free-text box is replaced by three choices that are really saved: Refilled, Corrected the count, Lost or damaged. "After refill" / "Full bottle" also select Refilled.
- The count can now be typed (digits only, up to 100,000 as the rules allow), not only changed one by one with - / +. Both buttons have tooltips; the sheet's text sizes were raised from 8-11 to 11-14.
- A count that was never set no longer shows "Current on hand: 0" and starts empty; it cannot be saved empty.
- Saving the same count does nothing (no empty entry in the stock log). The change is worked out from the latest count, so a dose taken while the sheet was open is not lost. A slow/offline save says "saved on this phone" (queuedWrite) like the other screens.
- The list no longer promises what it does not know: stock with no known daily use says days cannot be worked out (it used to say "Sufficient through next refill"); other stock says "Enough for ~N days" or "Sufficient supply". The OK filter and count leave out stock that was never counted.
- Back button is a real button with a tooltip; Roman-Urdu / TODO comments replaced; 6 unused keys removed (incl. "Pharmacy auto-sync integration pending"), 9 new keys x 5 languages.
- Tests: `inventory_adjust_test.dart` (30: typing, +/-, reasons, same count, never-set count, latest count, slow save, list claims, 5 languages x 320 / 390 / 768, large text). Full suite 2,718 pass.
- Checked on the emulator: Inventory list (low / OK / count not set), Adjust Count sheet, After refill -> saved with reason `refill` and delta 28, list updated live.
- Not checked on the emulator: Set count for a never-counted medicine and the other languages (widget tests cover them).

## Meds - step 5b: Refill Alert Detail (2026-12-05)
- **Fixed a false claim:** the "Runs out on" day was always shown, even when the daily use is not known, where it said the medicine runs out today. It is now "Estimated to run out on" and shows a day only when it can really be worked out; otherwise it says it can't be worked out.
- A count that was never set is shown as "-" and "Count not set" (it showed 0).
- Mark as Refilled used to "save" the same number when the package size is not known or not larger than the count, and then said it was refilled. Now, in that case it opens the count sheet (reason Refilled already chosen) and asks for the new count; the same count saves nothing. A slow/offline save says "saved on this phone".
- The stock is live on this screen (it showed a stale copy from when it opened). Run-out day is worked from today's date; date in the phone's language and format.
- All text in 5 languages (9 new keys: title, "{unit} remaining", run-out lines, status lines, pharmacy heading, Mark as Refilled, Call Pharmacy); real back button with tooltip; call icon has a name for screen readers and a 44 px tap area; stale "Snooze" doc line and Roman-Urdu / TODO comments removed; the data class no longer holds English weekday / month names.
- Tests: `refill_alert_test.dart` (25: what it shows, no estimate, never-set count, live stock, refill with a known package, package not larger -> asks, cancel, slow save, 5 languages x 320 / 390 / 768, large text). Full suite 2,743 pass.
- Checked on the emulator: Inventory -> Refill -> detail (3 tablets, run-out 8 Dec), Mark as Refilled -> saved with reason `refill` (3 -> 30), Inventory updated live.
- Not checked on the emulator: the pharmacy card with a saved pharmacy / Call button (Step 5c) and the "ask for the count" path (widget tests cover them).

## Meds - step 5c: Pharmacy Details (2026-12-05)
- **False texts removed:** "Direct Pharmacy Line" (nothing says it is a direct line), "Standard Hours" and "{n} Prescriptions" (these are medicines, not prescriptions; now "1 medicine / N medicines", plural in every language). The distance and landmark fields were never filled; removed.
- **Fixed a wrong claim:** a low-stock medicine whose daily use is not known said "needs a refill in 0 days". Days are now quoted only when they can be worked out; otherwise "is running low".
- A linked medicine whose count was never set no longer gets an "OK" badge.
- Buttons that cannot work are not shown: no Call (and no phone row) when no phone is saved, no Directions when no address is saved (before, Directions was shown and then explained why it did nothing).
- **Several pharmacies:** the screen showed only the primary one and there was no way to see or add another. A row of chips now switches between pharmacies, and "Add another pharmacy" opens the form. (Making a new one primary, and deleting one, is not possible yet: Step 5d / the stock rules only allow purge.)
- All text in 5 languages (18 new keys); open / closed text and badge localized (hours still shown as saved, since the form does not collect them); real back button with tooltip; 44 px+ targets; Roman-Urdu / TODO comments removed; the data class no longer holds English words.
- Tests: `pharmacy_info_test.dart` (30: removed claims, linked count, low-stock wording, never-counted badge, contact buttons, chips, Add another, open / closed by saved hours, 5 languages x 320 / 390 / 768, large text); two old tests updated to the new behaviour. Full suite 2,773 pass.
- Checked on the emulator: two seeded pharmacies, chips switch, contact + Call + Directions for the one with an address, only Call for the one without, linked medicines with "Count not set" and no badge.
- Not checked on the emulator: opening hours / open-closed (no pharmacy there has hours), the Add another form (Step 5d), other languages (widget tests cover them).

## Meds - step 5d: Add / Edit Pharmacy (2026-12-05)
- **Real bug found on the emulator and fixed:** after any edit the Pharmacy screens broke for good ("Something went wrong"). The edit writes `updatedAt` with the server time, which Firestore returns as a `Timestamp`, but the pharmacy reader cast it to a plain date and threw while reading the list. `Pharmacy.fromMap` now reads a Timestamp, a date or text, and anything else is "no date" (never a crash). Covered by tests.
- **False texts removed:** "Fulfillment Active" (nothing is fulfilled), "Verified" (nothing was verified), "This pharmacy will handle automatic refill requests" (there are no automatic refill requests), "Caregiver Real-time Sync". Replaced by one plain, true line: people who can see the profile can see these details.
- **Primary pharmacy:** there was no way to choose it. A "Primary pharmacy" switch now exists: the first pharmacy is always primary (switch locked on, with the reason); the current primary is locked on (make another one primary instead); a later pharmacy can be made primary, which clears the flag on the others. Checked on the emulator against the real rules.
- Field limits now match the stock rules (name 120, phone 40, address 300 characters), so too-long text can no longer be refused by the server; the phone takes only digits, + - ( ) and spaces. Error texts are in the person's language (they were English strings returned from the data class).
- The medicines count counts only the medicines shown; links to medicines that are not shown (e.g. discontinued) are kept, not wiped. A slow or offline save says "saved on this phone" (the form used to wait on a spinner). Each medicine row is one switch with its name (screen readers).
- All text in 5 languages (22 new keys), real back button, 44 px cancel button, Roman-Urdu / TODO comments removed, English "Supply needs review / Active medication" labels replaced by the real stock line.
- Not done (owner / later): deleting a pharmacy (the stock rules only allow a purge, so it needs a rules change) and opening hours (the form does not collect them; they show only if some were saved).
- Tests: `pharmacy_form_test.dart` (36: removed claims, validation, field limits, primary switch cases, medicines, saving, date reading, 5 languages x 320 / 390 / 768, large text) + updated old tests. Full suite 2,809 pass.
- Checked on the emulator: Edit Pharmacy form (fields, switch, medicines), make Side Street primary -> saved, Green Cross cleared, page works after the edit; Directions opens Google Maps with "name, address".
- Not checked on the emulator: Add another pharmacy end to end and the other languages (widget tests cover them).

## Meds - step 6a: Allergies list and the allergy check (2026-12-05)
- **The check the screen promised did not work:** the Allergies screen says medicines are checked against the list, but the only check compared the whole name exactly, so "Warfarin 5 MG Oral Tablet" never matched an allergy to "Warfarin". The check now compares by what the name says (strength, form and salt words ignored, brand names turned into the generic name, and all words of the shorter name inside the longer one: "Penicillin" matches "Penicillin V Potassium"). It does NOT know families of medicines (penicillin vs amoxicillin) and the screens now say so.
- **No allergy check when adding a medicine:** the add flow checked duplicates and interactions but never allergies. It now does, for medicines picked from the catalog, scanned or typed: an "Allergy Warning" screen (names the allergen, "Add It Anyway" / "Go Back", with the sentence that a name check is not a guarantee) comes first, before the duplicate and interaction warnings. If the allergies cannot be read the person is told and chooses Try again / Continue without check / Cancel (never skipped silently).
- The medicine details screen uses the same name check and now names the allergy it matched.
- The allergy reader no longer crashes on a server timestamp (`Allergy.fromMap` read `createdAt` as text only): a medicine check could have failed for a profile with such a document.
- The note texts on the Allergies screen and the edit sheet are true now ("by name, when you add it and when you open it; related medicines are not recognised").
- Allergies screen: back, close, cards, severity buttons and Add are real buttons (names, selected state, 44 px), the fields stop at the rules' limits (name 100, symptoms 500).
- 4 new keys + 3 changed, x 5 languages. Tests: `allergy_check_test.dart` (38: matcher, date reading, allergy warning flows, 5 languages, screen buttons / limits / sizes); 6 older test files given the new seam. Full suite 2,847 pass.
- Checked on the emulator: Allergies list with the new note; adding "Warfarin 5 MG Oral Tablet" with an allergy to "Warfarin" shows the Allergy Warning.
- Not done (6b): the Add Allergy screen. Known: removing an allergy is owner-only in the rules; a caregiver sees Remove and gets the "no permission" message.

## Meds - step 6b: Add Allergy (2026-12-05)
- **Same allergy twice:** the screen let the same allergen be added again and again. It now checks the list first and refuses ("X is already on your allergy list."), comparing by name with case, spaces, strength and form ignored ("Aspirin 81 MG Oral Tablet" is the same as "aspirin"). If the list cannot be read in time the allergy is still saved (the person is never blocked).
- **Misleading suggestions removed:** drug CLASSES were offered as allergens (e.g. "Penicillins"), but a medicine is checked against an allergy by name, so a class looked covered when it was not. Class suggestions are gone, and so are the "Primary match" badge and green check on the first suggestion (nothing was auto-selected). The search hint now says "Type an allergen, or search medicines..." (food and environment allergens are typed freely).
- A slow older search can no longer replace the results of a newer one. Picking a suggestion closes the list.
- An empty name now shows an error under the field (it was only a short message at the bottom). Extra spaces in the name are cleaned. The Save button shows a spinner and cannot be pressed twice.
- The note under the form is true: "checked against X by name, when you add it and when you open it".
- Back, suggestions, severity chips, Save and Cancel are real buttons (names, selected state, 44 px).
- 1 new key, 2 changed, 3 removed, x 5 languages. Tests: `add_allergy_test.dart` (27: empty name, clean spaces, saved choices, spinner, duplicates, unreadable list, suggestions, buttons and note, 5 languages x 320 / 390 / 768, large text). Full suite 2,874 pass.
- Checked on the emulator: "Warfarin 5 mg" refused as a duplicate of "Warfarin"; "Peanuts" (Food, High) saved, stored with category `food`, and shown in the list.
- Known / later: the default severity is High (safer, but it is stored as chosen); allergy to a medicine FAMILY is not recognised (the screens say so).

## Meds - step 6c: Side Effects list (2026-12-05)
- **A mistaken entry could never be removed or corrected:** the details sheet was read only, although the repository (and the rules) already allow deleting an entry and changing its note. The sheet now has "Edit note" (up to 500 characters, an emptied note is removed) and "Delete entry" (asks first, naming the entry). Both save through the same "saved on this phone" path as the other screens, tell a refusal in plain words (a caregiver cannot delete someone else's entry) and read the list again.
- **A false statement fixed:** an entry linked to a medicine that was deleted said "No medication linked". It now says "Linked medicine not found"; only a truly unlinked entry says "No medication linked".
- The "+" button now opens Add Symptom for the SAME profile the list shows (it used the selected profile even when the list was opened for another one).
- Back, "+", cards and Export are real buttons (names, 44 px minimum); the details sheet moves above the keyboard while a note is typed.
- 10 new keys x 5 languages. Tests: `side_effects_manage_test.dart` (26: medicine line, note edit / empty / cancel, delete confirm / cancel / refusal / slow, buttons and profile, 5 languages x 320 / 390 / 768, large text) + the old fake given the two new methods. Full suite 2,900 pass.
- Checked on the emulator: 3 seeded entries (linked, linked to a deleted medicine, unlinked) with the right lines; a note saved to Firestore; "Dizziness" deleted (confirm dialog, "Entry deleted", count 3 -> 2, document gone).
- Not done: the list is read once and after each change (not live); only the newest 200 entries are read. Step 6d: Add Symptom.

## Meds - step 6d: Add Symptom (2026-12-05)
- **The time could not be set:** every symptom was recorded as "now" (a headache from last night had to be logged at the wrong time, and the list and reports sort and group by this time). A "When" row (tap it) now opens the date and time pickers; neither can be after now, and the chosen time is what is saved. The label says Today / Yesterday / the date.
- **Severity was unreachable without touching the slider:** the custom slider had no accessibility support. It now says what it is and its value, and a screen reader can step it up and down. A long severity name no longer overflows its pill at large text (a real overflow found by the 320 px / large-text test).
- **Slow waiting removed:** after Save the form stayed for 2.5 seconds behind a custom toast (and showed a second message when saved offline). It now closes at once with one message ("Symptom recorded" / "...for <medicine>", or "saved on this phone"). The Save button shows a spinner and cannot be pressed twice.
- An empty name shows an error under the field. Extra spaces in the name are cleaned.
- The medicine picker no longer says "No medications found" when the medicines simply could not be loaded: it says so and offers Try again.
- Suggestion chips are 44 px high with a larger label; the medicine card, "When", Save, Cancel and Back are real buttons with names; dead toast code and Roman-Urdu comments removed.
- 1 new key x 5 languages. Tests: `add_symptom_when_test.dart` (27: name error, closes at once with a message, linked medicine message, slow save, the time row and pickers, severity actions and label, chips, medicine list failure and retry, 5 languages x 320 / 390 / 768, large text); the 26 older Add Symptom tests still pass. Full suite 2,929 pass.
- Checked on the emulator: the new When row and chips; 3 Dec 6:15 PM picked with the pickers (days after today disabled); "Fatigue", severity 4 saved with that time; form closed at once, "Symptom recorded", list updated.
- Step 6 (Allergies + Side effects) is complete.

## Meds - step 7a: Doctors list (2026-12-05)
- **False "0" and empty claims removed:** when the medicines or the appointments could not be read, the list used to say "No medications linked" and "0 appointments scheduled". It now says "Could not load medications." and "Open the list to see your appointments".
- **Loading failure:** if the doctors cannot be read the screen shows a message with Try Again (before, it showed an empty list as if there were no doctors). No raw error text is shown.
- **Call button:** a doctor with a phone number has a Call button (44 px, named "Call <doctor>") that opens the dialer; if it cannot, a message says so.
- Cards, Add, the upcoming-visits banner and Back are real buttons with names; skeleton loading; the screen is centred at most 480 px wide on tablets; large text no longer overflows. A doctor without a specialty shows the clinic.
- Data now comes through `DoctorsSource` (Firestore by default) so the screen can be tested; dev/Roman-Urdu comments removed.
- 2 new keys x 5 languages. Tests: `doctors_list_test.dart` (22: list, unknown data, failure + retry, call, failed call, read-only plan, 5 languages x 320 / 390 / 768, large text). Full suite 2,951 pass.
- Not checked on the emulator in this step. Add/Edit Doctor is step 7b.

## Meds - step 7b: Add / Edit Doctor (2026-12-05)
- **Errors under the fields:** a missing name or a bad phone number was only a snackbar at the bottom. They now show under the field (red border) and clear when you type.
- **Offline saves are honest:** saving, editing or deleting a doctor while offline used to say "Doctor added successfully". It now says "saved on this phone" (as on the other screens).
- **Medicine switches:** the switches were shrunk to about 28 px. Each medicine is now a full-width row (56 px) that you can tap anywhere, with a proper name and on/off state for screen readers; long medicine names wrap to two lines.
- Save, Cancel, Delete, Back and the delete dialog buttons are 44 px+ with names; Save shows a spinner and cannot be pressed twice. The status bar colour is set for this screen only.
- Unreadable plan no longer blocks a save (the server rules decide); a failed save never shows raw error text.
- Data now goes through `DoctorFormSource` (Firestore by default) so the form can be tested. Not changed: Back/Cancel do not ask before discarding typed text; the bottom bar still leaves the form.
- Tests: `add_doctor_form_test.dart` (28: field errors, add + links, tap row, unlink, delete confirm, read-only plan, unreadable plan, failed save + retry, offline, slow save, unreadable medicines + retry, screen-reader toggle, 5 languages x 320 / 390 / 768, large text). Not checked on the emulator in this step.

## Meds - step 7c: Appointments list + reminders (2026-12-05)
- **Upcoming appointments could disappear:** the list read the OLDEST 300 appointments. Someone with a long history would have lost their newest (upcoming) appointments from the screen. It now reads the soonest 300 upcoming and the newest 100 past ones separately. (Only the newest 100 past ones are shown.)
- **Reminder after the appointment (real bug):** quiet hours delay appointment reminders to the end of the quiet window. A "1 hour before" reminder for a 6:30 AM visit (quiet hours until 7:00) would fire at 7:00, after the visit had started. A delay that would pass the appointment is now not applied: that reminder keeps its own time. Dose reminders are not affected.
- **Reminders no longer stop when doctors cannot be read:** the sync that sets the phone reminders at app start gave up completely if the doctor list failed. It now sets the reminders without the doctor name.
- **False counts removed:** if the doctors or the open questions could not be read the cards said "0 doctors on file" and "No open questions". They now leave the count out (questions card shows "Keep a list to ask at your visit"). If the plan cannot be read the list still opens.
- Upcoming / Past tabs, Add (48 px, named "Add Appointment"), cards and resource cards are real buttons with names; the tabs say which one is selected. Skeleton loading, text sizes raised from 8-10 to 10-13, no overflow at large text. Roman-Urdu comments removed.
- Data now comes through `AppointmentsSource` (Firestore by default); the repository got `before` and `newestFirst`.
- Tests: `appointments_list_test.dart` (25), 4 new quiet-hours tests, 1 new reminder test. Not checked on the emulator in this step (reminders are best checked together with step 7d, Add Appointment).

## Meds - step 7d: Add / Edit Appointment (2026-12-05)
- **Reminders that could never sound were reported as fine (real gap):** if notifications are switched off on the phone, or the reminders could not be set, the appointment saved and the app said "Appointment added" as if everything worked. Now the message says what is wrong: "Appointment saved, but notifications are turned off on this phone, so its reminders will not sound. Turn them on in your phone settings.", "...its reminders could not be set on this phone", or "...the reminder times you chose have already passed, so no reminder was set". The appointment itself is still saved.
- **Errors under the fields:** a time that has already passed was only a snackbar; it now shows under the date row (and too many reminders under the reminder chips).
- **Offline saves are honest:** saving, editing or deleting offline says "saved on this phone" instead of "Appointment added".
- **Chips and buttons:** the type and reminder chips were small (about 30 px, text 10) and not announced to screen readers. They are now 44 px+, say whether they are selected, and the text is larger (all texts under 11 raised). Date row, doctor row, Save, Cancel, Delete, Back and the delete dialog buttons are real buttons with names; Save shows a spinner and cannot be pressed twice.
- An unreadable plan no longer blocks a save (the server rules decide); a failed save never shows raw error text; a failed delete keeps the reminders.
- Data and reminders now go through `AppointmentFormSource`, so the form can be tested without Firebase or the phone's notification system. `AppointmentReminders.schedule` now returns what happened (`ReminderStatus`).
- Not changed: a new appointment still starts with the first doctor selected (it is shown on the row; change it to "No doctor" if wanted); Back/Cancel do not ask before discarding.
- 3 new keys x 5 languages. Tests: `add_appointment_form_test.dart` (31: defaults, chips, passed time, edit past, edit keeps doctor and reminders, doctor none, plan dialog, unreadable plan, failed save + retry, offline, reminder problem, slow save, delete + reminders cancelled, failed delete, unreadable doctors, 5 languages x 320 / 390 / 768, large text). Full suite passes.
- NOT checked on the emulator: real notifications firing, and the new messages inside the list (only the form is tested; the list's message choice is not covered by a test).

## Meds - step 7e: Notes for Doctor (2026-12-05)
- **Clearing discussed notes could hang offline:** "Clear discussed" waited for the server with no limit, so the screen stayed on its spinner while offline. It now follows the same rule as the other saves (a few seconds, then "Saved on this phone").
- **Honest offline messages:** adding, ticking, editing and deleting a note offline now say "Saved on this phone. It will sync when you are back online."
- **Wrong error text:** a failed delete or clear said "Could not save the note". It now says "Could not delete..." (1 new key x 5 languages).
- **Editing to an empty note did nothing:** the Save button silently ignored it. The dialog now stays open and says "Please enter a question or note." An empty note when adding shows the same error under the field (before: a snackbar).
- **Hard to tap:** the tick box was 26 px and the delete icon about 23 px. They are now 44-48 px targets; the tick is announced as a checkbox with the note text and its state; delete has a name ("Delete"). Editing needed a long press that nobody could discover: tapping the note text opens it (and a screen reader announces it as a button). The "link to next appointment" row is one 48 px toggle.
- **List jumped after every change:** each tick / add / delete replaced the list with a spinner and lost the scroll position. It now refreshes in place; the skeleton is only for the first load. If a refresh fails the notes stay on screen with a message instead of an error page.
- If the plan cannot be read the screen still opens and tries the save (the server rules decide). "Clear discussed" summary no longer overflows in French or at large text. Text sizes under 12 raised; Roman-Urdu / dev comments removed.
- Data now goes through `DoctorNotesSource` (Firestore by default) so the screen can be tested.
- Tests: `doctor_notes_screen_test.dart` (36: list, empty, load failure + retry, linked tag, failed refresh, add errors, trim, link switch, failed add, offline, read-only plan, tick / untick, checkbox semantics and sizes, edit, empty edit, cancel, delete confirm, delete failure wording, clear, refresh in place, 5 languages x 320 / 390 / 768, large text). Full suite 3,077 pass.
- Not checked on the emulator. Known limit: the newest 500 notes are read; the open-question count on the Appointments screen counts all open notes.
- Step 7 (Doctors + Appointments + Notes) is complete.

## Meds - step 7 emulator check (2026-12-05)
- Checked on the Android emulator (Firebase emulators, notifications OFF on the phone): Doctors list (doctors, linked medicine, counts), Add Doctor (empty name and bad phone shown under the fields, valid save with a medicine link, list refreshed), Appointments (upcoming / past times and doctor names, counts), Add Appointment, Notes for Doctor (open / discussed, tick, empty-note error).
- A write to the free plan was refused by the server rules and the app showed the plan dialog (the real "denied" path works end to end).
- With notifications off, saving an appointment said: "Appointment saved, but notifications are turned off on this phone, so its reminders will not sound..." (new message works). After allowing notifications, the phone's alarm list held the appointment reminders at the right local times (1 day / 2 hours / 1 hour before for the seeded and the new appointment).
- Found and fixed on screen: the "Add Doctor" button was floating in the middle of the row; it now sits at the end of the row.
- NOT checked: a reminder actually ringing at its time, offline mode, other languages, large text on the device (covered by widget tests only).

## Profile - step 8a: Profiles list (2026-12-05)
- **Fake numbers removed:** every profile card showed "0 medications" and a red "0%" with "30d Score", whatever the real data was. The cards now show the real number of active medicines (read per profile; left out when it cannot be read, never a made-up 0). The adherence percentage is gone: it was never calculated here.
- **Untrue claims removed:** the banner promised "HIPAA-compliant encryption" (the app cannot claim this) and a "Caregiver Sync" chip described a feature that did not exist. The banner now says what is true: what each person can see or change depends on the permissions you set.
- **"Sarah" removed:** the app's current-profile name started as "Sarah" for everyone until the real profile loaded. It now starts empty. (`ProfileController` also lost its Roman-Urdu / TODO comments.)
- **Duplicate message:** after the invite screen the list showed a second, generic "Invite sent / profile created" (even when nothing was sent). Removed; the invite screen says what happened.
- **Permissions only for the owner:** the Permissions button showed on profiles shared WITH the user, where they cannot change anything. It now shows only on profiles the user owns, is 44 px with a name ("Permissions for <name>").
- **Translated:** the whole screen was English only. 17 new keys x 5 languages, including relationship words (Mother, Father, Son, Daughter, Other, Self) that the invite screen can reuse. A relationship the app does not know is shown as stored. "Switched to ..." uses the existing translated message.
- The list puts the user's own profile first, then A to Z; cards are real buttons that say which one is selected; the active profile follows the selection live. Removed the unused demo data (Sarah / Mom / Jake).
- Tests: `profiles_screen_test.dart` (28: real list, no fake numbers, counts, unknown count, switching, active profile, owner-only Permissions, screen-reader state, load failure + retry, empty, no HIPAA text, unknown relationship, 5 languages x 320 / 390 / 768, large text). Full suite 3,105 pass. Not checked on the emulator.

## Profile - step 8b: Health Profile setup (2026-12-05)
- **Removing an allergy did nothing (real bug):** the screen loaded the allergies on file as chips, but tapping the chip's X only hid it; Continue never deleted it, so the allergy came back next time. Continue now saves the difference: new allergies are added, removed ones are deleted, the ones already on file are not added again.
- **Could wipe the saved conditions (real bug):** if the saved data could not be loaded (or Continue was tapped before it loaded) the screen still saved "conditions = what is ticked", i.e. an empty list, over the real one. Now Continue is off while loading, and when the load failed the screen says so with Try Again and saves nothing.
- **Wrong profile:** it read "the first profile the user belongs to", which could be one only shared with them. It now uses the user's own profile.
- **Hidden conditions:** a condition typed earlier was saved but never shown again (only six fixed cards). Saved conditions that are not ready-made cards now appear as cards, ticked, so they can be unticked.
- **Offline:** Continue waited on the server forever when offline ("Saving..." for ever). It now uses the same 3-second rule as the other saves ("Saved on this phone...") and goes on.
- **Raw errors removed:** "Failed to save: <exception>" and e.message are replaced by a plain, translated message.
- **Allergy field:** an empty or duplicate allergy did nothing silently. It now says why under the field; duplicates are found ignoring capitals, spaces and strength. Chips have a 44 px remove button with a name; the add button has a name. New allergies are saved with the careful defaults (severity high, kind other) and the screen says details can be set later on the Allergies screen.
- **Honest subtitle:** it said the profile "helps us run medication safety checks"; only allergies are used for that (conditions are only stored). It now says allergies are checked when you add a medicine.
- **Translated:** the screen and the shared setup header (step line "Step 1 of 3", Skip) were English only. 33 new keys x 5 languages, condition names included (the stored value stays the English name, as before). The header's Back is now a 44 px button with a name; the cards no longer overflow at large text (no fixed ratio). The "add condition" sheet no longer leaks its text controller.
- Data goes through `HealthProfileSource` (Firestore by default); allergies reuse the Allergies screen's source.
- Tests: `health_profile_screen_test.dart` (33: load shows what is on file, failed load saves nothing, no profile, save conditions, untick, add / remove / duplicate allergies, failed save + retry, offline, Skip, field errors, custom condition, semantics, translated header, 5 languages x 3 sizes, large text). Not checked on the emulator. Known limit: conditions are only stored on the profile and not used anywhere yet; the rules do not limit their number or length (the screen limits a name to 50 characters).

## Profile - step 8c: Notification setup (2026-12-05)
- **Untrue promises removed:** the list promised "Caregiver alerts when a family dose is missed" (this needs a server push the app does not have) and "Smart escalation after 10 min" (the repeat time is a setting, 10 minutes is only the default). It now lists only what the app does: dose reminders, refill alerts, reminders before doctor appointments (new in this release), and repeat reminders when you do not respond.
- **A refusal was ignored:** if the user refused the phone's permission the screen went on as if nothing had happened, so they started the app thinking reminders would work. Now, after a refusal, the screen stays and says "Notifications are off, so your reminders will not sound. You can turn them on later in your phone's settings." and offers Continue. When allowed it goes on by itself.
- Raw error text ("Permission setup failed: <exception>") replaced by a plain message; a second tap while the prompt is open does not ask twice. The old note "Enable anytime in Settings -> MedRemind" (a path that differs per phone) now says "in your phone's settings".
- Translated into 5 languages (11 new keys); Not now is a 48 px button; the decorative picture is hidden from screen readers; the yellow note follows right-to-left.
- Tests: `notification_setup_screen_test.dart` (23: what it promises, allowed, refused, failed + retry, Not now / Skip, double tap, 5 languages x 3 sizes, large text, French refusal at 320). Not checked on the emulator.
- Family setup (step 3 of the flow) is NOT done in this part: its "Send Invite" only shows "Invite sent" and sends nothing. The owner chose to build a real invite system (code / link), so Family setup will be rebuilt on it after the invite screens (8d-8f).

## Profile - step 8d: real invites (backend + Invite screen) (2026-12-05)
**Before:** "Invite sent to <email>" and "<Relationship> profile created" were shown, but nothing was sent or created: the invite was kept only in the phone's memory and lost when the app closed. The owner chose to build a real system. Spark cannot send emails / texts or run a server function, so an invite is a CODE.

**How it works now**
- The OWNER of a profile creates an invite: a 12-character code (no 0, 1, I, O; shown as ABCD-EFGH-JKMN) that names the profile and what the person may do (viewer, or caregiver with "add and change medicines" / "record doses"; "see health data" for either). It is valid for 7 days, for one person, and the owner can revoke it. The code is copied or shared with the phone's share sheet.
- The other person enters the code, sees what is offered and accepts (the screen for this, "Join with a code", is step 8f; until then the share text mentions it but the screen is not there yet).
- "Create a dependent profile" (a child or parent with no login) now really creates a profile owned by the user; it shows up in Profiles at once.

**Security rules (new, `firestore.rules`) - every case tested in `tests/firestore.rules.invites.test.js` (42 tests)**
- Only the profile's owner can create / revoke / delete invites; a viewer cannot be offered write permissions; the owner role cannot be offered; 30 days at most; the code format is checked.
- Anyone signed in who knows a code can read that ONE invite; nobody can list invites; the owner lists only their own.
- Accepting is one batch of three writes (invite -> accepted, a claim, the profile gains the person); each write checks the other two with `getAfter()`, so none can be done alone. The person gets EXACTLY what the invite offered (role, permissions, health access); an expired, revoked or already used invite fails; the inviter cannot accept their own; an invite of another profile cannot be used; one person at a time; 20 people at most; once joined, a person cannot raise their own role.
- All 485 rules tests (old and new) pass.

**Invite screen (rebuilt)**
- Only the owner sees the invite form; others are told why. Real error messages (no raw exceptions), a spinner, 44 px+ buttons, translated into 5 languages (40 new keys), "Open invites" list with Revoke (asks first), the code card with Copy and Share.
- Removed the fake in-memory invite store (`InvitesData`) and the "Managed by me" switch that did nothing.

**Not yet / owner decisions**
- Accepting (8f), changing / removing a member's permissions (8e) and Family setup on this system (8g).
- Invites are not limited to a paid plan yet; the plans page lists "Family & Caregiver Circle": decide if inviting needs the family plan.
- An invite whose creation timed out on a bad connection may still be created later; it is listed under Open invites and can be revoked.
- Tests: `family_invite_test.dart` (11) and `invite_member_screen_test.dart` (34). Full suite 3,200 pass. Not checked on the emulator.

## Profile - step 8f: Join with a code (2026-12-05)
- **The other end of an invite now exists.** Profiles has a new "Join with a code" card. The person types the code (capitals, spaces and dashes do not matter), the app looks it up and shows, BEFORE anything changes: who invited them, which profile, the role (Viewer / Caregiver) and the exact list of what they will be able to do (or "You will not be able to change anything" for a viewer), and the date it is valid until. "Accept and join" then puts them on the profile with exactly that and no more (the server rules enforce it; see step 8d).
- **Clear answers for every problem:** not a valid code, no such invite, already used, cancelled by the owner, expired, your own invite, a profile you are already on, a failed lookup, a refused join (the invite may have just been used, or the profile is full). No raw errors.
- After joining: "You joined <profile>'s profile", with "Open this profile" (selects it and returns to the app) or Done. The profile appears in the Profiles list by itself.
- **Old dead code removed:** the "Received Invites" screen (an email-invite design with no way to open it and no server rules or functions behind it), `core/caregiver/*` and `firebase_caregiver_repository.dart` were deleted; nothing used them.
- 28 new keys x 5 languages. Rules: 4 more tests (creating a dependent profile exactly as the app does, and inviting to it): 46 invite rules tests, all pass.
- Tests: `join_screen_test.dart` (34: shape of the code, every problem message, the offer for viewer and caregiver, accepting, a refused accept, Open / Done, 5 languages x 3 sizes, large text) + a Profiles test for the new card. Full suite 3,235 pass.
- NOT checked on a phone: the whole trip with two real accounts (create a code on one, join on the other). The rules and the screens are tested separately; a real two-account run is still to do.

## Profile - step 8e: Permissions (who has access) + Leave (2026-12-05)
**Before:** the Permissions screen was a design mock: a made-up caregiver "Mom" (linked 01 Sep 2026), four visibility switches (dose log, medication list, vitals, reports export) that the server never reads, a Save button that waited a fake second and said "Saved Successfully", "Revoke Access" that only showed a message, and "End-to-end encrypted caregiver link" (not true). Nothing was stored, and the server rules did not allow the owner to change anyone's access at all (that was left to a Cloud Function, which Spark does not have).

**Now it is real**
- **Rules (new `validOwnerMemberChange`):** the owner of a profile can change a member's role / permissions / health access and remove a member. Nobody can be ADDED this way (only invites add people), the owner cannot be removed or demoted, ownership cannot change, an unknown role is refused, and every health / role / permission entry must belong to a remaining member. 13 new rules tests; two old tests ("owner cannot modify roles / permissions directly") were rewritten to the new design; all 502 rules tests pass.
- **Who joined:** when someone joins, their name is stored on their claim (100 characters at most) so the owner can see WHO has access (names of other users are not readable otherwise). Rules + tests for it.
- **Screen:** lists the people who have access to the profile (name, role, a one-line summary of what they may do, join date), "Read-only" for a viewer with nothing else. Tap a person: choose Viewer or Caregiver, switch "add and change medicines", "record doses", "see health data", Save; or "Remove access" (asks first: they lose access at once, what they recorded stays). Only the owner sees it; nobody yet shows an "Invite someone" button; failures give plain translated messages. 25 new keys x 5 languages. The made-up data and the four unused switches are gone.
- **Leave a shared profile (new):** someone who joined a profile could never leave it. Profiles now shows a Leave button (44 px, named) on profiles shared with the user; it asks first, removes only their own access, and if it was the profile they were looking at it switches back to their own. 6 keys x 5 languages.
- Log lines no longer carry ids (the project's log-safety test caught one).
- Tests: `member_permissions_screen_test.dart` (31), 4 Leave tests in `profiles_screen_test.dart`, 13 rules tests. Full suite passes.
- NOT checked on a phone, and the "caregiver may log doses / edit medicines" rules were already tested in earlier steps (this step only changes who can change them).

## Profile - step 8g: Family setup (2026-12-05) - STEP 8 COMPLETE
- **The fake "Send Invite" is gone.** The third setup step had an email / phone box and a Send Invite button that only showed "Invite sent to <x>!" and sent nothing. It now has two honest choices that open the real screens: "Invite a caregiver or family member" (the Invite screen: the owner gets a code to give them) and "Join with a code". Both can also be done later from Profiles. "Finish setup" (or Skip in the header) ends the first-time setup and opens the app.
- Translated into 5 languages (5 new keys); the choices are 72 px buttons; the picture size follows the screen without overflowing; the decorative picture is hidden from screen readers.
- Tests: `family_setup_screen_test.dart` (20: nothing is promised that is not done, both choices, Finish / Skip, French step line, 5 languages x 3 sizes, large text). Full suite 3,290 pass.
- Step 8 as a whole: Profiles list (8a), Health profile (8b), Notification setup (8c), real invites (8d), Permissions + Leave (8e), Join with a code (8f), Family setup (8g). The whole trip with two real accounts on a phone has still NOT been run.

## Step 8 emulator check with TWO real accounts (2026-12-05)
Run on the Android emulator against the Firebase emulators (Auth + Firestore with the real security rules), with the app itself: two accounts created through the app's own sign-up (Owner One, Member Two).
- **Setup flow (8b, 8c, 8g):** the Health Profile screen saved "Diabetes" and an allergy ("Penicillin", severity high) to the owner's own profile; Notification setup and Family setup showed the new, true texts; the Family setup choices opened the real Invite and Join screens.
- **Invite (8d):** the owner created a Caregiver invite (record doses + see health data, relationship Mother): a real code appeared (e.g. PJJ7-PX5T-TJ5N); the stored invite matched exactly.
- **Join (8f):** the second account entered the code (lower case, dashes), saw exactly what was offered, accepted; the profile in Firestore then had the new member, role "caregiver", permissions {editMedications: false, logDoses: true}, health access, the invite "accepted" by that account, and a claim carrying the member's name. The shared profile showed up in the member's profile strip.
- **Permissions (8e):** the owner's Permissions screen listed the member by name with role, summary and join date; switching them to Viewer and health off was saved ("Access updated") and the stored roles / permissions / healthUids matched.
- **Leave (8e):** the member left; the profile in Firestore returned to the owner only (no role / permission entry left) and the member's app switched back to their own profile.

**Three real bugs found by this run and fixed**
1. *Leave was missing on a shared profile:* the owner's own ("self") profile, shared with a member, was treated as the member's own profile (shown as "Self", no Leave button). A profile now counts as "own" only when the signed-in user owns it; a shared one shows "Family member" and has Leave. (Unit tests for the mapping added.)
2. *Joining during the first-time setup sent the person back to Step 1:* "Open this profile" went back to the first screen, which was the setup. It now opens the app on the joined profile and counts the setup as done.
3. *The relationship chips on the Invite screen stretched to the full width of the row, one under the other* (a layout detail the widget tests did not show). They are compact again and wrap.

Not covered here: "Remove access" by the owner (rules + widget tests only), a reminder ringing, offline mode, other languages on the device. Note (not changed): the Home greeting names the profile being looked at ("Good Evening, Owner One" for the member), which is how Home worked before.

## Community - step 9a: Gate, Profile, Avatar (2026-12-05)
Community was already translated, tested at logic level and covered by server rules; this part is an audit plus the gaps it found.
- **The previous account's community data could stay in memory:** the community profile and the block list live in app-wide singletons and were never cleared at sign-out. The block list is only re-read when the community opens, and a failed read "leaves the list as it was", so a second account on the same phone could briefly be filtered by (or post as) the first one's data. Both are now cleared whenever the signed-in account changes or signs out (`CommunitySession.clear`, wired in `main.dart`).
- **No rules were shown when joining:** the create form only said the name is public. It now also shows the community rules (be kind, no medical advice, posts can be reported, moderators may remove what breaks the rules); 2 new keys x 5 languages.
- **Avatar picker:** the 12 avatars were plain taps (46 px, not announced). They are now 52 px buttons that say "Avatar 3" and whether they are selected.
- Failures to open the community or to check for moderator rights are now logged (never shown raw; the screen already showed a plain message with Try again).
- Tests: `community_gate_profile_screens_test.dart` (the rules note, no repeat when editing, avatar semantics and size, failed save keeps the text, cannot-open message, the sign-out clearing, 5 languages x 320 / 390 / 768, large text); the 24 existing profile tests still pass. Full suite passes.
- Not checked on the emulator in this part; the whole community will be run with two accounts in 9d.

## Community - step 9b: Groups, feed, post card, new post (2026-12-07)
- **A post with no answer was called "could not save":** offline, Firestore may keep the write on the phone and send it later, so trying again could post twice. A new post now says it could not be confirmed and to check the group first.
- **False "No posts in this group yet":** it could show while more pages were still loading or after loading them failed (blocked authors). The empty text now appears only when nothing more can be loaded, and says so when everything is from blocked people.
- **A failed pull-to-refresh was silent;** it now says the older posts are being shown. A "Load more" button covers lists too short to scroll.
- **Leaving the post editor lost the text without asking;** it now asks.
- "1 votes" fixed (plural forms, 5 languages); vote/save buttons back to full size; the "..." menu has a name; "Groups" is a heading.
- Tests: `community_feed_screens_test.dart` (unconfirmed post, discard question, failed refresh, plurals, 5 languages x 320 / 390 / 768 + large text). Full suite passes.
- Not checked on the emulator (planned in 9d). Not changed: a vote or save made offline can show "could not update" and still be sent later.

## Community - step 9c: Post, comments, saved, blocked (2026-12-07)
- **Blocked people could say "You have not blocked anyone" when the list could not be read;** it now shows the error with Try again.
- **Comment input jumped too high with the keyboard** (keyboard height added twice, found by reading the code).
- **Editing a comment lost the new text** when it was refused or failed; the dialog now stays open with the message.
- A comment with no answer is called unconfirmed (it may be sent later), not "could not save". Leaving with a half-written comment asks first.
- No false "No comments yet" / "no saved posts" while more can load; all-blocked has its own text; "Load more" buttons; a failed reload says so; a stale "loading more" can no longer stay stuck.
- Saved list reloads after returning from a post. A deleted or hidden post now also refreshes the list behind it.
- Overflow fixes: Blocked row and comment header at 320 px with large text. Menus have a name; the comments count is a heading.
- Tests: `community_post_screens_test.dart` (unconfirmed comment, discard question, unread block list, 5 languages x 320 / 390 / 768 + large text). Full suite passes.
- Not checked on the emulator (planned in 9d).

## Community - step 9d: Moderation, safety dialogs, two-account emulator check (2026-12-07)
- "Dismiss reports" removed the reports at one tap with no way back; it now asks, and warns when the post is hidden (without a report it cannot be shown again from this screen).
- "All clear" only when nothing more can be loaded; "Load more" button; failed refresh says so; stale "loading more" cannot stick; buttons are off while an action runs.
- Report, block, warning, discard and moderation dialogs scroll with large text; the report card header wraps.
- Tests: confirm/cancel for dismiss, hidden-post warning, moderation layout in 5 languages x 320 / 390 / 768 + large text. Full suite passes.
- **Emulator, two accounts:** profile, post (discard question), comment (input sits right above the keyboard), upvote, save, report, moderator hide, dismiss question, saved list showing the hidden post as unavailable, show again, "All clear", block, unblock. The hidden-post warning was added after the run (widget test only).
- Not checked on the device: offline behaviour, moderator delete, comment edit/report, other languages, a non-moderator not seeing hidden posts.
- Noted for step 10: an account whose `users/{uid}` document is missing (made outside the app) cannot log in and only sees "Something went wrong".

## Auth and onboarding - step 10a: Splash, welcome slides (2026-12-07)
- A signed-out person saw the welcome slides and Create Account again every time. Now: first time on the phone slides then Create Account; after that Log In (`WelcomeSeen`, `signedOutStart`), also after declining new legal terms.
- Splash and the four slides were English only; now in 5 languages. Slide texts were shortened and reworded.
- Slides: text scrolls when it does not fit, the arrow and Skip follow the text direction, Skip is 45 px, the page dots are a labelled marker (no longer tiny tap targets). Splash scrolls when it does not fit.
- Removed the unused `create_account_screen.dart` (its Create Account button did nothing) and Roman-Urdu comments in these files.
- Tests: `welcome_screens_test.dart`. Full suite passes.
- Not checked on the emulator (planned in 10e).

## Auth and onboarding - step 10b: Sign-up (2026-12-07)
- **Half-made accounts:** if anything failed after Firebase created the account (verification e-mail, database write, offline), sign-up said it failed, a retry said "e-mail already in use", and log-in could end in "Something went wrong". Now the account counts as created, the other steps are best effort with a 15 s limit (`finishNewAccount`), and a missing `users` document is created at the next sign-in or app start. That repaired document records no legal acceptance, so the app asks for it.
- A verification e-mail that could not be sent now says so and points to Log In.
- Name (100) and e-mail (254) fields have limits; the terms checkbox has a spoken label; Roman-Urdu comments removed.
- Tests: `account_setup_test.dart`. Full suite passes.
- The repair at sign-in is not yet tried against the emulator (10e).

## Auth and onboarding - step 10c: Log In and e-mail verification (2026-12-07)
- A sign-in that failed after Firebase accepted the password (profile could not be loaded, no connection) showed an error but left the person signed in. Now it signs out again, gives up after 20 s and reports no connection as such.
- A restored session of a password account with an unverified e-mail no longer opens the app.
- Resend verification: always signs out again (also on failure), cannot be started twice, Log In is disabled meanwhile.
- After log-in no earlier screen (Sign Up) stays underneath. E-mail field limited to 254.
- Tests added to `account_setup_test.dart`. Full suite passes.
- Not checked on the emulator; the resend busy state and the new navigation have no test of their own. Google sign-in has code but no button.

## Auth and onboarding - step 10d: password reset, terms consent, blocked screens (2026-12-07)
- Maintenance "Try again" could answer from the one-hour cache; it now asks the server, and says so when nothing changed.
- Update screen: a store that cannot be opened is reported (iOS has no App Store id yet), and there is a "Try again". Both blocked screens scroll with large text.
- Removed the claim that an update is needed "to keep your reminders safe and accurate". Consent screen no longer says the terms were updated (it is also shown to people who never accepted).
- Consent offline: after 10 s the person goes on (the write is queued) instead of "could not save".
- Password reset: 20 s limit, e-mail limited to 254. Roman-Urdu comments removed from Remote Config service.
- Tests: `gate_screens_test.dart`. Full suite passes. Not checked on the emulator; the forced Remote Config fetch has no test.

## Auth and onboarding - step 10e: emulator check and clean-up (2026-12-07)
- Checked on the Android emulator (English): welcome slides and Skip, sign-up, log-in refused while unverified, repair of a deleted `users` document, terms consent, setup steps, Home, log-out, password reset, restart opens Log In.
- Fixed: after log-out the status-bar icons were white on the light Log In screen (Log In, Sign Up and consent now set dark icons).
- Removed 19 unused `alert*` / `perm*` translation keys; no untranslated messages are reported now. Full suite passes.
- Seen, not changed: Terms and Privacy still show "not available yet" until real addresses are set.
- Not checked on device: resend e-mail, opening the reset link, update/maintenance screens, offline, other languages.

## AI assistant - step 11a: consent and entry (2026-12-07)
- The consent screen said questions and a medicine summary are sent to an AI service; none exists. It now states only what happens (chats saved in the account, medicine name sent to openFDA) and promises to ask again before AI answers are added (`AiConsentController.askAgainBefore`). Settings subtitle updated.
- A second tap while consent is being checked no longer opens the assistant twice.
- The consent screen scrolls as one page (buttons follow the text), checked in 5 languages at 320/390/768 and large text.
- `ai_assistant_enabled` is deliberately not wired: there is no AI backend to switch off; noted on `AiChatBackend` for when one is added.
- Full suite passes. Not checked on the emulator (11e).

## AI assistant - step 11b: chat screen (2026-12-07)
- Opening another chat while an answer was being made put the answer into that chat. Each question now keeps its own conversation.
- Offline the reply waited for the history write and could spin forever; saving now runs on its own, in order.
- A chat that could not be opened no longer keeps the previous messages or receives new ones.
- Typed text is kept while an answer is being made; send, back and suggestion buttons are real buttons with labels.
- FDA answers have translated section titles and say that the label text is in English.
- Layout checked in 5 languages at 320/390/768 and large text. Full suite passes. Not checked on the emulator (11e).

## AI assistant - step 11c: chat history (2026-12-07)
- Offline with nothing stored on the phone the list said there were no conversations; it now says it could not load (`ChatRepository`, also for messages).
- Delete: busy row, 15 s limit and an honest "could not confirm" message; list loading also has the limit.
- Deleting the chat that is open behind the history now starts a new chat there.
- Large text: no fixed heights, scrolling dialog; back tooltip. Layout checked in 5 languages.
- Full suite passes. Not checked on the emulator; the offline cache check has no test of its own. Only the newest 50 chats are listed.

## AI assistant - step 11d: safety rules and label answers (2026-12-07)
- A probe showed the emergency check missed many everyday phrasings in all five languages (e.g. "my chest hurts", "I cant breathe", "ataque al corazón", "je veux mourir"). Added patterns and matching without accents, apostrophes, Arabic hamza marks and Hindi nukta; 30 phrases are now tests.
- With one medicine on the list, a question naming another medicine showed the listed one's label without saying so. The answer now says which medicine it is about.
- The check is a keyword net and cannot be complete. It also errs on the safe side: "can metformin cause a stroke?" gets the emergency message.
- Dose-change and diagnosis rules were not probed. Phrases need review by native speakers and a clinician. Full suite passes.

## AI assistant - step 11e: emulator check (2026-12-07)
- Checked on the Android emulator (English): consent text and agree, an emergency phrase, a suggested question answered from the live openFDA label with source, history, deleting the open chat (a new chat appears).
- Fixed: "Not now" and the delete dialog used the default purple theme colours (not re-checked on the device).
- Seen, not changed: the label excerpt is raw FDA text (manufacturer phone numbers, section numbers) and is cut after about 700 characters.
- Not checked on device: other languages, offline.

## Core services - step 12a: dose reminders (2026-12-07)
- Offline, steps that write to Firestore get no answer: rescheduling could hang for good, and a queued notification tap could keep the app from starting. Every step now has a limit and the replay no longer blocks startup.
- A change made while reminders were being rescheduled was lost; one more run now follows.
- Taps made by the notification background process could be missed or overwritten; the queue is re-read from disk.
- Signing out (and account deletion) left the account's reminders ringing; they are now cancelled and the log-out dialog says so. An expired session does not cancel them.
- Skip from a notification recorded the reason "forgot" that nobody chose; no reason is recorded now.
- Taken / Skip / Snooze and the channel name are translated and follow a language change.
- Tests: `reminder_reliability_test.dart`. Full suite passes. Not checked on a device (12e); the scheduler itself and the sign-out cancel have no direct test.
- Open, not changed: only the profile being viewed gets alarms; alarms cover about two days, so an app left unopened stops reminding.

## Core services - step 12b: appointment reminders and push (2026-12-07)
- The notification setup screen promised refill alerts; no refill notification exists (low stock shows inside the app only). Claim removed.
- One appointment reminder the phone refused cancelled the rest; each is now set on its own, and "failed" is reported only when none could be set.
- Signing out left this phone's push token on the account; it is removed (3 s limit). The saved app version is the real one.
- Appointment channel names were already translated.
- Full suite passes. Token removal has no test; nothing checked on a device. A new sign-in registers the token again only at the next app start.
- Owner decision pending: plan screens still sell "caregiver alerts" and "refill alerts", which do not exist as notifications.

## Core services - step 12c: app lock, sign-out, account deletion (2026-12-07)
- After sign-out the selected profile (name, picture) and the deletion status stayed for the next account. Forgotten when the account leaves or changes.
- Lock screen scrolls at large text; the covered screens are no longer read by screen readers or focusable.
- Deletion screen: 20 s limit per server step (offline it spun for ever); an unexpected error offers Try Again.
- If the data is deleted but the sign-in cannot be removed, the app now says so instead of finishing as if done.
- Deletion also removes the family invitations the person made and their join records.
- "Log In Again" signs out the normal way (reminders cancelled, push token removed).
- Tests added; full suite passes. The new deletions were checked against the rules by reading only, not run on the emulator.
- Not changed: support tickets cannot be deleted by the app (rules); community posts stay by design; app content shows in the recent-apps preview.

## Core services - step 12d: camera, scan, photo, health sync, settings sync (2026-12-07)
- The full text read from a prescription was printed to the log. Removed.
- A reading or gallery failure looked like "no text" or "cancelled"; the error is shown now.
- The camera's original picture stayed in temporary storage after a scan; deleted. Unused capture methods removed.
- Camera access refused: the scan screen says so and (Android) opens the app's settings.
- Profile photo sheet was English only; translated, scrolls, and says when access was refused.
- Health sync: 30 s limit, so offline it no longer spins for ever.
- Language and accessibility settings: syncing is retried when the connection returns.
- Tests added; full suite passes. Not device-checked; the settings retry has no test.

## Core services - step 12e: emulator check (2026-12-07)
- Worked on the emulator: a dose reminder rang; its Taken button was applied when the app was opened; reminders were still set after a restart; app lock on a cold start and unlock; camera refused screen and Open settings; account deletion with invitations and a shared profile.
- Fixed: the app was named med_remind_app (Android) / Med Remind App (iOS), now MedRemind; "From a label scan" shown after Enter manually (and typed fields could be cleared); READY badge without camera access; unreadable status bar icons on the lock screen. These fixes were not re-checked on the emulator.
- Seen once, not reproduced in two more runs: the first deletion attempt failed on the profile record (rules error on a record already gone, just after a restart); Try Again finished it.
- Open: launcher icon is the Flutter default; a dose marked from a notification is stamped with the time the app is opened; Skip and Snooze buttons and battery savers not checked.

## Data layer - step 13a: doses, stock, medicine edits (2026-12-07)
- A dose marked from a notification now keeps the time of the tap, not the time the app was opened.
- Logging an already logged dose does nothing (it took the stock twice).
- Stock: lowered only when a count was entered and the amount is whole (before, an empty count could go negative). Undo puts back what that dose took. A stock failure no longer reports the dose as not logged.
- Editing a medicine's name, amount, unit or taper steps remakes the upcoming doses (they kept the old values).
- Tests added; full suite passes. Not run on the emulator. Fractional doses are not counted in stock.

## Data layer - step 13b: account, profile, family and settings data (2026-12-07)
- Language/accessibility sync: a failed read looked like "nothing saved", so this phone's values could overwrite the saved ones. A failed read is an error now.
- A slow invite was retried with a new code, which could create two invites.
- Removing a family member also removes the name they joined with.
- Removed unused code: an account delete that left health data behind, and five unused repository files.
- Developer notes in the profile files rewritten in English.
- Full suite passes. No new tests (these paths need a server) and not run on the emulator.
- Open: a dependent profile created on a very slow connection can be created twice if retried.

## Data layer - step 13c: health records (2026-12-07)

- Pharmacy: the save and the primary choice are one write. Before, a save waiting
  for the connection could lose the choice or leave two primary pharmacies.
- Stock: a taken dose takes at most what is left, so the count does not go below zero.
- Removed unused methods (allergy create/update/delete, pharmacy get/delete, open
  doctor notes list, linked medicine count) and fixed misplaced doc comments.
- Tests: 3,595 pass, 2 skipped. Not checked on the emulator (13e).
- Open: after a plan ends, deleting a doctor who has appointments is refused by the
  rules; a caregiver sees "remove allergy" although only the owner may; a vital
  saved offline gets its daily summary only if the app stays open until it syncs.

## Data layer - step 13d: community, chat, subscription, support (2026-12-07)

- Subscription: purchase and restore now tell RevenueCat which account is signed in.
  Before, a purchase went to an anonymous id.
- Restore: a failure (offline, store error) is no longer shown as "no purchases found".
- Chat: offline, every message is queued, not only the first thread write.
- Community and support: read, no change.
- Tests: 3,596 pass, 2 skipped. Not checked on the emulator or against a store.
- BLOCKER before selling: nothing in this repository writes customers/{uid}
  (functions/ has no RevenueCat code; the app may not write it). Unless a webhook
  or extension was set up outside the repository, a buyer pays and stays free.
  Do not ship a REVENUECAT_API_KEY until this exists.

## Data layer - step 13e: emulator check (2026-12-07)

- Passed on the Android emulator with the Firebase emulators: dose Taken lowers the
  stock (3 to 1), a dose never takes more than is left (1 to 0), Undo puts it back;
  pharmacy saved offline as primary survived closing the app and left one primary;
  offline chat (4 messages) synced after closing the app; a blood pressure reading
  and its daily summary were written.
- Fixed: on the offline bar the clock and battery were white on pale yellow.
- Tests: 3,597 pass, 2 skipped.
- Not checked: purchases and restore (no store), doctors, appointments, doctor
  notes, allergies, symptoms, community, support; a vital saved offline; iOS.
- The Pro check was switched off with the debug-only PRO_DEBUG_UNLOCK define.

## Shared widgets and config - step 14a: shared widgets (2026-12-07)

- Settings switches: 48x48 touch area (was 44x24) and read out with their name.
- Password eye has a translated tooltip; the bordered text field grows with large text.
- Read-only plan banner is a real button (48px, 12pt text); loading rows are announced.
- The sign-in-again button no longer defaults to "Try again".
- Removed the unused social button, Roman-Urdu / TODO comments; photo errors log only
  the error type.
- Tests: 3,601 pass, 2 skipped. Not checked on the emulator (14d).

## Shared widgets and config - step 14b: main, config, dead code (2026-12-07)

- Removed unused code: the local Drift database and its packages (drift, drift_dev,
  sqlite3_flutter_libs, build_runner), two old repositories, the unused theme file and
  the made-up demo dose history in calendar_data.
- Comments in colours, controllers, shell, member and settings data are in English.
- Analyzer: 34 notes down to 1 (a deprecated call in one test).
- Fixed a mistake from 13c: createAllergy, deleteAllergy, linkedMedicationCount and
  listOpen are used by integration_test and are back. The integration tests now
  analyze cleanly again; they were NOT run.
- Tests: 3,601 pass, 2 skipped. Debug APK builds. Not run on the emulator (14d).

## Medicine alarm - step A1: full-screen alarm request (2026-12-08)

- Dose reminders use a new 'dose_alarms' channel: phone's alarm tone on the alarm
  volume, alarm category, full-screen request (USE_FULL_SCREEN_INTENT).
- Over a locked screen MainActivity shows a plain cover (5 languages, no medicine or
  profile data) until the phone is unlocked.
- Not yet: looping sound and auto stop (A2), alarm screen (B), asking for the
  Android 14+ full-screen permission and the alarm/notification choice (C).
- Tests: 3,604 pass, 2 skipped. Debug APK builds. NOT run on emulator or phone (A3).

## Medicine alarm - step A2: repeating sound and auto stop (2026-12-08)

- The alarm tone repeats until answered and stops after 2 minutes; a silent
  reminder with the same buttons then stays (until the next repeat, if any).
- Taken / Skip / Snooze (notification or in the app) removes the ringing alarm;
  'Open' on the lock screen cover silences it.
- Android keeps 100 alarms plus 100 follow-ups (was 200 alarms).
- Tests: 3,608 pass, 2 skipped. Debug APK builds. NOT run on emulator or phone (A3);
  integration tests not run.

## Medicine alarm - step A3: emulator check (2026-12-08)

- Passed on Android 15 emulator: screen off, app killed + swipe lock (cover, sound,
  Open silences), app open (heads-up), 2 minute stop with silent follow-up, Taken in
  the app, Taken on the notification with the app closed (applied on next open).
- Fixed: Taken/Skip/Snooze on the notification while the app was open was only
  recorded after leaving and returning.
- OPEN BUG (older): snooze sets missDeadline = snoozedUntil, so opening the app when
  the snoozed alarm rings marks the dose missed at once (seen with seeded data).
- Not checked: PIN lock, Android 14+ permission refused, reboot, Do Not Disturb,
  real phone, audible sound (only the system audio state), integration tests.
- Tests: 3,609 pass, 2 skipped.

## Snooze no longer makes a dose missed at once (2026-12-08)

- After snooze the person keeps the same time to answer, counted from the new
  reminder, up to 2h after the dose time; always at least 10 minutes after it
  (so a very late snooze can pass the 2h limit by that much); never earlier than before.
- Tests: 3,614 pass, 2 skipped. Not re-checked on the emulator; integration tests not run.

## Medicine alarm - step B1: alarm screen (2026-12-08)

- New DoseAlarmScreen: time, medicine, dose, Taken / Snooze / Skip per due dose,
  names hidden by the lock screen setting, failed save stays on screen; 5 languages.
- Not yet connected to the alarm (B2), so it cannot be reached in the app.
- Tests: 3,620 pass, 2 skipped. Not seen on emulator or phone (B3).

## Medicine alarm - step B2: screen connected to the alarm (2026-12-08)

- An alarm or a tapped dose reminder shows DoseAlarmScreen with every dose whose
  reminder is on screen; the rest of the app is not painted, focusable or read out.
- Taken / Snooze / Skip work without the PIN (user's choice), through the same queue
  as the notification buttons (works offline). A locked phone then returns to its
  lock screen; 'Open the app' needs the unlock to succeed.
- The notification payload now carries medicine name, dose, time and the hide setting.
- No fingerprint prompt over an alarm.
- Tests: 3,625 pass, 2 skipped. Debug APK builds. NOT run on emulator or phone (B3).

## Medicine alarm - step B3: emulator check of the alarm screen (2026-12-08)

- Fixed: only one of two doses showed (Android returns no payload for notifications on
  screen; now remembered by id); Back closed the alarm; the screen slept after a few
  seconds on the lock screen; link colour.
- Passed on Android 15 emulator, swipe lock: app closed and app in background, two
  doses, Taken + Snooze + Skip recorded, lock screen returns, 'Open the app', app
  usable afterwards; unlocked: tap the reminder, Taken. New snooze deadline seen (+60 min).
- Not checked: PIN/fingerprint lock, app lock on, TalkBack, offline answer, other
  languages on device, reboot, Android 14+ permission refused, real phone.
- Tests: 3,626 pass, 2 skipped; integration tests not run.

## Medicine alarm - step C1: alarm or notification only (2026-12-08)

- Settings > Notifications (Android): 'Alarm' (default) or 'Notification only', kept on
  this phone, saved at once; 'Send a test' rings in 10 seconds and records nothing.
- Seen on the emulator: both modes post on their own channel, Taken stops the test.
- Not checked: test over the lock screen, notification-only dose when it falls due,
  other languages on device. Tests: 3,630 pass, 2 skipped.

## Medicine alarm - step C2: phone permissions (2026-12-08)

- 'Make reminders reliable' now also checks Android 14+ full-screen notifications (only
  when reminders are set to Alarm) and opens that system page; updates when the choice
  changes. 'All set' no longer promises that reminders will ring on time; buttons use
  the app colour.
- Seen on the emulator: refused permission listed, Allow opens the page, list updates.
- Not checked: alarm behaviour with the permission refused, a muted alarm channel is
  not detected, vendor battery pages. Tests: 3,633 pass, 2 skipped.

## Medicine alarm - step C3: everyone's reminders, 7 days (2026-12-08)

- Every profile the account made rings on this phone; a shared profile only when
  switched on under Settings > Notifications (and only with permission to log doses).
- 7 days ahead (was 48 h); repeats for the first 48 h; Android cap 300.
- The person's name is on the notification and alarm when more than one person rings,
  also with medicine names hidden. A profile that cannot be read keeps its alarms.
- Emulator: non-selected own profile rang with its name; shared 'Mum' after switching
  on, Taken recorded.
- Not checked: offline, reboot, many medicines (speed), appointment reminders still
  follow the selected profile. Cold start over the lock screen showed black for several
  seconds on the emulator. Tests: 3,640 pass, 2 skipped; integration tests not run.

## Medicine alarm - step C4: restart, offline, permissions checked (2026-12-09)

- No code change; emulator checks only (Android 15 emulator, test account).
- Phone restart: all 8 waiting alarms were back after boot and the reminder rang with the app closed.
- Offline (airplane mode, server unreachable, app force-stopped): app reopened and set 9 alarms for 2 profiles from saved data;
  Taken tapped offline was kept, and reached the server once back online.
- Exact-alarm permission refused: app fell back to approximate timing and shows the red warning card; reminder still rang (a few minutes late is allowed by Android).
- Notifications refused: no crash; onboarding says reminders will not sound; Home shows 'Reminders may not ring on time'.
- Not checked: real phone, vendor battery savers, PIN/fingerprint lock, TalkBack, exact lateness of approximate alarms.
  The emulator hung (not responding) while starting under heavy load; not seen on earlier runs, to watch on a real phone.

## Medicine alarm - step D (emulator part): PIN lock and two doses (2026-12-09)

- Alarm over a PIN-locked screen: opens, Taken works, phone goes back to the PIN lock screen.
- Bug found and fixed: when the app was opened by an alarm, a second dose that rang later was sometimes not added to the alarm screen
  (the 3-second look-for-more timer was not started when the launching alarm was already shown during start-up). Failed 3 of 4 runs before,
  worked in 2 of 2 runs after. Fix: start the watcher right after it is registered (reminder_scheduler.dart).
- Not checked: Do Not Disturb, other languages on the alarm screen, real phone. Tests: 3,640 pass.

## Medicine alarm - step D (emulator part 2): Do Not Disturb, Arabic, Hindi (2026-12-09)

- Arabic and Hindi: alarm screen and notification buttons in the right language, Arabic right-to-left, two doses shown (also confirms the second-dose fix).
- Do Not Disturb 'priority' (default): alarm opened and the alarm sound played.
- Do Not Disturb 'total silence': the reminder is posted but the phone stays dark and silent (Android blocks alarms in that mode). The app does not warn about it yet.
- Not checked: real phone, vendor battery savers, Spanish and French on the alarm screen.

## Medicine alarm - Total silence warning (2026-12-09)

- When Do Not Disturb is on 'Total silence' (Android then blocks alarms and notifications) the reminder card turns red and the setup sheet
  shows 'Do Not Disturb: Total silence' with an Open settings button that opens the phone's Do Not Disturb page. It clears itself when the person comes back.
- Android only; the app cannot change this setting itself. Translated in en/es/fr/ar/hi (Spanish, French, Arabic, Hindi wording not reviewed by a native speaker).
- Emulator: red card and row shown, settings page opened, row gone after turning it off. Tests: 3,643 pass, 2 skipped.

## Medicine alarm - opens over the app in use (2026-12-09)

- New permission step 'Show over other apps' (Display over other apps) in the reminder setup sheet; only when reminders are set to Alarm.
- Each ringing dose gets a second exact alarm (AlarmLaunch.kt) that opens the alarm screen at that minute even while another app is in front;
  after Taken/Skip/Snooze the phone goes back to that app. Kept in step by the Dart side, restored after a restart, skipped when the dose was already answered,
  the style is notification only, the permission is off, or the alarm is more than 5 minutes late. A one-pixel overlay is shown for 3 s so Android 15 allows the start.
- Emulator (Android 15): without the permission only the popup; with it the alarm screen opened over Settings, also when the app was closed and after a restart; locked phone still works and returns to the lock screen.
- Not checked: real phone; Xiaomi/Oppo/Vivo 'pop-up from background' switches (separate maker permission, may still block it); Play Store review of the permission; Spanish/French/Arabic/Hindi wording not reviewed by a native speaker. Tests: 3,648 pass.

## Xiaomi lock screen step (2026-12-09)

- Real-phone finding: alarm screen opened over the lock screen on an Oppo (Android 11) but not on a Xiaomi (Android 15).
- New setup-sheet line for Xiaomi, Redmi and Poco: 'Xiaomi: lock screen and pop-ups' with an Open settings button that opens Xiaomi's Other permissions page of the app
  (Show on Lock screen, Display pop-up windows while running in the background); falls back to the app's settings page. These switches cannot be read back,
  so the line stays until the person has opened the page once; until then the reminder card shows.
- Not checked on a Xiaomi (none available): whether the page opens on HyperOS 2, and whether the alarm then opens on the lock screen. Emulator: builds, other phones do not see the line. Tests: 3,651 pass.

## New logo on every screen (2026-12-09)

- Audit: the old shield logo (med_reminder_logo.png) was still used on 7 screens: Create account, Log in, Reset password, onboarding top pill and header, About (header and card).
- All now use the new BrandLogo (SVG), with rounded corners where it sits on a coloured surface. No reference to the old file is left in lib or test.
- Checked on the emulator: onboarding, Create account, Log in. Not looked at: Reset password and About (need a flow / login). Not changed: Android launcher icon and splash (already new).
- Tests: 3,651 pass.

## Verify-email screen after Create Account (2026-12-10)

- Before: after sign-up the app went straight to Log In with a short pop-up about the link, which people missed.
- Now: a 'Verify your email' screen shows the address, a spam hint, 'I have verified', 'Send the link again' (60 s wait) and 'Back to Log In'.
  It checks by itself every 6 s and when the app comes back from the mail app; once verified it goes to Log In with 'Email verified. Log in to continue.'
  The check signs in for a moment and out again (AuthRepository.isEmailVerified); the password is only kept in that screen. Phone back goes to Log In.
- If the first e-mail could not be sent, the screen says so and the resend button is open at once. Old snack-bar strings signupCreated/signupCreatedNoEmail removed.
- Emulator: the screen appears after Create Account. NOT seen on the emulator: the automatic move to Log In after verifying (emulator stopped when the computer slept); covered by widget tests only.
- Tests: 3,665 pass (14 new).

## Language chip on Create Account (2026-12-10)

- New LanguageChip (flag + code, e.g. EN) at the top right of Create Account; it opens a sheet with all five languages (flag, native name, tick on the current one).
- Choosing one applies it at once to the whole app through LocaleController (same as Settings > Language), Arabic turns right-to-left, and it is kept on the phone.
  For a new account the chosen language is copied to the server at the first sign-in (preferences sync seeds a non-default local value).
- Emulator: chip, sheet, Arabic on Create Account and Log In, still Arabic after an app restart. Not checked: the server copy after the first sign-in on a device.
- Tests: 3,671 pass (6 new).

## Continue with Google on Create Account and Log In (2026-12-10)

- 'Continue with Google' button (same size as the main button, with an 'or' line) on Create Account and on Log In. Apple is not offered (Android first).
- Create Account: the button waits for the Terms / Privacy box, like Create Account; the acceptance is saved with the new account.
  Log In: a first Google sign-in saves no acceptance, so the consent screen comes first. A new Google account gets the first-time setup; an existing one goes Home.
- AuthRepository.signInWithGoogle: a closed chooser is its own code (no message shown), steps after Firebase run in completeSignIn (signed out of Google and Firebase on failure), Google chooser errors become plain messages.
- Firebase (medapp-staging): this computer's debug SHA-1 is in google-services.json. NOT checked: Google provider switched on in the console, a real Google sign-in on a phone, Play signing SHA-1 for a store build.
- Tests: 3,679 pass (8 new). Login test helper now waits for the scroll before tapping (landscape was flaky with the taller page).

## Language picked before sign-in is kept (2026-12-10)

- Bug (seen on a phone): Hindi picked on Create Account, then Log In, and Home was English: at sign-in the preferences sync took the account's saved language from the server.
- Now a language picked on a signed-out screen is marked (LocaleController.chooseBeforeSignIn); at sign-in it wins over the server and is written to the server (AppPreferences.atSignIn). The mark is cleared only once the server has it.
- Other preferences still come from the server. Changing the language in Settings while signed in is unchanged.
- Not checked on a phone or the emulator yet. Tests: 3,683 pass (4 new).

## 2026-12-10 - Family sharing: viewer rights, shared photo, join notice

- Viewers (and caregivers without a right) no longer see Add / Edit / Discontinue / Taken / Skip / Snooze; every write action checks `ProfileAccessController` first (same rules as firestore.rules) and says "You can view this profile, but not change it." Nothing is written locally, so nothing looks saved for a moment.
- Profile photo: a 160 px JPEG copy (`avatarThumb`, data URI, <= 60 KB by rule) is saved with the profile, so members on other phones see it. Rules allow `avatarThumb` for the owner only.
- Owner's app notices new members (`FamilyJoinWatcher`, local notification "Ali joined Mother's profile") and the Profiles card shows "Shared with N people".
- New keys in en/es/fr/ar/hi. Tests: profile_access, profile_photo_sync, family_join_watcher, 4 new rules tests (506 rules tests pass).
- Needs: `firebase deploy --only firestore:rules` on staging/production for the photo copy.

## 2026-12-10 - Shared profile: own name, small avatar, Done colour

- On someone else's shared profile, Home's greeting and the Settings account card use the signed-in person's own name (was the owner's); the account card shows their own picture, not the owner's (`accountNameFor`).
- The small avatars (app bars, Home) use the profile's shared picture copy when this phone has no file (`ProfileController.sharedThumb`, fed by `ProfileAccessController`).
- Join screen "Done" uses the app colour (was purple).
- Checked on the emulator with owner + viewer accounts. Full suite 3706 pass.

## 2026-12-10 - Add Medication details: new design

- New look for the details step (navy header with step bar, "Medication details"): name with scan/search icons, strength as amount + unit (menu and chips), form tiles with photos, pill colour, dose, stock, instructions, a safety-check note and one "Continue to Schedule" button (opens the schedule, then saves; "Save medicine" once a schedule is set).
- Catalog badge and "Matches the medicine catalog / Also known as ..." only when the medicine really came from the catalog and its name was not changed. No "Save as Draft" (there is no draft system).
- New optional `color` on medications (white/yellow/pink/blue/orange/red/green), kept on edit, checked by the rules (`validPillColor`), shown as a dot on the Meds list card.
- After saving, the Add screen closes too (also when the save was only queued), back to where the person started.
- Keys in en/es/fr/ar/hi; tests: add_medication_details_test, updated manual/form/add screen tests, rules test for the colour. Full suite 3719 pass.
- Needs: deploy firestore rules (colour) to staging, then production.

## 2026-12-10 - Schedule: simple time wheel, tap a time to change it

- Add Time opens a bottom sheet with an hour/minute scroll wheel (every minute, 12/24 h as the phone) instead of the clock face (`time_wheel_sheet.dart`).
- Tapping an added time opens the wheel at that time ("Change time") and replaces it (sorted, no repeats); also for tapering step times. Hint "Tap a time to change it." in en/es/fr/ar/hi.
- Tests updated/added in schedule_picker_screen_test; emulator-checked (one-minute step, edit in place). Full suite 3723 pass.

## 2026-12-10 - One header colour everywhere (Home's)

- App theme: every AppBar uses the Home header colour (headerDark) with white text/icons; the white app bars (medicine detail, edit medicine, schedule) and the white interaction-warning and medicine-search headers now use it too.
- Navy (#053F5C) headers switched to headerDark: Reports, PDF viewer, Allergies, Add allergy, Member permissions, Account, AI consent/chat/history, all Community screens, Streaks, Add Medication details.
- Emulator-checked Home, Meds, Reports, medicine detail, Allergies. Full suite 3723 pass.

## 2026-12-10 - Reminder setup sheet no longer opens on every start

- The "Make reminders reliable" sheet opened by itself on each app start while any step was missing, e.g. full-screen alarm on phones (Xiaomi) where it stays off. Now it opens by itself only for a missing step it has not shown before (stored in prefs `reminder_setup_prompted_v1`); reminders that cannot ring at all (notifications off / total silence) still open it. The Home card keeps offering "Fix now".
- Test added; full suite 3724 pass. Not checked on the Xiaomi phone.

## 2026-12-10 - The medicine alarm plays its own sound (rings in silent mode)

- Why: the alarm sound came from the notification; Xiaomi and some other phones mute every notification sound in silent mode, alarm-usage ones too.
- New `AlarmSoundService` (Android foreground service, mediaPlayback): started by the app's own exact alarm (AlarmLaunch) at the dose minute; plays the phone's alarm tone looping on the alarm stream (USAGE_ALARM) and vibrates; shows a "Medicine alarm ringing" line with "Stop sound".
- It stops when the dose notification is gone (Taken/Skip/Snooze, alarm screen, swiped away, 2-minute timeout), on "Stop sound", or after 2 minutes. Not started when late, notification-only style, or already answered.
- Used only when the alarm style is on and exact alarms are allowed (`alarm_own_sound` in prefs); the dose notification then goes to a new silent channel `dose_alarms_app_sound`. Otherwise the old sounding channel is kept. Texts in en/es/fr/ar/hi.
- Emulator (silent mode): test alarm rang on STREAM_ALARM; stopped after Taken, after swiping the notification (<1 s), and with Stop sound. Full suite pass (3725 before the Stop button; reminder tests 253 after). Not checked on the Xiaomi phone or iOS (iOS unchanged).

## 2026-12-10 - Alarm list kept in step from the background too (Xiaomi: alarm did not ring)

- Real phone log (Xiaomi, HyperOS 2, Android 15): the 23:00 dose notification came, silent, but AlarmLaunchReceiver never fired: tonight's entries (and snoozed doses) were missing from the native alarm list. Reschedules that run in the background engine (notification buttons) could not reach the "medremind/alarm_launch" channel, which was registered only in MainActivity; the MissingPluginException was swallowed.
- New local plugin `packages/alarm_bridge` registers that channel in every engine and calls the app's `AlarmLaunchBridge` (kept in proguard-rules). MainActivity's own handler removed.
- AlarmSoundService: tries the chosen alarm tone, then the default alarm/ringtone/notification tones, then a Ringtone; failures are logged (tag AlarmSound).
- Emulator: test alarm in silent mode rang through the plugin ("playing ...Cesium") and stopped on Taken. Full suite 3725 pass. Installed on the Xiaomi phone; ring there not yet confirmed.

## 2026-12-11 - A new medicine's reminders no longer wait for the server

- Phone log (slow line): after adding a medicine nothing was set for its first time. createMedication awaited the server for the medicine and every dose batch before it rescheduled reminders.
- Now the medicine and its doses are written to the phone at once (doc() + set, dose batches not awaited, a failure only logged), a new medicine skips the "existing doses" lookup, reminders are rescheduled, and the server's answer is awaited last. Profile settings (missed-after, time zone) are read from the phone's copy first, the server for at most 5 s.
- Logging: AlarmLaunch.replace logs how many alarms came in and were set; a missing alarm_launch channel is logged instead of ignored.
- Xiaomi phone: medicine added for 16:27, alarm screen opened over another app and the alarm rang. Locked-phone case still to check. Full suite 3725 pass (no unit test for this path: no Firestore fake in the project).

## 2026-12-11 - Alarm sound on time on Xiaomi (alarm clock alarms, ring when the screen opens)

- Phone log, 16:45 locked test: the notification and alarm screen came on the minute, but MIUI lined the app's own exact alarm (setExactAndAllowWhileIdle) up with its push timer, ~66 s late, so no sound at 16:45.
- AlarmLaunch now uses setAlarmClock (as clock apps do; shows the system's next-alarm icon). When the alarm screen opens, the app also starts its sound for every alarm notification on screen (bridge "ring"); notifications silenced with "Stop sound" are not started again.
- Checked on the phone: alarms set as alarm-clock type (flags 0x3). Full suite 3725 pass. Locked, silent ring still to confirm.

## 2026-12-11 - Snooze rings with the app closed; later alarms keep a sound

- Snooze pressed with the app closed now sets the next alarm at once (bridge "add"), and reschedules plan with queued Taken/Skip/Snooze not yet written.
- Only the earliest 90 alarms use the app's own sound; later ones (beyond the native list of 100) keep the notification sound so none is silent.
- Phone review: 16:58 and 17:02 alarms rang from the app (MediaPlayer) on the minute while locked. Full-screen permission found switched off again by the phone (cause not known). Full suite 3729 pass. Snooze on the phone not yet confirmed.

## 2026-12-11 - Reminder setup reads Xiaomi's lock screen and background pop-up switches

- Phone log 17:50: alarm rang but MIUI blocked the alarm screen ("Permission Denied Activity"); op 10021 "Display pop-up windows while running in the background" was off.
- The reminder setup now reads MIUI ops 10020 and 10021 (AppOpsManager.checkOpNoThrow by reflection) and keeps the Xiaomi step open while either is off; where they cannot be read, the old once-only tip stays.
- Tests 3730 pass. Not checked on the phone: the phone refused the USB install (prompt not accepted).

