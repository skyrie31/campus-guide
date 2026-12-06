# CampusGuide: New Student Campus Assistant

CampusGuide helps freshmen, transferees and new DNSC students find campus offices, understand procedures and access school information. The original Flutter app is retained alongside a new Next.js web frontend and shared Supabase integration.

## Independent public deployments — December 7

Deployment source through `4aedd44` is published. See the
[deployment guide and actual acceptance limits](docs/INDEPENDENT_DEPLOYMENTS.md).
Both frontends are public and independently tested with local servers stopped:

- [Next.js website](https://campus-guide-beryl.vercel.app).
- [Actual Flutter application](https://campus-guide-mobile.vercel.app).
- [GitHub source](https://github.com/skyrie31/campus-guide) and
  [genuine commit history](https://github.com/skyrie31/campus-guide/commits/main).

No verified production APK download is published. Additional local runtime/test/
result commits require fresh push approval; existing deployment approvals were
used for the two exact projects and reviewed source commits.

Next.js: Vercel project `campus-guide`, root `next-app`, Next.js preset, Node 24.x;
Production/Preview need only `NEXT_PUBLIC_SUPABASE_URL` and
`NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`, matching the reviewed public backend.
The CLI created the approved project; do not complete the old Import screen and
create a duplicate. Build/lint/types, 28 unit/security tests and nine public
production browser checks pass. Node 24 is pinned locally; the current cloud
build still uses Node 26 until that additional commit is approved/pushed.

Flutter Web is deployed independently as `campus-guide-mobile`:

```powershell
python scripts/build_flutter_site.py
python scripts/build_flutter_site.py --verify-only
python scripts/serve_flutter_site.py
```

The builder validates hosted public configuration, compiles the actual Flutter
app and prepares `build/flutter-site/.vercel/output`. Its responsive same-origin
phone presentation is desktop decoration; touch/mobile browsers fill the screen.
It is not embedded in Next.js or Android. Callback/restart/expired-link checks
pass using isolated HTTP, not actual hosted account acceptance.

For Android, run `python scripts/create_android_signing.py` yourself locally
(hidden password prompts), securely back up ignored signing material, then use
`python scripts/build_flutter_release.py`. The existing debug-signed evaluation
APK is not a production release. Actual native/Auth acceptance and publication
approval are required before release preparation/public download activation.
The website accepts only verified versioned GitHub asset metadata; no placeholder
download is enabled. Exact production Supabase URLs were separately approved and
user-reported saved. Real Flutter Login still receives `email_not_confirmed`.
One approved Register request received 200/correct redirect, but no email arrived.
Custom SMTP is disabled; verified sender/provider setup is the next guided step.
SMTP secrets belong only in hosted Supabase settings. Keep confirmation and RLS enabled. Original
module acceptance remains 4/7; hosting does not resolve its remaining evidence/facts.

## Latest reviewed publication checkpoint

December 5, 2026: the 10 completed local commits through `858b05d` were normally published to [the existing GitHub repository](https://github.com/skyrie31/campus-guide). The public 29-commit source history and complete 479-file tree matched locally; 11 public source files were compared byte-for-byte. This documentation follow-up records that result; see [publication review and remaining requirements](docs/GITHUB_PUBLICATION_UPDATE.md) and Git history for the current tip.

Both apps now have private account customization, avatar management, verified account-security flows, logout confirmation and distinct personal-note cards. Account confirmations are centered and responsive. Login/session handling preserves protected routes; Next.js server-side verification requires network access to Supabase. The separately approved profile/private-avatar migration was user-applied and its configuration verified; the campus-addition/navigation migrations remain prepared only. Comprehensive hosted acceptance is still separate from isolated tests.

Fresh publication checks: **75 Flutter tests passed (2 opt-ins skipped), 21 web unit/database tests passed, 79 browser tests passed (2 duplicate-viewport skips)**; analysis, lint, typecheck and production web build passed. No APK, populated configuration, signing key, private student data or raw temporary test output is published. Native-device/release-signing, comprehensive hosted A/B acceptance and Vercel remain pending. Both apps use the existing shared Supabase backend; no new hosted changes occurred during publication.

## Earlier web, shared data and walking-directions checkpoint

December 5, 2026: the local implementation now includes the redesigned public website/student dashboard, structured Ask Campus, owner-only private search and shared map-based walking directions. The reviewed local catalog contains **147 records: 65 locations, 6 procedures, 60 FAQs and 16 information entries**. All 25 original IDs/bodies are preserved. The 122 additions and three related read-only navigation tables are **prepared migrations, not hosted changes**. New entries cannot be saved until their shared IDs are published. Routes state **“Map-based guidance — physical verification pending.”** Unreliable pathway connections show map positions without speculative directions.

See [web completion report](docs/WEB_UI_REDESIGN.md), [data inventory](docs/CAMPUS_DATA_INVENTORY.md), [source review](docs/CAMPUS_DATA_VERIFICATION.md), [shared navigation](docs/CAMPUS_NAVIGATION_GRAPH.md), [module parity](docs/MODULE_PARITY_AUDIT.md) and the [actual verification receipt](docs/verification/web-expansion/results.json). These source commits were subsequently approved and published as recorded above. Hosted campus additions/navigation, APK publication and Vercel deployment remain separate approval gates.

Flutter remains mandatory-login; Next.js public browsing remains available to guests. Both use the existing shared Supabase account/backend. Private synchronization remains refresh/resume based. Actual hosted A/B synchronization and native Android runtime acceptance are still outstanding.

Actual checks passed: Flutter analysis, 66 tests (two opt-ins skipped), configured web/APK builds, fourteen web unit/database tests, ESLint, TypeScript and production compilation. The production browser suite passed 46 tests (two duplicate matrix runs skipped); a separate final seven-width/caption check also passed. All 625 Dart/TypeScript route statuses, paths and instruction texts matched. A 38-capture Flutter rendered walkthrough used only intercepted synthetic fixtures. GET-only SDK checks still matched all 25 hosted originals and denied anonymous private reads. See the receipt for command scopes and limitations.

### Run the updated applications locally

```powershell
# From the repository root, using the existing ignored public client config:
flutter run -d edge --web-hostname=127.0.0.1 --web-port=4300 --dart-define-from-file=.env.flutter.json
# Or, with a connected Android device:
flutter run --dart-define-from-file=.env.flutter.json

cd next-app
npm.cmd ci
npm.cmd run dev
```

Open `http://127.0.0.1:3000`. Explore the map without web login; try **Get Directions**, Ask Campus, Search and `/download`. Sign in only for private saved records. Existing ignored `next-app/.env.local` remains required for the shared hosted service. Never place secret/service-role keys in either client configuration.

The locally compiled Android **1.1.0+2** evaluation APK uses the existing debug signer, verified minimum Android API 24 (Android 7.0). No release keystore exists. To regenerate the real local download metadata after a successful configured build:

```powershell
flutter build apk --release --dart-define-from-file=.env.flutter.json
python scripts/prepare_android_download.py
```

`/download` offers a working local evaluation download only when this exact verified file/ignored metadata are present. A fresh checkout shows an honest unavailable notice. Proper release signing, application ID review, device installation tests and approval are required before a public GitHub Release. No APK binary or populated configuration is committed.

## Previous Flutter verification and publication checkpoint

December 5, 2026: the existing redesign passed fresh analysis, 61 local tests, configured web/debug Android builds and the 36-capture isolated browser walkthrough. A separate GET-only Flutter SDK test matched all 25 hosted records. Native Android and live authenticated cross-platform acceptance remain unverified. The approved normal GitHub push succeeded at `f50ab20`; public history, all 369 file-tree entries and 32 source/documentation contents matched the local commit. The genuine results-documentation follow-up is published under the same approval and reverified before handoff. See [finalization and publication](docs/FLUTTER_FINALIZATION_PUBLICATION.md). The later historical sections describe their original checkpoints. No Next.js redesign, hosted mutation, Vercel deployment or APK release is included.

## Official modules

1. User Authentication: register, log in and log out for personal records.
2. Home and Navigation: quick access to campus resources.
3. Campus Map and Location: original DNSC map with zoom/pan/full-screen, search, category filters and location details.
4. Student Procedures: requirements, ordered steps and responsible offices.
5. Ask Campus / FAQ: rule-based whole-word matching, including the ID abbreviation.
6. School Information: existing background, vision, mission, values, institutes and contacts.
7. Favorites and Personal Notes: account-owned saved locations/procedures and note CRUD.

## Configuration status

The initial workspace contained Flutter only. The approved Next.js/shared backend implementation is now published at [skyrie31/campus-guide](https://github.com/skyrie31/campus-guide). The user applied the approved migration and original 25-record seed to the selected hosted Supabase project. Both clients' read-only SDK checks and actual local Next.js public pages reached that catalog. Later approved publication results are recorded in the latest checkpoint above. No Vercel deployment has occurred.

The two hosted-configuration commits were subsequently approved and published through `117d708`; public history/source and synchronized local/upstream branches were verified. Authentication/authorization testing is now in progress under separate approval. The remaining hosted definition gaps are closed: seventeen columns, defaults/nullability, complete trigger-function source and non-bypass role flags match the migration. Four guest/validation/error browser checks passed, with no real signup/login performed by those tests. Controlled A/B registration, confirmation, real sessions and authorization results remain pending in [the phase report](docs/AUTHENTICATION_AUTHORIZATION_TESTING.md). New testing-phase commits need separate publication approval.

Flutter now requires a confirmed account for **all seven modules**. Startup shows the preserved splash, validates any restored session, then opens Login or authenticated Home. Logout clears the old route stack and returns to Login. Flutter Guest Mode and device-favorite fallback have been removed; existing device data is preserved without automatic access, upload or deletion. Next.js keeps its existing public Guest Mode. See [mandatory Flutter authentication and configuration](docs/FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md) for the actual root cause, launch setup and tests.

Signed-in clients use the same Supabase Auth/project and shared saved records. Web users can select **Refresh saved records**; Flutter also supports refresh/pull-to-refresh and reloads on app resume. Account changes clear private UI and open note editors. Synchronization is refresh/resume based, not realtime. See [Guest Mode changes and actual tests](docs/GUEST_MODE_IMPLEMENTATION.md). Live same-account Flutter/web personal-record acceptance remains unverified. The December 4 Flutter phase passed analysis, 52 local tests, the web release build and a debug APK build; native device execution remains unverified. Dedicated Login/Register, session-gated startup and logout stack reset are implemented locally.

## Technology and structure

- Mobile: Flutter/Dart, Material Design, InteractiveViewer, supabase_flutter; Supabase SDK session persistence; legacy device favorites remain untouched and inaccessible.
- Web: Next.js 16 App Router, TypeScript, React 19, Tailwind CSS 4, Supabase SSR cookie clients and reusable server/client components.
- Backend: Supabase Auth, PostgreSQL and owner-only RLS.
- Tests: Flutter, Node test runner, isolated PostgreSQL through PGlite, Playwright with installed Edge.

```text
lib/                  Existing Flutter app and new backend/account/notes code
assets/images/        Original logo and DNSC map
next-app/             Next.js application; intended Vercel project root
supabase/migrations/  Applied initial schema; preserve it and use new migrations for future changes
supabase/seed.sql     Original catalog, preserving existing matching IDs
scripts/              Catalog exporter and dependency-version pinning utility
docs/                 Audit, AI evidence, test and presentation checklists
```

## Database schema

| Table | Keys and relationships | Access |
| --- | --- | --- |
| `campus_content` | `id` PK; procedure `location_id` FK references a location in this catalog | Public read; no student writes |
| `favorites` | `(user_id, content_id)` PK; FKs to `auth.users` and `campus_content` | Owner read/create/delete |
| `personal_notes` | UUID PK; user FK; composite `(user_id, content_id)` FK to owner's favorite | Owner full CRUD |

The composite FK prevents cross-account note attachment. Unique favorites prevent duplicates. Notes require 1-2000 trimmed characters. Removing a favorite cascades its notes after UI confirmation; account deletion cascades personal records. Official content administration stays outside student clients.

## Local installation

Prerequisites: Flutter compatible with Dart `^3.13.2`, Node.js 24 (tested), npm. Client apps require only a **public** project URL and publishable key.

From the workspace root:

```powershell
flutter pub get
flutter run -d edge --web-hostname=127.0.0.1 --web-port=4300 --dart-define-from-file=.env.flutter.json
```

Start the web preview:

```powershell
cd next-app
npm ci
if (-not (Test-Path .env.local)) { Copy-Item .env.example .env.local }
npm run dev
```

Open `http://127.0.0.1:3000`. Public preview pages work with blank variables. Stop a server before starting another on that port.

### One Supabase project for both apps

1. Reuse the existing CampusGuide hosted project; do not create a duplicate. The user reports Free plan/Tokyo/Healthy. Obtain the Project URL and publishable key from Connect or Settings ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ API Keys; keep the database password private.
2. The approved `supabase/migrations/202612040001_campusguide.sql` and `supabase/seed.sql` have already been applied to that project. Do not rerun the migration. A fresh environment requires inspection with `supabase/verification/01_preflight.sql`, review and explicit approval before hosted SQL. `02_schema_and_counts.sql` is a read-only metadata/count report. Preserve applied migrations; use a new migration for future schema changes. See [actual hosted results](docs/HOSTED_SUPABASE_CONFIGURATION.md).
3. Copy the public project URL and **publishable key** into the files below. Never use an `sb_secret_`, service-role key or database password in either app.
4. Keep email/password confirmation enabled and preserve the current Site URL/web `/auth/callback` entries. Flutter implements a separate Android PKCE callback `com.campusguide.app://auth/callback` and a browser-origin callback such as `http://127.0.0.1:4300/?campusguide_auth=callback`. **The two redirect additions were explicitly approved and user-reported saved; actual email/native acceptance is recorded separately** in [the callback setup and evidence](docs/FLUTTER_CONFIRMATION_REDIRECTS.md). Both Edge launch profiles use this fixed preview port. No hosted settings were changed automatically.
5. Restart Next.js after changing `.env.local`; rebuild/restart Flutter after changing its compile-time defines. Use the **same account** on both platforms.
6. Complete `docs/MANUAL_TEST_PLAN.md` with two dedicated test accounts before claiming hosted security or synchronization is verified.

| Local file | Variable | Value type |
| --- | --- | --- |
| `next-app/.env.local` | `NEXT_PUBLIC_SUPABASE_URL` | Same public HTTPS project URL |
| `next-app/.env.local` | `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Public publishable key |
| `.env.flutter.json` | `SUPABASE_URL` | Same public HTTPS project URL |
| `.env.flutter.json` | `SUPABASE_PUBLISHABLE_KEY` | Same public publishable key |

Flutter now bundles the existing project's **public URL and publishable key** in `lib/services/public_client_configuration.dart`. Students never configure environment files. Default VS Code F5, Run Without Debugging and lib CodeLens use the bundled configuration; explicit `(configured)` profiles still pass the ignored JSON file. Plain terminal commands use the same defaults. If either Dart define is supplied, both are required and validated; a blank, incomplete or invalid override fails safely instead of silently falling back. Compile-time changes require a new build; hot reload cannot change them. [Dart compilation environments](https://dart.dev/libraries/core/environment-declarations), [Supabase public client keys and RLS](https://supabase.com/docs/guides/getting-started/api-keys).

From the project root:

```powershell
flutter run
flutter run -d edge
flutter build web --release
flutter build apk --debug
# Optional paired development overrides; never a runtime asset:
flutter run --dart-define-from-file=.env.flutter.json
# Validate the bundled production identity without building:
dart scripts/validate_flutter_configuration.dart --production
# Production: requires private, ignored android/key.properties + existing keystore.
python scripts/build_flutter_release.py
# Optional production define file must match the approved project exactly:
python scripts/build_flutter_release.py --config-file .env.flutter.json
# Explicit LOCAL evaluation only when a private release signer is unavailable:
python scripts/build_flutter_release.py --allow-debug-signing
python scripts/prepare_android_download.py
```

The release script fails before compilation on invalid/mismatched configuration, missing production signing or unavailable hosted Auth/catalog. It snapshots only validated public fields into ignored `tmp/release/`, passes the snapshot explicitly, verifies the actual APK version/signature/Internet permission and public configuration in every compiled ABI, rechecks the hosted project, and writes checksum/source metadata only after success. A failed attempt invalidates download availability while preserving the older APK. Direct Gradle release tasks also reject missing signing unless evaluation signing is explicitly selected. Private `android/key.properties` uses `storeFile`, `storePassword`, `keyAlias`, `keyPassword`; use the existing approved distribution key, never commit it or invent a replacement signer for an installed release. [Flutter Android release signing](https://docs.flutter.dev/deployment/android).

The local development website serves only the APK matching current verified metadata, source hashes and SHA-256. Production downloads additionally require approved publication, release signing, native installation and Auth acceptance; this phase publishes nothing. Missing artifacts/old manifests/stale source return no download. Environment/test credential files, signing files, browser sessions, APKs and populated manifests remain ignored. Public defaults are intentional client code; RLS and verified user sessions remain the authorization boundary.

December 6 verification: actual `flutter run -d web-server` debug startup and release web startup passed **without defines** at phone/landscape/tablet sizes. SDK initialization and hosted 25-record reads passed. The release-mode APK `1.1.1+3` was built and verified with the explicit evaluation signer; private production signing and Android installation remain pending because no key/device/emulator is available. VS Code profile arguments are inspected; actual F5/Run Without Debugging clicks and native device behavior are not claimed. See [current configuration/build/Auth evidence](docs/FLUTTER_CONFIGURATION_RELEASE_FIX.md).

The hosted report confirms `campus_content` **25**, `favorites` **0**, `personal_notes` **0**, RLS enabled on all three tables and intended owner policies/grants. Both client roles have read-only official-content access. Anonymous private reads were rejected. Auth settings enable email/signup and require email confirmation. The user confirmed Site URL `http://127.0.0.1:3000` and both local `/auth/callback` URLs above. Earlier user-reported Student A email/login observations are recorded in `docs/AUTHENTICATION_AUTHORIZATION_TESTING.md`; comprehensive real-session/callback and A/B acceptance remain pending.

## Testing and builds

From the root:

```powershell
flutter analyze
flutter test
flutter build web --release
dart run scripts/export_catalog.dart
```

The exporter preserves 25 original records into the preview JSON and SQL seed without remote writes. Supabase becomes the shared runtime content source once configured. Avoid editing only one platform's fallback copy after database content changes.

From `next-app`:

```powershell
npm run lint
npm run typecheck
npm test
npm run build
npm start
```

With the production server running, execute `npm run test:e2e` in another terminal. These tests use installed Microsoft Edge at desktop, tablet and mobile sizes. Results/screenshots go into ignored `next-app/test-results/`. Emulation does not establish native iOS/Safari behavior.

`npm test` verifies schema, CRUD and RLS in isolated PostgreSQL with simulated Auth identities; it never contacts Supabase. Hosted acceptance is separate. See `docs/FINAL_PROJECT_AUDIT.md` for actual results and limits.

Explicit read-only hosted checks (use only the intended configured project):

```powershell
# Repository root
flutter test test/hosted_connectivity_test.dart --dart-define-from-file=.env.flutter.json --dart-define=RUN_HOSTED_CONNECTIVITY=true
# From next-app
npm run check:hosted
```

Both passed against the 25-record hosted catalog. The ordinary Flutter suite intentionally skips its hosted test. The public browser cases now work with either the configured catalog or preview data; opt-in guest/authenticated cases have separate scope. Guest Mode verification passed 22 local Flutter tests, five web/database tests and 36 responsive browser checks, including nine synthetic signed-in cases. See `docs/GUEST_MODE_IMPLEMENTATION.md` for the separate loopback Auth/SSR fixture commands and evidence limits; simulated sessions are not hosted Auth/CRUD/synchronization acceptance.

## GitHub and Vercel

Local version control is initialized on `main`. The honest current-state baseline is `1e3e897e87fc3563e789428a34cb01073bd1c62b` (`chore: establish current CampusGuide implementation baseline`), created after the user's explicit approval. This records the existing implementation rather than reconstructing earlier development history. The configured author/committer identities were verified, and no dates or identities were overridden. Future completed features, fixes, configuration changes and test improvements require specific commits under `AGENTS.md`.

The verified GitHub destination is [skyrie31/campus-guide](https://github.com/skyrie31/campus-guide), a public repository owned by `skyrie31`. It is configured as local `origin` for fetch and push: `https://github.com/skyrie31/campus-guide.git`. Read-only Git/API checks found the repository empty before publication. The existing Git Credential Manager identity matches `skyrie31`, and the GitHub API reports repository push permission. No credential values were printed or committed.

**Publication verified after explicit approval.** Local `main` tracks `origin/main`. The initial publication head was `cfea11b49c8fd1ffc47d120526a9ded979ae2f20` (`docs: prepare verified CampusGuide GitHub publication`), preserving both original local commits. Live Git refs and unauthenticated GitHub API checks confirmed the same commit chain, the exact canonical Git tree and all 241 file entries at that checkpoint. Public README, Flutter/Next.js source and migration contents were also compared byte-for-byte with their committed blobs.

This results-documentation commit records those observed checks; [the live commit history](https://github.com/skyrie31/campus-guide/commits/main) includes subsequent genuine verification documentation. See `docs/GITHUB_PUBLICATION_REVIEW.md` and `docs/verification/github-publication.json` for scoped evidence, and `docs/VERSION_CONTROL_REVIEW.md` for the earlier local setup. Collaboration reviews and branch protection are not inferred from successful publication.

Preserve any authentic original history recovered later and inspect it before integration. Do not force-push or overwrite remote history. No public Vercel deployment URL has been verified.

The signed academic proposal remains in its original local path and is excluded from Git, along with private student-record folders, populated environment files, signing material, dependencies and generated outputs. Keep it locally for reference; the official module scope remains documented in this README and `AGENTS.md` for fresh checkouts. The unsigned guidelines and reviewed public-app screenshots remain versioned.

After approval for deployment, import the real GitHub repository into Vercel with:

- Framework: Next.js; root directory: **`next-app`**, not Flutter's `web` directory.
- Install: `npm ci`; build: `npm run build`; output: Next.js default. Node 24 was tested locally.
- Set both `NEXT_PUBLIC_SUPABASE_*` variables in the intended environments **before build**. Redeploy when these compiled client values change.
- Add the actual production Auth callback URL to Supabase and test public access, authentication and CRUD against that URL.
- Record the real repository/deployment URLs here and in the submission after verification.

Standard Next.js hosting needs no `vercel.json`. No Sites hosting project was registered; this work prepares the requested local source for Vercel.

## Known limitations and submission

- Hosted catalog reads and reported RLS/ownership/grants are verified within the configuration review. Hosted authenticated Auth/RLS behavior, refresh persistence and personal-record consistency remain NOT VERIFIED.
- Native Android/iOS/macOS release builds and physical touch-pinch tests are not verified. Flutter web release build and widget tests were used locally.
- The supplied map is an interactive image; it has no GPS or invented marker coordinates.
- School text is preserved; office hours, room assignments, contacts and requirements need school confirmation.
- Account notes are online-only; cross-device changes appear after refresh/pull-to-refresh. There is no automatic legacy-favorite migration or real-time sync.
- GitHub destination/owner, approved publication, upstream tracking and public source/history are verified. Historical collaboration/review evidence, branch protection, Vercel configuration and live deployment remain unverified.
- Eight authentic task-prompt records are available here. Required lifecycle/tool coverage and evidence of ChatGPT plus Codex/Claude Code still need team verification. Approval/debugging follow-ups are retained with their original record rather than counted separately.

Use `docs/PRESENTATION_CHECKLIST.md` for the required video/submission order, `docs/AI_ASSISTED_DEVELOPMENT.md` for genuine prompt evidence, and `docs/FINAL_PROJECT_AUDIT.md` for the compliance assessment and remaining actions.

## December 5 complete Flutter redesign

All seven modules now use a shared native Material 3 design system, bundled DM Sans/Source Serif 4 fonts, adaptive bottom navigation/rail, task-specific lists/articles/maps and redesigned auth/private-record forms. Mandatory Flutter authentication and the current email-confirmation setting remain intact. Next.js, shared RLS/schema, original catalog and logo/map were preserved. See [redesign report](docs/FLUTTER_UI_REDESIGN.md), [design system](docs/FLUTTER_DESIGN_SYSTEM.md) and [actual responsive results](docs/FLUTTER_RESPONSIVE_VERIFICATION.md). Configured web release and Android debug builds passed; native runtime and live authenticated cross-platform acceptance remain unverified. This phase is local only; new pushes, hosted configuration changes and deployment require approval.
