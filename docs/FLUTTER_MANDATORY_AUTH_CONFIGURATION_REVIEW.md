# Flutter Supabase configuration and mandatory authentication

December 5, 2026 (Asia/Manila). Current Flutter access policy: every student must authenticate before accessing any campus module. This supersedes the earlier Flutter Guest Mode and explicit guest entry. Next.js behavior and the shared Supabase backend remain unchanged.

## Actual root cause

The supplied request describes the configuration-error screenshot. The existing `.env.flutter.json` is present, valid JSON, ignored, populated with `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`, and contains a public publishable key. Both values match the Next.js client configuration. No credential correction or replacement project was necessary.

Flutter uses `String.fromEnvironment`, so these values must be supplied at compilation. A JSON file saved beside the project is not loaded automatically. The top-level README previously recommended plain `flutter run`, and no `.vscode/launch.json` existed. A real probe against the previous code reproduced `configured=false, ready=false` without defines; the same probe with `--dart-define-from-file=.env.flutter.json` returned `configured=true, ready=true` after initializing the actual Supabase Flutter SDK. These are the states that produced the reported disabled Sign In/configuration messages. The particular launch command that produced the user's screenshot was not captured; the omitted-defines path is independently reproduced.

This was a launch configuration omission. Hosted connectivity still returns all 25 exact original records, and read-only Auth settings confirm email/signup enabled and email confirmation required. No network/project/RLS failure was found in those checks. SDK initialization previously silently returned for missing definitions, while both the gate and form displayed separate error messages.

## Fix and exact launch instructions

The existing ignored configuration remains at `C:\Users\LENOVO\campus_guide\.env.flutter.json`; values are neither printed nor committed. It retains the two existing variable names above. The file is not bundled as a source asset.

Stop the old Flutter run completely. From `C:\Users\LENOVO\campus_guide`:

```powershell
flutter run -d edge --dart-define-from-file=.env.flutter.json
# Or use the selected connected device:
flutter run --dart-define-from-file=.env.flutter.json
```

For VS Code, select `CampusGuide: debug (configured)` with an available target or `CampusGuide: Edge (configured)`, then F5. `.vscode/launch.json` passes the absolute workspace-relative define file through `toolArgs`. The debug profile's `templateFor: lib` covers lib CodeLens runs; a release profile carries the same argument. These properties were checked against [Dart Code's primary documentation](https://dartcode.org/docs/launch-configuration/) and the JSON was validated. An actual VS Code F5 interaction was not automated; CLI initialization and the resulting compiled browser UI were tested. Hot reload cannot add definitions omitted from the original launch.

```powershell
flutter build web --release --dart-define-from-file=.env.flutter.json
flutter build apk --debug --dart-define-from-file=.env.flutter.json
```

`BackendConfiguration` now reports missing/invalid settings safely, accepts the existing publishable key or structurally supported anon-key format, and rejects private/service-role client keys. Server validation remains authoritative. Initialization fails explicitly rather than silently remaining unready. Configured runs use the same SDK/storage/Auth service, with SDK debug logging disabled. Missing configuration shows one developer diagnostic explaining the define-file/rebuild requirement; invalid sessions ask for sign-in, while genuine connection/initialization errors offer Retry Connection. Normal initialized Login has no setup warning or Retry button. No credentials were hardcoded.

## Mandatory navigation and data protection

- Splash -> Login when signed out; Register -> email instructions -> Login -> authenticated Home. Confirmed valid restored sessions are verified; expired sessions must refresh first.
- Initial/deep links pass one authentication gate. Every campus screen also has an entry guard, so constructing Home/map/procedures/FAQ/information/search/favorites/notes directly without a valid session renders Login. Auth screens remain available for sign-in/registration.
- Login, logout and account changes replace the complete nested route stack. System back cannot recover the logged-out Home/private stack. Profile details also clear after session loss, including standalone screen entry.
- Removed Flutter guest state, actions, prompts, navigation, account text and the old prompt widget. A source scan finds zero case-insensitive `guest` references under `lib/`.
- Favorites now require the confirmed session for reads and writes; there is no local/device fallback. Serialized mutations retain their initiating owner. Existing legacy preference keys/records are neither read/imported nor removed. Regression tests verify preservation after rejected unauthenticated operations and authenticated cloud changes.
- Catalog refresh begins only after authenticated entry. Existing offline campus content can still be displayed within an authenticated session; it cannot grant access when startup validation fails.
- All seven modules, original records/assets, walking directions and responsive layouts are preserved. Shared server-side anonymous catalog reads remain available for Next.js; private owner policies and email confirmation are unchanged. No database migration or hosted setting change was required.

## Actual verification

| Check | Observed result |
| --- | --- |
| Formatting and Flutter analysis | PASS; no analysis issues |
| Complete ordinary Flutter suite | PASS: 56 tests, two opt-ins skipped |
| Configured SDK initialization group | PASS: two tests (pure config + actual SDK); missing-defines case skipped because definitions were supplied |
| Flutter hosted catalog read | PASS: one real SDK/model test, 25 exact original rows; no private data/account session |
| Shared-project JS read-only check | PASS: matching client configuration, exact original 25 records (4 locations/4 procedures/5 FAQ/12 info); anonymous private reads denied |
| Read-only Auth settings | PASS: email enabled, signup enabled, confirmation required |
| Flutter web release build | PASS with the ignored define file |
| Android debug APK build | PASS with the same define file; not installed or distributed |
| Edge release-app flow | PASS using intercepted synthetic Auth/REST: one signup request, one intentionally failed login plus a successful retry, registration instructions, session persistence after reload, logout, protected deep-link denial and no guest access; zero page errors/personal writes/hosted requests |

The 56-test suite includes fifteen Auth flow cases, direct entry denial across fourteen screen types, direct Home/profile cleanup after session loss, preserved account-switch/late-response/editor protections, service ownership/legacy-data cases and the existing responsive/navigation/search regressions. Auth fixtures are synthetic; no test result is presented as real hosted login.

Responsive verification retains 320x568, 360x640, 390x844, 412x915, 600x960, 768x1024, 844x390 and 568x320 logical layouts. Auth forms/modules use 1.6x text, splash 2x, and keyboard insets cover 40% of height for forms/note editors. Fresh empty-form browser screenshots at 390x844 and 768x1024 were visually inspected: [phone Login](verification/flutter-mandatory-auth-ui/phone-login.png), [phone Register](verification/flutter-mandatory-auth-ui/phone-register.png), [tablet Login](verification/flutter-mandatory-auth-ui/tablet-login.png), [tablet Register](verification/flutter-mandatory-auth-ui/tablet-register.png). No real account information appears in them. Prior screenshot/evidence files are preserved.

The initial stronger tests exposed obsolete unsigned navigation fixtures; they now sign in before testing campus behavior. A standalone Home test needed its normal Scaffold ancestor. A new deep-link case reproduced Flutter's unknown-initial-route fallback; custom initial routing now creates one gate, without the incompatible `home` argument. These refinements passed the final suite. Browser transport/input handling continues to use the established isolated fixture; no real signup/login endpoint was exercised.

## Files changed and remaining work

- Configuration: new `.vscode/launch.json`, `lib/services/backend_configuration.dart`; updated `backend_service.dart`; new `test/backend_initialization_test.dart`.
- Access: `lib/main.dart`, `widgets/authentication_gate.dart`, new `widgets/authenticated_content.dart`, `services/favorites_service.dart`, account and all existing campus screen entry points. Removed `widgets/guest_account_prompt.dart`.
- Tests: new `authentication_access_test.dart`; adapted `authentication_flow_test.dart`, `favorites_service_test.dart`, navigation/responsive/hosted checks; retained account-isolation coverage in `account_isolation_test.dart` in place of obsolete `guest_mode_test.dart`; updated `scripts/check_flutter_auth_ui.cjs` with mandatory access and connection retry.
- Documentation: README, AGENTS, roadmap, manual plan, current review/receipt, historical-report superseded-policy notes and the eighth genuine AI prompt record. No Next.js source, image asset, original catalog/model/theme, dependency manifest/lockfile, migration or seed changes.

The approved A/B credential fields are empty. Real hosted login, email callback acceptance, A/B authorization, live shared personal-record CRUD/synchronization, native restart/storage/IME/predictive-back behavior and release distribution remain NOT VERIFIED. No new hosted accounts, records, project, configuration or RLS changes were made. A browser SDK storage test is not native device acceptance. The debug APK is not a signed release/distribution claim. New local commits require separate push approval; no push, Vercel deployment or hosted mutation occurred.

Manual actions: stop the unconfigured run, use the configured profile/command, and sign in locally with the approved confirmed Student A account. Do not send credentials through chat. Continue controlled hosted/native acceptance under the existing scope before marking the overall project complete.

Debug artifact: `build/app/outputs/flutter-apk/app-debug.apk`, 156148291 bytes, SHA-256 `3a2bd53b176924cb30a1ac5876f130a62911799305987e5708d884697291b703`. Its debug kernel contains the new configuration diagnostic and `AuthenticatedContent` markers; the old `continueAsGuest` symbol is absent. This checks that the successful native build contains the current implementation; it is not a device run. The generated APK and raw logs stay ignored. Sanitized aggregate evidence is in `verification/flutter-mandatory-auth.json`.

## Security and version control review

All 296 working candidates passed the credential-pattern scan, with no populated local configuration values found in candidate content. Fourteen ignore checks passed for environment files, raw local reports/logs, signed academic originals, private student files, dependencies, signing material and generated builds. All 114 protected Next.js/assets/schema/catalog/model/theme/dependency/historical-image files compared unchanged. The signed proposal remains local and ignored; no local preferences or student records were deleted. All Flutter Dart source was checked for guest references (zero matches). The configured Git author identity is present, and the actual prompt attachment is preserved byte-for-byte. Candidate/staged path/content and whitespace checks precede the local commits. No secret values, passwords, tokens or signing material are included.

Actual source/config/test commit: `133e302687fb973da293fd8e52a794b5192e1f92` (`fix(flutter): configure Supabase launches and require sign-in`). It includes 29 reviewed current contents, removal of the obsolete guest widget, and refactoring/renaming of the old guest tests while preserving account-isolation coverage. All staged contents passed credential/path/byte/whitespace checks. A separate documentation commit records this receipt; its own hash is obtained from Git history. Both commits remain local pending publication approval.

## Complete changed paths

Source/configuration/tests (the old guest test path was renamed/refactored):

- `.vscode/launch.json`
- `lib/main.dart`
- `lib/services/backend_configuration.dart`
- `lib/services/backend_service.dart`
- `lib/services/favorites_service.dart`
- `lib/widgets/authenticated_content.dart`
- `lib/widgets/authentication_gate.dart`
- `lib/widgets/guest_account_prompt.dart` (old path removed)
- `lib/screens/account_screen.dart`
- `lib/screens/campus_screen.dart`
- `lib/screens/faq_screen.dart`
- `lib/screens/favorites_screen.dart`
- `lib/screens/full_screen_map_screen.dart`
- `lib/screens/home_screen.dart`
- `lib/screens/location_detail_screen.dart`
- `lib/screens/main_navigation_screen.dart`
- `lib/screens/personal_notes_screen.dart`
- `lib/screens/procedures_screen.dart`
- `lib/screens/school_info_detail_screen.dart`
- `lib/screens/school_info_screen.dart`
- `lib/screens/search_screen.dart`
- `scripts/check_flutter_auth_ui.cjs`
- `test/account_isolation_test.dart`
- `test/authentication_access_test.dart`
- `test/authentication_flow_test.dart`
- `test/backend_initialization_test.dart`
- `test/favorites_service_test.dart`
- `test/guest_mode_test.dart` (old path removed)
- `test/hosted_connectivity_test.dart`
- `test/navigation_regression_test.dart`
- `test/responsive_screens_test.dart`

Documentation/evidence:

- `AGENTS.md`
- `README.md`
- `docs/AI_ASSISTED_DEVELOPMENT.md`
- `docs/COMPLETION_ROADMAP.md`
- `docs/MANUAL_TEST_PLAN.md`
- `docs/FLUTTER_AUTHENTICATION_REVIEW.md`
- `docs/FLUTTER_RESPONSIVE_UI_REVIEW.md`
- `docs/GUEST_MODE_IMPLEMENTATION.md`
- `docs/FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md`
- `docs/verification/README.md`
- `docs/verification/flutter-mandatory-auth.json`
- `docs/ai-prompts/2026-12-05-flutter-mandatory-auth-request.txt`
- `docs/verification/flutter-mandatory-auth-ui/phone-login.png`
- `docs/verification/flutter-mandatory-auth-ui/phone-register.png`
- `docs/verification/flutter-mandatory-auth-ui/tablet-login.png`
- `docs/verification/flutter-mandatory-auth-ui/tablet-register.png`
