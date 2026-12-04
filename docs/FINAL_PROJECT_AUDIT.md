# CampusGuide final project audit

**Date:** December 4, 2026, Asia/Manila. **Scope:** the actual `campus_guide` workspace and the two provided project PDFs. Status vocabulary: PASS, FAIL, PARTIALLY IMPLEMENTED, NOT IMPLEMENTED, NOT VERIFIED.

**Later Git-phase checkpoint:** This application audit preserves its original findings/results below. After explicit approval, local `main` initialization and current-state baseline `1e3e897e87fc3563e789428a34cb01073bd1c62b` were completed, with 238 tracked files and the signed proposal excluded while retained locally. There are now two authentic prompt records (the approval is a continuation of record 2). No GitHub remote, push, hosted Supabase configuration or deployment has been performed. See `VERSION_CONTROL_REVIEW.md` and `COMPLETION_ROADMAP.md` for the current repository status; the original rubric estimate is not a newly recalculated grade.

**Subsequent GitHub pre-publication checkpoint:** The verified public repository is [skyrie31/campus-guide](https://github.com/skyrie31/campus-guide), now configured as `origin`. It was empty when inspected. The authenticated account/owner match and GitHub reports push permission. Both existing commits passed the privacy/credential/artifact review. Publication and documentation committing are awaiting explicit approval; source publication is not yet verified. This is the third genuine task-prompt record. Hosted Supabase and Vercel remain untouched. See `GITHUB_PUBLICATION_REVIEW.md` for current evidence rather than interpreting earlier audit findings as current GitHub status.

**Approved GitHub publication outcome:** Approval was received, documentation commit `cfea11b49c8fd1ffc47d120526a9ded979ae2f20` and both preserved commits were pushed, and `main` now tracks `origin/main`. Git/API verification confirmed exact initial remote/local commit-chain/tree equality, all 241 file entries and public source-content byte equality. The genuine results-documentation commit records this receipt under the same approval. No force push, hosted database configuration or Vercel action occurred. Earlier audit scores/statuses are historical; current scoped evidence is in `GITHUB_PUBLICATION_REVIEW.md` and `verification/github-publication.json`. Collaboration/PR/branch-protection evidence is not inferred from publication.

**Hosted configuration checkpoint (December 4, 2026):** After separate approval, the user applied the existing migration and 25-record seed to the selected CampusGuide project. The hosted API returned all 25 original records exactly; supplied dashboard metadata confirms counts 25/0/0, three RLS-enabled tables and the intended constraints/indexes/triggers/owner policies/privileges. Both JS/Flutter read checks and actual local Next.js public pages passed. Flutter ascending catalog order was corrected; analysis, 14 ordinary Flutter tests, one separate hosted Flutter read test, lint/typecheck and five local web/database tests passed. Approved local Auth URLs were saved by the user; email confirmation is required. No test accounts, hosted personal CRUD, native release, Vercel deployment or current-phase push occurred. This is genuine prompt record 4. See `HOSTED_SUPABASE_CONFIGURATION.md` and `COMPLETION_ROADMAP.md`; the audit body and rubric estimates below preserve historical findings and are not claims of current hosted acceptance.

## Executive summary

CampusGuide now has a locally implemented Next.js frontend, a shared Supabase integration in both clients, a reviewable relational schema/RLS migration, favorites and personal-note CRUD code, targeted Flutter fixes, tests and setup documentation. The original Flutter application, green-and-white branding, logo, map and school text are retained. All 25 original content records are preserved; explicit location categories were added to correct inaccurate filters.

**Overall readiness: PARTIALLY IMPLEMENTED.** Local public pages, search, navigation, responsive layouts, device favorites and isolated database behavior have been exercised. The application is **not yet verified as a complete hosted system**: no Supabase project URL/key, test accounts, GitHub remote or Vercel deployment was configured in this workspace. Hosted registration/login/logout, frontend cloud CRUD, real refresh persistence, cross-platform synchronization and production access control must still be tested. No hosted database was changed, no remote repository was pushed, and no deployment was performed.

The general final-project guidelines allow alternative stacks and offer a Next.js/Supabase bonus. The approved revised proposal specifically commits to Flutter plus Next.js and Supabase, so this implementation follows that revision. The general guidelines require six authentic AI prompt records and ChatGPT plus Codex or Claude Code. Only one authentic record is available here; no history or evidence has been invented.

## Audit sources and initial inventory

- `lib/services/docs/IT415-Final Project Guidelines.pdf`: all five pages extracted/read; Sections IV, V, VII, IX and X used for this report. First page rendered and visually inspected.
- `lib/services/docs/FINAL_TERM_PROJECTPROPOSAL.pdf`: all pages extracted/read; revised scope and seven-module table reviewed. First page rendered and visually inspected. The revision retains Flutter, adds Next.js/Supabase and editable notes associated with favorites.
- Existing Dart source, models, services, screens, themes, tests, platform manifests, assets, dependency files, web metadata, ignored-file rules and README inspected.
- Workspace search found no initial `package.json`, Next.js application, `.env` configuration, Supabase schema/configuration, migration directory, `vercel.json`, `.vercel` project identity or `AGENTS.md`.
- `git status --short`, `git remote -v` and `git log` each returned **not a git repository**. There is no local `.git` history to inspect. This does not establish whether a remote project exists outside this workspace.
- Initial dependencies were Flutter, Cupertino icons and SharedPreferences. All operational content was held in `SampleDataService`; favorites were device-only lists. No authentication or personal-note implementation existed.
- The initial README was Flutter starter text. Existing tests covered startup, minimum catalog counts and a Registrar search. The startup test exposed a pending splash timer when run during this audit.

See `IMPLEMENTATION_PLAN.md` for the baseline compliance findings and priorities prepared before the main implementation. The user explicitly approved adding the local Next.js and Supabase layers after that inventory.

## Current architecture

```mermaid
flowchart LR
  F[Flutter mobile application] --> A[Shared Supabase Auth]
  W[Next.js App Router web frontend] --> A
  F --> D[(Supabase PostgreSQL with RLS)]
  W --> D
  D --> C[campus_content]
  D --> V[favorites owned by user]
  D --> N[personal_notes linked to owner favorite]
```

The diagram describes configured operation; the hosted service is not connected in this workspace. Without configuration, the web app labels its preserved catalog as a preview and disables account functions. Flutter preserves original device favorites. It does not upload them into an account automatically. With configuration, official content comes from `campus_content`; favorites and notes use the authenticated owner's records. Refresh/pull-to-refresh retrieves cross-device changes. There is no real-time subscription or offline note cache.

Next.js uses shared layout/navigation; public server-rendered catalog pages; isolated client components for search, map and forms; TypeScript models; browser/server Supabase clients; and a session-refresh proxy. Protected favorites use server-side `auth.getUser()` before reading records. Account-dependent pages are dynamic. Loading, error, empty, mutation-progress and success states are provided where applicable. A failed configured catalog query displays an error rather than silently claiming preview data is live.

Flutter retains its screen/navigation structure and adds account and notes routes, compile-time public configuration, cloud-aware services and account-change cleanup. When startup cannot load configured campus content, it labels the retained copy as offline. Android Internet permission and macOS client-network entitlements were added for backend requests. Native release behavior remains unverified.

## Requirements compliance

PASS applies only to the stated test scope. Code existence alone is not considered proof of hosted functionality.

| Requirement | Status | Evidence / remaining qualification |
| --- | --- | --- |
| User Authentication module | PARTIALLY IMPLEMENTED | Registration/confirmation/login/logout code and validation in both clients; no configured Auth project or test account to execute hosted flows. |
| Home and Navigation | PASS | Web route/browser checks and Flutter navigation tests at phone/tablet/desktop sizes. |
| Campus Map and Location | PASS | Local web zoom/reset/full-screen/Escape and keyboard pan; Flutter transformed pan/reset; location search/filter/detail checks. Physical touch pinch and native full-screen system UI are NOT VERIFIED. |
| Student Procedures | PASS | All four preserved procedures accessible locally; requirements, steps and responsible-location links rendered. Current school requirements are NOT VERIFIED. |
| Ask Campus / FAQ | PASS | Whole-word match regression tests, ID search, irrelevant fragments and Registrar query tested locally in both implementations. |
| School Information | PARTIALLY IMPLEMENTED | All twelve preserved information records have accessible local detail pages; factual currency has not been independently confirmed with the school. |
| Favorites and Personal Notes | PARTIALLY IMPLEMENTED | Device favorite behavior tested; account services and UI implemented; SQL CRUD tested in isolation. Actual cloud UI CRUD and cross-device behavior are NOT VERIFIED. |
| Registration/login/logout behavior | NOT VERIFIED | No real Auth credentials/project configured. |
| Secure session refresh and protected personal page behavior | PARTIALLY IMPLEMENTED | Server Auth verification, SSR cookie refresh and personal-state cleanup implemented. Missing-config behavior tested; real signed-out redirect/session expiry requires hosted testing. |
| Form validation and account/network errors | PARTIALLY IMPLEMENTED | Native/email/password/confirmation constraints and errors implemented; note constraints verified in SQL. Real Auth form submissions remain untested. |
| At least three related tables, PK/FK constraints | PASS | Migration and seed executed successfully in isolated PostgreSQL; all three application tables plus Auth references tested. Hosted schema remains NOT VERIFIED. |
| Owner-only row access | PASS | Simulated A/B identities in local PostgreSQL cannot read/update/delete each other's notes/favorites or forge owner inserts. Hosted API enforcement is NOT VERIFIED. |
| Students cannot modify official campus content | PASS | Local PostgreSQL anon/authenticated writes denied; no write policies/grants supplied. Hosted enforcement is NOT VERIFIED. |
| CREATE/READ/UPDATE/DELETE through actual cloud UI | NOT VERIFIED | Web/mobile forms implemented; no connected backend permits execution. Local SQL testing does not satisfy this presentation requirement by itself. |
| Duplicate favorite prevention | PASS | Composite database PK and duplicate insert test; device service deduplication/concurrent-write tests. Hosted feedback still needs acceptance testing. |
| Persistence after browser refresh | NOT VERIFIED | No connected Supabase records available. |
| Shared Flutter/Next.js data | PARTIALLY IMPLEMENTED | Same table names, IDs, categories, account identity and public configuration contract; real synchronization remains NOT VERIFIED. |
| Responsive interface | PASS | Local web 1440x1000, 768x1024 and 390x844 emulation; Flutter 360x800, 768x1024 and 1366x900. Physical devices and enlarged system fonts remain NOT VERIFIED. |
| Next.js App Router, TS, reusable components and layouts | PASS | Lint/typecheck/build plus working routes and browser interaction checks. |
| README/setup/data model/environment variables | PASS | Replaced starter README with real architecture, configuration steps, tests, limitations and deployment root. |
| GitHub repository/history/collaboration | NOT VERIFIED | No local Git metadata/remote. External repository/history not available. |
| Vercel root, production variables and public deployment | NOT VERIFIED | `next-app` is the documented intended root; no actual Vercel project settings, URL or runtime verified. |
| Six authentic AI prompt records | PARTIALLY IMPLEMENTED | One actual prompt retained; at least five more authentic records and required lifecycle/tool coverage are missing. |
| Presentation and actual submission | PARTIALLY IMPLEMENTED | Ordered checklist prepared; video, live demo, submission receipts and working remote links are NOT VERIFIED. |

## Problems identified and improvements implemented

| Finding | Change | Validation |
| --- | --- | --- |
| No web application | Added Next.js App Router/React/TypeScript/Tailwind frontend with seven module entry points | Local route/browser checks, lint/typecheck and production build |
| No backend or authenticated personal storage | Added shared client configuration/services plus SQL migration/seed | Compilation and isolated PostgreSQL tests; hosted integration NOT VERIFIED |
| No personal notes | Added web note forms and Flutter notes screen/service, attached to saved locations/procedures | SQL CRUD/constraints verified; cloud frontend CRUD NOT VERIFIED |
| Device favorite writes could overwrite one another | Serialized read-modify-write operations, checked persistence result, preserved original storage keys | Concurrent additions, duplicates, toggle/removal and kind separation tests |
| Favorite UI could report success after a failed operation or permit repeated taps | Added loading/error handling and busy guards; read status after mutations | Device service and UI regression tests; live failure cases still require hosted testing |
| Filters used arbitrary substrings in descriptions | Added explicit location categories in the shared catalog/model; both frontends consume them | Academic filtering regression and browser category checks |
| Flutter reused favorite card state by list position | Stable record keys and refresh revision after returning from detail pages | Filter correctness and detail-return regression tests |
| ID was removed by the minimum token length | Retained the explicit `id` keyword while preserving whole-word matching; title matches rank higher | Flutter/TypeScript search regressions, browser FAQ checks |
| General-search text could change while old results remained | Refresh results when the search input changes | Analyzer/build; dedicated full general-search UI acceptance remains limited |
| Phone home cards and map toolbar overflowed | Responsive grid height, flexible heading and wrapping map actions | Flutter size/navigation tests |
| Splash navigation timer outlived its widget | Retained/canceled Timer during disposal | Existing startup test now passes |
| Cloud favorite removal would cascade notes without a warning | Added confirmation in web/Flutter | Local Flutter confirmation flow and SQL cascade; actual cloud deletion UI NOT VERIFIED |
| Account switches could leave personal content on screen | Clear/reload notes and keyed navigation on Flutter Auth events; web personal component clears on user/session changes | Typecheck/analyzer; hosted multi-account acceptance pending |
| Starter web metadata/blue theme and missing favicon | Set CampusGuide metadata/green manifest; Next favicon uses the existing logo | Browser console/resource checks and screenshots |
| Dependency/configuration setup was undocumented | Added public-only env examples, pinned web versions/lockfile and complete README | Dependency audit, local builds, source inspection |

## Database and security assessment

`supabase/migrations/202612040001_campusguide.sql` defines:

- `campus_content`: stable text PK, constrained content kind, JSON details, self-referencing FK for a procedure's location; trigger validates the referenced location kind.
- `favorites`: owner FK to `auth.users`, content FK, unique composite PK; trigger permits saving locations/procedures only.
- `personal_notes`: UUID PK, owner FK, composite FK to the same owner's favorite, nonempty trimmed body capped at 2000 characters, server-managed update timestamp and owner/content index.
- RLS enabled on every application table. Public catalog reads; authenticated owner SELECT/INSERT/DELETE favorites and SELECT/INSERT/UPDATE/DELETE notes, with UPDATE ownership checks. Students/anonymous clients have no official-content write grants or policies.
- Favorite removal cascades its notes; account deletion cascades personal rows. Catalog deletion is restricted while referenced. The seed uses `ON CONFLICT DO NOTHING`; it does not overwrite an existing catalog.

Local PostgreSQL tests execute the migration and all 25 seed records with mock `auth.users`, roles and `auth.uid()`. They verify duplicate/FK/kind/body constraints; note creation, reading, editing and deletion; cascade; forged identity rejection; anonymous write rejection; two-user visibility isolation; denied official-content updates/deletes; and preservation of account B's note when A deletes its own favorite. This is real isolated PostgreSQL behavior **with simulated Auth**, not evidence that a hosted Supabase project has been configured correctly.

No live database credentials, service-role keys or project secrets were supplied or written. Only empty public-key environment examples exist. A scoped text scan of application/backend/documentation files found no matching private-key blocks, secret-key patterns or JWT credentials. It is a limited scan, not a historical Git secret audit; no Git history exists locally. Public client keys alone are not an authorization boundary.

Configured account notes are online-only; legacy SharedPreferences favorites are device-local and not account-owned. This distinction is disclosed in the interface/README. No real student data was created, modified or deleted during testing.

## Actual testing results

All results refer to this local workspace on the audit date. Generated browser evidence is retained at `verification/browser-results.json`, with actual desktop/mobile home and mobile map screenshots in the same folder; reproducible commands and acceptance steps are in README and `MANUAL_TEST_PLAN.md`.

| Check | Status | Observed result / limit |
| --- | --- | --- |
| `flutter analyze --no-pub` | PASS | No issues after targeted fixes; latest changes checked again during final verification. |
| `flutter test --no-pub` | PASS | 14 tests: startup/catalog checks, ID/relevance, device storage/concurrent writes, responsive navigation, map transform/reset, filter identity and detail-return refresh. |
| `flutter build web --release --no-pub` | PASS | Release output created at `build/web`; does not verify Android/iOS release behavior or hosted accounts. |
| `dart run scripts/export_catalog.dart` | PASS | Exported all 25 original records with stable IDs and explicit location categories. |
| `npm run lint` | PASS | ESLint completed without findings after formatting/fixes. |
| `npm run typecheck` | PASS | TypeScript completed successfully. |
| `npm test` | PASS | Five tests, including isolated PostgreSQL schema/CRUD/two-user RLS and catalog/search regressions. |
| `npm run build` | PASS | Next.js production compilation, TypeScript, page generation and trace collection completed. |
| `npm run test:e2e` | PASS | Nine Edge checks: three scenarios across desktop/tablet/mobile. Public routes, all 25 detail links, responsive overflow checks, map controls, search/filter, ID/FAQ relevance and missing resource handling. |
| Browser console/network | PASS | Tested public-page runs reported no unexpected console/runtime errors or failed requests. Expected navigation-canceled prefetch requests and deliberate missing-page responses are not failures. |
| Visual inspection | PASS | Desktop/mobile home and map screenshots inspected; original map/logo preserved and layouts readable in tested views. |
| `npm audit --omit=dev --json` | PASS | Zero known production dependency vulnerabilities reported at execution time. This is not a guarantee against all vulnerabilities. |
| Hosted Auth and front-end CRUD/persistence | NOT VERIFIED | Missing Supabase project configuration and test accounts. |
| Two hosted test accounts / real JWT access control | NOT VERIFIED | Local tests simulate identities only. |
| Native Flutter/device/Safari and physical pinch | NOT VERIFIED | Not exercised on a physical device or native release. |
| Production site and production Supabase integration | NOT VERIFIED | No verified public URL or production configuration. |

Initial test failures were investigated, not hidden: genuine overflow/timer defects were fixed; a negative test incorrectly treated the valid whole word `account` as a false match and was corrected to `accounti`; a map reset finder was aligned with the real control; new Flutter tests were given the parent Scaffold used by the app and bounded pumping for a dialog with an active spinner. Native browser control failed to connect, so Playwright drove installed Edge for actual local UI checks. Browser tests also led to a favicon fix and removal of a streaming boundary that caused unknown content to return a soft 200; the final missing-resource check returns 404.

## Files created or modified

There is no Git baseline, so the following is a work inventory rather than an invented Git diff.

- Root configuration: `.gitignore`, `.env.flutter.example`, `README.md`, `pubspec.yaml`, `pubspec.lock`.
- Flutter entry/model: `lib/main.dart`, `lib/models/location_model.dart`.
- Flutter services: new `backend_service.dart` and `notes_service.dart`; updated `favorites_service.dart`, `sample_data_service.dart`, `search_service.dart`, and formatting of `faq_service.dart` under `lib/services/`.
- Flutter UI: new `account_screen.dart`, `personal_notes_screen.dart`, `lib/widgets/favorite_removal_dialog.dart`; updated campus, favorites, home, location-detail, procedures, search and splash screens; map screen formatting preserved behavior.
- Flutter tests: new `test/favorites_service_test.dart`, `test/search_regression_test.dart`, `test/navigation_regression_test.dart`; existing `test/widget_test.dart` formatted.
- Platform/web metadata: `android/app/src/main/AndroidManifest.xml`, `macos/Runner/DebugProfile.entitlements`, `macos/Runner/Release.entitlements`, `web/index.html`, `web/manifest.json`. Flutter regenerated platform plugin registration/CMake files for app_links and url_launcher dependencies in Windows/Linux/macOS/iOS.
- New `next-app/` project: package/lock/config/env-example files; `src/app` layouts/public/auth/detail/favorites/error/loading routes; `src/components` map/search/cards/auth/save/notes UI; `src/lib` catalog/search/types/Supabase helpers; `src/proxy.ts`; preserved `src/data/catalog.json`; original image copies in `public/images`; `tests` and `e2e` suites.
- New backend artifacts: `supabase/migrations/202612040001_campusguide.sql`, `supabase/seed.sql`.
- Utilities: `scripts/export_catalog.dart`, `scripts/pin_web_versions.cjs`, `scripts/check_source_secrets.py` (limited pattern scan; never prints matching values).
- Documentation/evidence: `docs/IMPLEMENTATION_PLAN.md`, this report, `docs/MANUAL_TEST_PLAN.md`, `docs/PRESENTATION_CHECKLIST.md`, `docs/AI_ASSISTED_DEVELOPMENT.md`, verbatim prompt in `docs/ai-prompts/`, browser results in `docs/verification/`.

Build outputs, local PDF-reader dependencies, temporary PDF extractions/renders, browser profiles/results and environment files are ignored. The original PDFs and original image assets were not edited.

## GitHub and Vercel readiness

**Local production build: PASS. Hosted deployment: NOT VERIFIED.** No commit SHA, repository URL, collaboration history or live URL can be truthfully reported from this checkout. The initial Git commands failed because the folder is not a repository. An external repository may exist; the team must locate it before starting another repository or losing original history.

README documents Vercel root **`next-app`**, Next.js framework/default output, `npm ci`/`npm run build`, and both public Supabase variables. Node 24 was used; the package declares Node >=22 because the installed Supabase JS dependency requires it. Next.js alone has a lower minimum. No `vercel.json` is necessary for normal Next.js hosting, but actual project settings are not verified. No Sites project was registered or published.

Public Supabase values must be set before the Vercel build. A build without them intentionally produces preview behavior, which is not submission-ready account functionality. Actual Auth callback URLs, production email delivery, public reachability and personal-data behavior must be checked after approved deployment.

## Estimated rubric assessment

These are conservative **evidence-based estimates**, not instructor grades or projected scores after future setup. Unknown remote history/deployment receives no assumed credit. The unresolved bonus amount in the PDF is excluded.

| Criterion | Weight | Estimated supported range | Reason / grade risk |
| --- | --- | --- | --- |
| Overall functionality and requirements | 20 | 10-13 | Public modules/device functionality tested; hosted Auth and UI cloud CRUD still unverified. |
| Next.js development | 15 | 11-13 | App Router, TS, shared components/layout, responsive local UI and build work; real account flows still need execution. |
| Supabase integration/data management | 15 | 5-8 | Shared client code and isolated SQL security/CRUD tests; no real project or cross-platform proof. |
| GitHub collaboration/version control | 10 | 0 | No local history/remote or external evidence supplied. |
| Vercel deployment/configuration | 10 | 1-3 | Successful local production build and setup instructions; no verified deployment. |
| AI-assisted development/prompt quality | 10 | 2-4 | One authentic prompt with evaluation; six records/lifecycle coverage and ChatGPT use not established. |
| Code quality/testing/debugging | 10 | 8-9 | Modular implementation, clean checks, targeted regressions, isolated security tests and actual browser runs. |
| Presentation/technical demonstration | 10 | 1-3 | Ordered checklist prepared; no recorded video or actual hosted demo. |
| **Total currently supported** | **100** | **38-53** | Missing hosted/repository/prompt/video evidence is a major submission risk despite local implementation progress. |

## Remaining issues, blockers and manual actions

1. **Highest priority: connect a dedicated Supabase test project.** Locate an existing project first. Review/apply the migration and seed only to a known test database. Configure email Auth and allowed callback URLs. Put the same public project URL/key in both clients locally. Never send secrets in chat. No remote SQL has been approved/executed in this audit.
2. **Execute hosted acceptance with two accounts.** Follow `MANUAL_TEST_PLAN.md`: real registration/login/logout, protected-page redirects, duplicate handling, note CRUD/refresh, A/B access denial, public-content write denial and Flutter/web consistency. Record results and fix any observed integration issue before marking these requirements PASS.
3. **Recover/create the real GitHub project.** Locate original history first. Review this working tree and make honest commits from real work; obtain approval before pushing. Do not reconstruct historical commits.
4. **Configure and approve Vercel deployment.** Root `next-app`; production public variables set before build; production callbacks allowed in Supabase. Test the literal returned public URL, then put actual links in README/submission.
5. **Complete genuine AI evidence.** Recover at least five additional actual prompts covering scaffolding/frontend/backend/debugging, and evidence of ChatGPT plus Codex/Claude Code. The single multi-phase audit request cannot be counted six times.
6. **Confirm school facts.** Current office hours, rooms, procedures, contacts and school statements should be reviewed by the appropriate school staff. Existing text was preserved rather than invented or silently replaced.
7. **Complete physical/native and final demonstration checks.** Test native Android/iOS releases, real touch pinch, email confirmation and account switching on the intended devices. No automatic mobile deep-link login or real-time sync is claimed.
8. **Record the presentation and submit required items.** Use `PRESENTATION_CHECKLIST.md` in the PDF order. Confirm actual course dates and bonus amount with the instructor; neither is specified definitively in the provided guide.

## Final submission checklist

- [x] Original application inspected and preserved; revised scope read.
- [x] Local Next.js implementation and Flutter shared-backend code prepared.
- [x] Three-related-table schema, RLS and original-content seed prepared and locally tested.
- [x] Targeted local tests and builds executed; meaningful defects fixed.
- [x] README, audit, manual test plan, genuine AI evidence template and ordered presentation checklist prepared.
- [ ] Real hosted registration/login/logout, protected pages and email flow tested.
- [ ] Actual frontend favorite/note CRUD and refresh persistence demonstrated.
- [ ] Same account/record verified in Flutter and web; two hosted users isolated.
- [ ] School operational information confirmed.
- [ ] Real GitHub repository/history/link reviewed and included.
- [ ] Approved live Vercel deployment/public URL and production database integration verified.
- [ ] At least six authentic prompt records and required AI tool evidence completed.
- [ ] Pre-recorded live-deployment presentation in title, description, modules, technologies, GitHub/deployment order completed.
- [ ] Official scope submission and all Week 17 deliverables actually submitted.

## Technical references consulted

- [Next.js installation and App Router requirements](https://nextjs.org/docs/app/getting-started/installation).
- [Supabase server-side Auth](https://supabase.com/docs/guides/auth/server-side).
- [Supabase PostgreSQL Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security).

These references informed implementation patterns; successful local tests, not documentation alone, support the scoped PASS entries above.
