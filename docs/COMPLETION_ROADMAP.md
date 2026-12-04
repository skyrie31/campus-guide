# CampusGuide completion roadmap

Updated December 4, 2026 (Asia/Manila). This roadmap follows the revised proposal and IT415 guidelines. It continues the existing application; no new scaffolding is planned. See `VERSION_CONTROL_REVIEW.md` for the current Git-phase evidence and `FINAL_PROJECT_AUDIT.md` for the earlier application audit.

## Current checkpoint

- Local Flutter/Next.js/Supabase code, migration/seed, tests and audit documentation exist.
- The prior phase recorded 14 Flutter tests, five web/database tests and nine browser checks passing, plus successful local builds. Those are historical local results; this Git phase does not claim fresh hosted or native tests.
- No original project Git metadata was recovered in the bounded search; three folders were inaccessible. After explicit approval, local initialization on `main` and the reviewed 238-file baseline succeeded: `1e3e897e87fc3563e789428a34cb01073bd1c62b`. Signed academic originals/private records are excluded from Git but preserved locally. Staged credential/whitespace checks and 40 ignore checks passed; no remote is configured.
- Hosted Supabase, remote GitHub publication, native release/device testing and Vercel deployment are NOT VERIFIED.
- **Stop after the local Git phase. Do not configure hosted Supabase until the user explicitly approves that next phase.**

## 1. GitHub setup

**Status: PARTIALLY IMPLEMENTED.** Local repository setup and baseline are complete. GitHub destination, authentication, publication/collaboration and a push remain NOT VERIFIED and unauthorized. See `VERSION_CONTROL_REVIEW.md` for exact local evidence.

1. Locate any original checkout, backup, Git bundle or GitHub repository supplied by the team; preserve authentic history if recovered.
2. If no history is available, obtain confirmation for `git init -b main` and one clearly labeled baseline of the existing implementation. Use the configured author; no invented historical commits.
3. Review every candidate, run credential/ignore checks and inspect the staged diff before committing. Keep future genuinely independent work in specific commits, as required by `AGENTS.md`.
4. Obtain the exact GitHub owner/repository URL and visibility. Check whether it exists and has commits before attaching a remote. Authenticate locally without sharing a PAT/password in chat.
5. Obtain explicit approval before creating a hosted repository or pushing. Fetch/read remote history first if applicable; do not force-push or overwrite it.
6. Verify the actual remote URL, published branch/commit, collaborators and any real branch protection/review setup. Add only verified links to README/submission.

**Exit evidence:** real local history and clean working tree; verified remote owner/URL, successful approved push and visible commits. A new baseline does not recover the team's past development/collaboration history.

## 2. Hosted Supabase configuration

**Status: NOT VERIFIED. Separate approval required before starting.**

Locate/reuse an existing project before creating a dedicated test project. Inspect its current schema before reviewing/executing migrations; do not overwrite unknown tables. Apply approved schema/seed only to the selected environment. Configure email/password Auth, Site URL/callback allowlist and email delivery. Set the same public project URL/publishable key in both apps using ignored local environment files. Do not expose service-role keys or database passwords. Production database changes require separate approval.

**Exit evidence:** identified environment, migration/seed results, expected related tables/constraints/RLS/grants, configured public-value file paths (no secret values), both clients reaching the same project.

## 3. Authentication and security testing

**Status: NOT VERIFIED for hosted behavior.**

Use two dedicated accounts A/B and isolated records. Execute registration, email confirmation, login/logout, validation, expired session and protected-route tests. Verify account switching/back navigation clears personal data. Test owner-only visibility, rejected forged ownership, cross-owner relationship constraints and denied student/anonymous official-content writes through real sessions. Follow `MANUAL_TEST_PLAN.md` and retain sanitized actual results.

**Exit evidence:** actual hosted Auth/JWT/RLS results and resolved failures. Mock identities/local SQL tests alone do not satisfy this phase.

## 4. Cross-platform CRUD and synchronization testing

**Status: NOT VERIFIED against a shared hosted backend.**

Through the website, create/read/update/delete notes linked to saved locations/procedures; verify duplicates, deletion confirmation, validation/errors and persistence after refresh. Use the same account in Flutter, refresh/pull-to-refresh, and verify web/mobile changes in both directions. Test account B isolation and failed network/retry behavior. Keep device-only favorites distinct and never silently import them.

**Exit evidence:** real UI operation/refresh matrix for both platforms, shared record IDs and persistence, no unauthorized access, isolated test-record cleanup only.

## 5. Native Flutter testing and APK build

**Status: NOT VERIFIED.**

Check installed Android/Flutter tooling and target device/emulator. Test navigation, all seven modules, real touch pan/pinch/full-screen/back behavior, forms, session restoration and cloud records on native Android. Run analysis/tests relevant to changes and `flutter build apk --release` with approved local public configuration. Keep APKs and signing credentials out of Git. Review the existing debug signing/release setup before claiming a distributable signed release; do not invent signing material or upload artifacts without approval. iOS/macOS testing is separate when the required hardware is available.

**Exit evidence:** actual device/emulator identity, observed results, APK path/hash/build result and honest signing limitations.

## 6. Vercel deployment

**Status: NOT VERIFIED. Explicit deployment approval required.**

Use the actual GitHub repository and `next-app` root. Verify supported Node version, install/build commands and public Supabase variables before building. Confirm production Auth callbacks and HTTPS. Deploy only after approval, then exercise public routes, Auth, CRUD/refresh, security and responsive layouts against the literal deployed URL. Configure production databases only with separate approval.

**Exit evidence:** actual deployment URL, source commit, build/deployment logs and tested production behavior. Local build success is insufficient.

## 7. Final system improvements

**Status: PARTIALLY IMPLEMENTED; driven by remaining test findings.**

Fix verified defects incrementally within the seven-module scope, commit each completed fix/test/configuration change, and run appropriate regressions. Confirm office hours, rooms, contacts and procedures with school sources. Check readable responsive layouts, keyboard behavior, loading/empty/error/success states, navigation and dependency/credential checks. Preserve the original assets and data; update the audit with evidence rather than broad claims.

**Exit evidence:** no unresolved mandatory defects in the intended presentation environment, current fact-review record and scoped regression results.

## 8. AI documentation

**Status: PARTIALLY IMPLEMENTED.**

This request is the second genuine prompt record in this workspace once recorded. Recover at least four more authentic records, ensuring the complete set covers initial scaffolding, frontend, backend/database and debugging/refactoring across the project's life. Include actual prompt, purpose, tool, team evaluation and modifications. Evidence of ChatGPT plus Codex or Claude Code is required; two Codex prompts alone do not establish that coverage. Never invent missing conversations or split a prompt into multiple records.

**Exit evidence:** six or more authentic records with required tool/phase coverage, evaluated and understood by the team.

## 9. Presentation and submission verification

**Status: PARTIALLY IMPLEMENTED.**

Use `PRESENTATION_CHECKLIST.md`. Record the actual live application in the required order: title; problem/users/description; official modules; frontend/backend technologies; real GitHub history/integration, then live deployment. Demonstrate Auth, map/search/procedures/FAQ/information, web CRUD/refresh, cross-platform records and access control. Verify repository/deployment links on presentation day, complete scope submission and six-record AI documentation, and confirm the instructor's actual due dates/bonus amount.

**Exit evidence:** real pre-recorded video, accessible verified URLs, final audit/checklists and submission receipts. No fabricated presentation or deployment evidence.
