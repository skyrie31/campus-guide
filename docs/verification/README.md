# Local verification evidence

`flutter-mandatory-auth.json` records the December 5 correction of missing Flutter Dart definitions and mandatory-authentication checks. The current Flutter access policy supersedes guest access; Next.js and shared policies are unchanged. See `../FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md` for the root-cause probes, 56-test suite, configured SDK/hosted reads, browser retry/persistence/denial flow, builds and limits. Empty-form screenshots are in `flutter-mandatory-auth-ui/`; earlier receipts/screenshots retain their historical scope.

`flutter-auth-responsive.json` records the later Flutter startup/authentication and all-module layout work: clean analysis, 52 local tests/one hosted opt-in skipped, web release build, debug APK path/hash, eight logical viewports and the isolated Edge persistence/logout/guest flow. Four empty-form screenshots are in `flutter-auth-ui/`. The mock browser intercepted Auth/REST; no hosted account or personal write is inferred. Native runtime/release and real hosted cross-platform acceptance remain unverified. See the two Flutter review reports.

`guest-mode.json` records the later Guest Mode implementation checks: 22 local Flutter tests, separate public hosted read, both local web release builds, five local web/database tests and 36 responsive browser cases. Nine browser cases and authenticated Flutter widgets use synthetic sessions/local fixtures. Fresh public/anonymous/invalid-token checks use the real project; live personal-record synchronization remains unverified. See `../GUEST_MODE_IMPLEMENTATION.md` for source changes, actual limits and fixture commands. Raw screenshots/reports remain ignored.

Executed December 4, 2026 in this workspace. The original local evidence below does not establish hosted Supabase or Vercel behavior. The later `hosted-supabase-configuration.json` receipt separately records observed hosted catalog reads, user-transferred metadata review, approved/user-confirmed Auth URL settings and initial client/page checks. Its explicit limitations remain unverified; it contains no populated environment values or private record rows. See `../HOSTED_SUPABASE_CONFIGURATION.md` for the scoped review and actual refinements.

Authentication-phase preparation receipts: `auth-phase-publication.json` records the approved two-commit push/public-source verification; `hosted-schema-definitions.json` records the complete column/default/nullability/function-body comparison; `auth-guest-checks.json` records four guest/validation/mocked-error browser checks. These do not prove real registration/email delivery/login or A/B ownership. See `../AUTHENTICATION_AUTHORIZATION_TESTING.md` for the exact scope and pending cases.

`auth-readonly-checks.json` records actual hosted GET-only anonymous/invalid-token rejection and the unchanged public count. `auth-guided-observations.json` separately records user-reported Student A registration/email/login observations and the unresolved unreachable confirmation redirect. Neither substitutes for pending direct session/A-B tests; no addresses, passwords, codes or tokens are included.

- `browser-results.json`: actual final Playwright JSON report, nine passed checks and zero failures, using installed Edge with desktop/tablet/mobile projects.
- `desktop-home.png`, `mobile-home.png`, `mobile-map.png`: actual screenshots captured in those tests. Mobile screenshots have the emulated device's pixel density; layout width is 390 CSS pixels.
- Flutter: 14 tests passed; analysis reported no issues; release web build succeeded.
- Web: lint/typecheck, five Node/PostgreSQL/search tests and Next.js production build succeeded.
- Production dependency audit: zero known vulnerabilities at the time of the check.
- `python scripts/check_source_secrets.py`: no matching credential patterns in 65 application/backend/documentation text files at execution time. It does not inspect external repositories or prove absence of all secrets.

Repeat commands are documented in the root README. Use `../MANUAL_TEST_PLAN.md` for the still-unverified hosted account, CRUD, persistence, security and cross-platform tests. Browser request cancellations caused by navigation are intentionally excluded from failed-request checks; unexpected network/runtime errors fail the tests.
