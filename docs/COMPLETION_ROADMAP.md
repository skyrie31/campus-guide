# CampusGuide completion roadmap

Updated December 4, 2026 (Asia/Manila). This roadmap follows the revised proposal and IT415 guidelines. It continues the existing application; no new scaffolding is planned. See `VERSION_CONTROL_REVIEW.md` for the current Git-phase evidence and `FINAL_PROJECT_AUDIT.md` for the earlier application audit.

## Current checkpoint

- Local Flutter/Next.js/Supabase code, migration/seed, tests and audit documentation exist.
- The prior phase recorded 14 Flutter tests, five web/database tests and nine browser checks passing, plus successful local builds. Those are historical local results; this Git phase does not claim fresh hosted or native tests.
- The approved local baseline and verification commits remain intact on clean `main` before this phase's documentation edits. Signed originals/private records remain excluded. `origin` now points to the verified public [skyrie31/campus-guide](https://github.com/skyrie31/campus-guide) repository; its owner is correct and read-only checks found zero remote refs/commits. The current GitHub sign-in matches `skyrie31` and has push permission.
- Both original commits passed a history-wide credential/privacy/artifact review: 476 path versions, 229 distinct file blobs, zero findings; all 40 ignore checks and four scanner regressions passed. See `GITHUB_PUBLICATION_REVIEW.md` for scope and limits.
- After explicit approval, documentation commit `cfea11b49c8fd1ffc47d120526a9ded979ae2f20` and both preserved commits were pushed. `main` tracks `origin/main`. Live Git refs, exact remote/local commit chain, canonical tree, all 241 initial-publication file entries, and public README/Flutter/Next.js/migration contents were verified. This results-documentation commit records the actual checks; final receipt publication is covered by the same explicit approval.
- Hosted Supabase, native release/device testing and Vercel deployment remain NOT VERIFIED. Historical development/collaboration, branch protection and review policies are not established by the publication alone.
- **Stop after the GitHub phase; do not configure hosted Supabase or deploy to Vercel without separate approval.**

## 1. GitHub setup

**Status: PASS for the requested connection/publication scope.** Correct origin/account verified; explicit approval received; ordinary push succeeded with upstream tracking; public source and matching history/tree verified. Actual results are documented and published under the approved phase. Original historical collaboration, PR reviews and branch protection remain NOT VERIFIED rather than fabricated. See `GITHUB_PUBLICATION_REVIEW.md` for scoped evidence.

1. Locate any original checkout, backup, Git bundle or GitHub repository supplied by the team; preserve authentic history if recovered.
2. If no history is available, obtain confirmation for `git init -b main` and one clearly labeled baseline of the existing implementation. Use the configured author; no invented historical commits.
3. Review every candidate, run credential/ignore checks and inspect the staged diff before committing. Keep future genuinely independent work in specific commits, as required by `AGENTS.md`.
4. Completed: verified public `skyrie31/campus-guide`, empty remote, matching authenticated account and write permission; configured `origin` without credentials in the URL.
5. Completed: user explicitly approved the nine-file documentation commit, `main` publication/upstream setup and subsequent observed-result documentation publication. Immediate remote recheck remained empty. No force push or remote-history overwrite occurred.
6. Completed for source/history verification: initial three-commit publication matched local history/tree and actual public source bytes. This genuine follow-up documentation records it; the final receipt push is rechecked against the live branch before handoff. Collaborators/branch protection/reviews require separate evidence and are not inferred from a successful push.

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

Three genuine task-prompt records are now documented, including this GitHub connection/publication request; authorization follow-ups remain attached to their original record. Recover at least three more authentic records and ensure the complete set covers initial scaffolding, frontend, backend/database and debugging/refactoring across the project's life. Include actual prompt, purpose, tool, team evaluation and modifications. Evidence of ChatGPT plus Codex or Claude Code is required; these Codex records alone do not establish that coverage. Never invent missing conversations or split a prompt into multiple records.

**Exit evidence:** six or more authentic records with required tool/phase coverage, evaluated and understood by the team.

## 9. Presentation and submission verification

**Status: PARTIALLY IMPLEMENTED.**

Use `PRESENTATION_CHECKLIST.md`. Record the actual live application in the required order: title; problem/users/description; official modules; frontend/backend technologies; real GitHub history/integration, then live deployment. Demonstrate Auth, map/search/procedures/FAQ/information, web CRUD/refresh, cross-platform records and access control. Verify repository/deployment links on presentation day, complete scope submission and six-record AI documentation, and confirm the instructor's actual due dates/bonus amount.

**Exit evidence:** real pre-recorded video, accessible verified URLs, final audit/checklists and submission receipts. No fabricated presentation or deployment evidence.
