# CampusGuide requirements audit and implementation plan

Audit date: December 4, 2026 (Asia/Manila). Sources: both PDFs in `lib/services/docs` and the actual workspace. Local web/backend implementation approved in this conversation.

## Baseline findings

| Requirement | Initial status | Evidence |
| --- | --- | --- |
| Flutter campus modules | PARTIALLY IMPLEMENTED | Map, locations, procedures, FAQ, information and device favorites exist; runtime regression testing pending. |
| Registration/login/logout | NOT IMPLEMENTED | No authentication service, screen or dependency. |
| Next.js frontend | NOT IMPLEMENTED | No package.json, App Router or TypeScript files. |
| Supabase, relational schema and RLS | NOT IMPLEMENTED | No client, environment configuration, schema or migrations. |
| Personal notes CRUD and account sync | NOT IMPLEMENTED | Favorites use SharedPreferences; no notes model. |
| GitHub history and Vercel | NOT VERIFIED | Workspace has no .git directory, remote or deployment configuration. A remote service may exist elsewhere. |
| README | FAIL | Flutter starter text only. |
| Six authentic AI prompt records | NOT IMPLEMENTED | No existing prompt documentation found. |

The general guidelines allow alternative stacks with a Next.js/Supabase bonus. The approved revised proposal specifically commits to Flutter plus Next.js and Supabase, so that combination is the implementation target. Proposal names Tailwind CSS; include it in the new frontend.

## Priorities and verification gates

1. Preserve assets and all 25 original catalog records; prepare a reproducible seed without inventing school facts. Flag existing operational information for school review.
2. Add a local Next.js App Router application with accessible responsive navigation and all seven approved modules. Keep public catalog available without credentials and clearly disclose preview data.
3. Prepare a shared relational Supabase schema with foreign keys, unique favorites, note constraints and owner-only RLS. Official content is read-only for students. Do not apply migrations remotely.
4. Integrate Flutter authentication, cloud favorites and notes while retaining device favorites when backend configuration is absent. Never silently upload device records into an account.
5. Correct verified search defects, persistence errors and asynchronous UI issues. Add meaningful regression tests.
6. Run Flutter analysis/tests/web build, Next.js lint/typecheck/tests/production build and browser checks. Distinguish local public-page verification from unverified live Auth/RLS/persistence.
7. Document exact evidence, setup, grading risks, presentation order and submission blockers in FINAL_PROJECT_AUDIT.md. Do not fabricate commits, prompt history, account tests or deployment results.

## External gates

Supabase URL and public key, a dedicated test project and two test accounts are unavailable. Creating projects, executing production SQL, pushing and deploying require user action/approval. Finish local code, scripts and reviewable documentation first.

Later checkpoint, December 4, 2026: the original baseline/gates above are historical. GitHub publication was approved and verified. The user subsequently supplied matching ignored public client configuration and separately approved/applied the hosted migration/seed and local Auth URLs. Initial hosted catalog/metadata/client reads now pass; comprehensive hosted Auth/CRUD/synchronization, native testing and deployment still require their remaining phases. See `HOSTED_SUPABASE_CONFIGURATION.md` and `COMPLETION_ROADMAP.md` for current evidence and approval gates.
