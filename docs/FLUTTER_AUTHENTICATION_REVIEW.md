# Flutter authentication and startup review

Current Flutter access policy was superseded on December 5: all modules now require authentication and configured launch arguments. This report preserves its earlier observed results. See [the current review](FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md); Next.js guest behavior is unchanged.

December 4, 2026 (Asia/Manila). Scope: the genuine Flutter authentication/responsive request and its mandatory startup addendum. The addendum supersedes automatic guest startup in Flutter; Next.js retains its existing Guest Mode.

## Existing findings and implemented flow

Previously, `main()` awaited Supabase and a catalog read before `runApp`, so initialization failures could prevent the splash from appearing. The animated splash then unconditionally replaced itself with Home after a 3500ms timer. `AccountScreen` combined sign-in, registration and logout, had no password visibility controls, and did not own the overall route stack.

The app now renders immediately. `AuthenticationGate` initializes the existing Supabase SDK while the original 3200ms map/path/marker/logo animation runs. Animation completion replaces the old extra timer; the gate shows a waiting indicator if session validation needs longer. SDK initialization is shared across retries, with bounded gate waits and safe error feedback. Public catalog loading runs separately and retains the existing offline copy/error banner.

- No session: Splash -> full-screen Login. It never automatically opens Home.
- Confirmed, unexpired restored session: verify with Auth `getUser`; Splash -> Home. Expired sessions must refresh successfully first.
- Login -> separate Register page. Registration validates email, password length of eight and confirmation match, then shows ?Check your email to confirm your account, then sign in.? The Login link returns to Login; system back also works when Register was opened from Login.
- Successful sign-in: the central Auth listener replaces the entire nested Navigator with Home. Old authentication pages are removed.
- Logout/session loss/account change: replace the complete nested Navigator; private detail pages/dialogs cannot survive into another owner. Logout returns to Login and system back cannot expose the prior Home stack.
- Continue as Guest is an explicit choice on Login/Register. It opens public campus features; favorites and notes retain the three-choice account gates and never load guest personal rows.

This preserves public access while honoring the new Login-first startup instruction. Home's public campus information is not treated as private data; a user can deliberately choose guest browsing after logout.

## Forms, security and shared backend

`AccountScreen` remains the existing account entry point. `LoginScreen` and `RegisterScreen` reuse one private form implementation, the original logo/theme and existing `BackendService`. Both pages provide password visibility, keyboard submission/dismissal, constrained scrollable layouts, loading/disabled controls, validation and feedback. The signed-in account page retains logout. Password controllers are disposed and no plaintext password storage was introduced.

`BackendService.signedIn` requires a nonexpired session and confirmed email. `requireUser` applies the same rule before personal operations. Registration suppresses authenticated routing and clears any unexpected signup session, so even a misconfigured server cannot route straight from signup to Home. Existing hosted email confirmation and RLS settings were not changed. Initialization readiness is distinct from configuration presence, so public guest routes do not access an uninitialized SDK after failure.

The existing Supabase URL/publishable configuration, Auth accounts, tables and owner policies are reused. No project, hosted setting, account, fixture record, schema or policy was created/changed. Next.js source is unchanged. Forgot Password is intentionally absent because there is no complete configured Flutter recovery callback flow; this request did not authorize hosted redirect changes.

## Actual checks and limits

- `flutter analyze --no-pub`: PASS, no issues.
- `flutter test --no-pub --reporter expanded`: PASS, 52 tests, one hosted opt-in test skipped in that ordinary run.
- Fourteen new authentication widget cases cover fresh/missing-config startup, explicit guests/private gates, Login/Register/confirmation instructions, system back, signup returning an unexpected session, successful login, logout/private stack disposal, rebuilt-gate session retention, invalid/unconfirmed sessions, expired refresh success/failure, validation, visibility, loading and errors.
- Widget Auth traffic is isolated with synthetic users/tokens and a mock HTTP client. The fixture uses implicit flow to avoid requiring PKCE storage in a bare Dart client; production continues using the existing Supabase Flutter PKCE/storage configuration. A fixture storage failure was diagnosed against the installed SDK before correcting the mock configuration.
- Flutter web release build: PASS with the existing ignored public configuration; not a deployment.

SDK session retention across a rebuilt widget gate is verified locally. The separate `node scripts/check_flutter_auth_ui.cjs` Edge run also passed synthetic signup instructions, login, SDK browser-storage retention after reload, logout and the explicit guest/private gate. Exactly one mock signup and one mock login were observed, no personal writes and no page errors; all Auth/REST traffic was intercepted. This verifies local browser persistence, not hosted identity acceptance. Native process-restart storage, real email confirmation callbacks, real hosted login/A-B authorization and same-account Flutter/Next.js personal-record synchronization remain NOT VERIFIED. No real credentials or hosted test accounts were used for these automated checks. The prior Student A/B testing remains pending and unchanged. Browser/device/build results are recorded separately in `FLUTTER_RESPONSIVE_UI_REVIEW.md` and the sanitized receipt.

## Files and handoff

Startup/navigation: `lib/main.dart`, moved existing `lib/screens/main_navigation_screen.dart`, `lib/screens/splash_screen.dart`, new `lib/widgets/authentication_gate.dart`, `lib/services/catalog_state.dart` and updated `lib/services/backend_service.dart`. Forms: `lib/screens/account_screen.dart`. Initialization-aware subscriptions: `lib/widgets/account_aware_state.dart`, favorites and notes screens. Tests: new `test/authentication_flow_test.dart`, expanded `test/support/fake_backend.dart`, and the existing guest-navigation test now uses a system-back event rather than assuming an AppBar on the full-screen registration page.

See `FLUTTER_RESPONSIVE_UI_REVIEW.md` for all seven modules and `MANUAL_TEST_PLAN.md` for live/native acceptance. Local commits do not imply publication. Pushing requires separate user approval; no deployment is included.

## Commit and final review

Source/test commit `33e93df79d1bf4ed18b53ca8ddf58c0a945fcc70` (`feat(flutter): gate startup by session and adapt campus screens`) records this actual completed implementation. A separate documentation commit records these observed results; obtain its hash from Git history. No push occurred.

All 285 candidate files passed the credential scan. All 110 protected Next.js/assets/data/schema/models/theme/dependency files compared unchanged; fourteen ignore checks passed, including populated environment files, raw reports, signed originals, private student data, signing material and generated APK/build outputs. No populated configuration value appeared in candidate content. The supplied prompt attachment is preserved byte-for-byte. The configured Git author identity was used. The 27 source/test staged blobs passed credential, exact-path/content and whitespace checks. The four screenshot forms were manually inspected for layout and private content.
