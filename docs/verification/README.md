# Local verification evidence

Executed December 4, 2026 in this workspace. The original local evidence below does not establish hosted Supabase or Vercel behavior. The later `hosted-supabase-configuration.json` receipt separately records observed hosted catalog reads, user-transferred metadata review, approved/user-confirmed Auth URL settings and initial client/page checks. Its explicit limitations remain unverified; it contains no populated environment values or private record rows. See `../HOSTED_SUPABASE_CONFIGURATION.md` for the scoped review and actual refinements.

- `browser-results.json`: actual final Playwright JSON report, nine passed checks and zero failures, using installed Edge with desktop/tablet/mobile projects.
- `desktop-home.png`, `mobile-home.png`, `mobile-map.png`: actual screenshots captured in those tests. Mobile screenshots have the emulated device's pixel density; layout width is 390 CSS pixels.
- Flutter: 14 tests passed; analysis reported no issues; release web build succeeded.
- Web: lint/typecheck, five Node/PostgreSQL/search tests and Next.js production build succeeded.
- Production dependency audit: zero known vulnerabilities at the time of the check.
- `python scripts/check_source_secrets.py`: no matching credential patterns in 65 application/backend/documentation text files at execution time. It does not inspect external repositories or prove absence of all secrets.

Repeat commands are documented in the root README. Use `../MANUAL_TEST_PLAN.md` for the still-unverified hosted account, CRUD, persistence, security and cross-platform tests. Browser request cancellations caused by navigation are intentionally excluded from failed-request checks; unexpected network/runtime errors fail the tests.
