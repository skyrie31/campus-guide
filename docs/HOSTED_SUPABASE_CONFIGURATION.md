# Hosted Supabase configuration review

December 4, 2026 (Asia/Manila). Scope: the selected CampusGuide project, existing migration and original catalog, ignored public client configuration, Auth preparation and initial read-only connectivity. This is not comprehensive authenticated CRUD/security/synchronization acceptance or a deployment.

## Environment and approvals

The user reports a Healthy CampusGuide project on the Free plan in Northeast Asia (Tokyo). The friendly project name, plan and region were not independently read from an administrative API. Public API checks reached the project configured in both local clients. No second project was created.

- `next-app/.env.local`: `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`.
- `.env.flutter.json`: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`.

Both files contain matching public client values, are ignored by Git, and are never included in this evidence. Only an HTTPS project URL and a publishable key were used; no database password, service-role key, secret key or access token was requested or used. Obtain public values from the project's Connect panel or Settings → API Keys. Do not overwrite already populated local configuration with an example.

The user explicitly approved the existing migration and seed after a read-only preflight returned five absent objects. They ran the two SQL Editor operations separately and reported success. They separately approved local Auth URL settings and confirmed saving each dashboard step. No further hosted SQL, account creation, personal CRUD, push or deployment was authorized/performed in this phase.

## Database results

| Table | Hosted count | RLS | Intended client access |
| --- | --- | --- | --- |
| `campus_content` | 25 | Enabled | Anonymous/authenticated SELECT only |
| `favorites` | 0 | Enabled | Authenticated owner's SELECT/INSERT/DELETE |
| `personal_notes` | 0 | Enabled | Authenticated owner's SELECT/INSERT/UPDATE/DELETE |

The hosted API independently returned all 25 original records, exactly matching every selected content field in `next-app/src/data/catalog.json`: four locations, four procedures, five FAQs and twelve information records. The post-migration catalog was empty; the post-seed catalog contains the expected IDs/content. The seed uses `ON CONFLICT (id) DO NOTHING`, contains no DELETE/UPDATE/DDL/security statements, and now wraps the existing inserts in one transaction. The exporter reproduces that wrapper without changing the catalog. No existing rows were overwritten or deleted by these statements.

The user transferred the complete result of `supabase/verification/02_schema_and_counts.sql` into an ignored local JSON file. Its ten sections were compared with the exact migration/seed executed in isolated PostgreSQL. All reported sections matched after accounting for PostgreSQL's version-dependent representation of NOT NULL constraints; the hosted report's twelve primary-key/foreign-key/check constraints were compared exactly. This adjustment did not change the hosted schema. PostgreSQL 18 introduced NOT NULL entries in `pg_constraint`; absence of those entries in this report alone does not establish absent column nullability. See [PostgreSQL release notes](https://www.postgresql.org/docs/18/release-18.html).

- Three primary keys: content ID, composite favorite owner/content, and note UUID. The composite favorite key prevents duplicate saves.
- Five foreign keys: procedure-to-content, favorite-to-content, both owner references to `auth.users`, and the note's composite reference to its owner's favorite. Official-content references restrict deletion; account/favorite removal cascades dependent personal records.
- Four checks: allowed content kinds, trimmed title length 1–200, object-valued details, and trimmed note length 1–2000.
- Five indexes: the three primary-key indexes, `campus_content_location`, and `personal_notes_owner_content`.
- Three enabled triggers: `validate_procedure`, `validate_favorite`, `personal_note_updated`.
- Two trigger functions: `validate_campus_reference`, `touch_personal_note`; reported as security invoker with an empty search path.
- Eight policies: one public catalog SELECT policy; three owner-only favorite policies; four owner-only note policies. Ownership uses `auth.uid() = user_id`; note UPDATE checks both existing and resulting ownership.
- Nine explicit role/table grants and all six effective role/table privilege rows match the migration. Neither client role has catalog INSERT/UPDATE/DELETE; anonymous clients have no private-table privileges; authenticated clients cannot UPDATE favorites.

Anonymous API reads of both private tables were independently rejected with HTTP 401 / SQLSTATE `42501`. The initial checker expected only 403; it was corrected because PostgREST maps unauthenticated insufficient-privilege errors to 401. No policy was loosened. See [PostgREST error mappings](https://docs.postgrest.org/en/stable/references/errors.html).

**Evidence limit:** this report contains keys/checks/indexes/triggers/policies/grants and function security configuration, not column defaults/nullability or full function bodies. The migration source was reviewed, but those omitted hosted details were not independently extracted. Hosted authenticated A/B behavior and mutation rejection remain NOT VERIFIED until the next approved phase. No test accounts or personal records were created here.

## SQL Editor warning investigated

The seed initially triggered a warning about a table named `Davao`; the user stopped before execution. The saved file was inspected completely: BEGIN, 25 INSERT statements, COMMIT, with no table creation or RLS changes. Supabase Studio's SELECT-INTO detector was reproduced against record `INFO002`: it matched SELECT in the INSERT query and “into Davao” inside quoted school-history text. This was a confirmed false positive for the reviewed seed.

For that exact seed, “Run without RLS” executes the existing SQL without adding RLS statements; it does not disable already enabled RLS. “Run and enable RLS” appends ALTER statements for detected tables and was inappropriate for the bogus table detection. The user ran the verified seed unchanged and reported success; the subsequent hosted report confirms all three tables still have RLS enabled. This is a query-specific finding, not advice to ignore future SQL warnings. Sources: [Studio detector](https://github.com/supabase/supabase/blob/master/apps/studio/lib/sql-event-parser.ts), [warning buttons](https://github.com/supabase/supabase/blob/master/apps/studio/components/interfaces/SQLEditor/RunQueryWarningModal.tsx), [RLS statement appending](https://github.com/supabase/supabase/blob/master/apps/studio/components/interfaces/SQLEditor/SQLEditor.utils.ts).

## Auth preparation

The public Auth settings endpoint returned HTTP 200: email provider enabled, signup allowed, email auto-confirm disabled (confirmation required). The dashboard originally had Site URL `http://localhost:3000` and no redirect entries. After explicit approval, the user confirmed these saved values:

- Site URL: `http://127.0.0.1:3000`.
- Redirect URLs: `http://127.0.0.1:3000/auth/callback` and `http://localhost:3000/auth/callback`.

Next.js already sends its originating browser URL plus `/auth/callback` and exchanges the PKCE code in that route. Both clients use the same Auth service through the matching project configuration. Keep web confirmation in the originating browser. Flutter users may confirm email then return to the app to sign in; automatic native deep-link login is not configured. Email delivery, SMTP restrictions, successful confirmation/login/session persistence and native callbacks are not demonstrated by settings alone. See [Supabase redirect configuration](https://supabase.com/docs/guides/auth/redirect-urls). No production callback or Vercel URL has been added.

## Actual checks and changes

| Check | Actual result |
| --- | --- |
| Preflight / migration / seed | User-reported five absent objects, then separate successful migration and seed runs; independently checked resulting public catalog and reviewed supplied metadata |
| Hosted catalog API | PASS: 25 exact original records, HTTP 200; both private reads denied |
| `npm run check:hosted` in `next-app` | PASS outside the network-restricted sandbox: JS client reads 25 exact records, matching Flutter configuration, private reads denied |
| Flutter opt-in hosted test | PASS: one test reads 25 exact records and parses the existing four model collections |
| Actual local Next.js pages in headless Edge | PASS: `/campus`, `/procedures`, `/information` HTTP 200 with 4/4/12 cards and no preview/catalog-error banners; `/ask` displays the ID FAQ; no forms submitted |
| `flutter analyze` | PASS: no issues |
| `flutter test --no-pub` | PASS: 14 ordinary tests; one hosted test intentionally skipped without opt-in |
| `npm run lint`, `npm run typecheck` | PASS |
| `npm test` | PASS: five isolated web/database tests; mock Auth identities, no hosted writes |
| `dart run scripts/export_catalog.dart` | PASS: 25 records; preview JSON unchanged; transaction-wrapped seed reproducible |

The first Flutter hosted assertion exposed descending ID order from the Dart client's default `.order('id')`. Made `ascending: true` explicit in the existing Flutter startup loader and test so catalog order agrees with the original data and web app. The revised hosted read passed. See [Dart order documentation](https://supabase.com/docs/reference/dart/order). Initial test diagnostics were refined to distinguish safe transport errors from catalog assertions without printing configuration.

Sandbox networking initially blocked client reads; approved execution outside it succeeded. Node's local test runner also hit an OS-user-information error in the sandbox and passed outside it. The first page checker counted a Next.js development announcement as an app alert; scoping alerts to application content corrected the checker and the pages passed without an application change. Next.js dev-generated type-reference changes were restored after stopping the server, and its generated `next-app/AGENTS.md` is ignored; root `AGENTS.md` remains the shared project policy.

No native application/device run, APK, production build/deployment, account flow, hosted CRUD or cross-platform personal-record synchronization result is claimed. The Flutter SDK read/model test is initial connectivity evidence, not native UI acceptance. No full preview browser suite was rerun against the configured backend because that suite explicitly expects unconfigured account pages.

Re-run the approved read-only checks from the appropriate directories:

```powershell
# Repository root; ordinary tests never enable this hosted check automatically.
flutter test test/hosted_connectivity_test.dart --dart-define-from-file=.env.flutter.json --dart-define=RUN_HOSTED_CONNECTIVITY=true

# next-app
npm run check:hosted
```

The sanitized receipt is `verification/hosted-supabase-configuration.json`. Raw dashboard transfers, local check scripts/results and populated configuration remain ignored. Preserve the original migration after application; any future schema correction requires a new migration and separate hosted approval. Follow `COMPLETION_ROADMAP.md` for the remaining phases and request approval before publishing this phase's local commits.

## File inventory and publication review

New versioned files: `supabase/verification/01_preflight.sql`, `supabase/verification/02_schema_and_counts.sql`, `next-app/scripts/check-hosted-connection.mjs`, `test/hosted_connectivity_test.dart`, this review, `docs/verification/hosted-supabase-configuration.json`, and `docs/ai-prompts/2026-12-04-hosted-supabase-request.txt`.

Modified versioned files: `.gitignore`, `AGENTS.md`, `README.md`, `lib/main.dart`, `scripts/export_catalog.dart`, `supabase/seed.sql`, `next-app/package.json`, `next-app/tests/database.test.ts`, `docs/AI_ASSISTED_DEVELOPMENT.md`, `docs/COMPLETION_ROADMAP.md`, `docs/FINAL_PROJECT_AUDIT.md`, `docs/IMPLEMENTATION_PLAN.md`, `docs/MANUAL_TEST_PLAN.md`, and `docs/verification/README.md`.

The 249-file candidate credential/privacy-pattern scan found zero matches. Twelve targeted Git ignore checks passed, including both populated client files, raw local results, signed proposal, generated Next instructions, dependencies/build outputs, student-record paths and signing material. The six tracked original asset/catalog/migration paths are unchanged; the original 25 seed statements are preserved exactly apart from the transaction wrapper. Git author name/email are configured. Pattern checks cannot independently certify privacy for arbitrary future documents; this phase adds only reviewed source/text/aggregate evidence, with no private student rows or signed academic uploads. Candidate and staged whitespace/content checks precede each actual local commit. Current-phase publication requires new approval; nothing is pushed automatically.

The independent Flutter fix/read-test commit is `de78d2d` (`fix(flutter): keep hosted campus content in ascending ID order`), created after its staged credential/whitespace review. The subsequent configuration/evidence commit records the remaining reviewed phase changes; obtain its literal hash from Git history rather than embedding a self-referential hash here.
