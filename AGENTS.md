# CampusGuide project instructions

## Scope and authoritative references

CampusGuide: New Student Campus Assistant serves freshmen, transferees and new DNSC students. Preserve the existing Flutter application, additional `next-app/` web frontend, Supabase migrations, stable campus IDs, original school information, green-and-white branding, logo and campus map. Improve existing features incrementally; do not rebuild the application or introduce unrelated modules.

The approved scope is recorded in the local `lib/services/docs/FINAL_TERM_PROJECTPROPOSAL.pdf`. This signed academic original is preserved locally and excluded from Git; the seven-module scope below and the README remain available in a fresh checkout. Use `lib/services/docs/IT415-Final Project Guidelines.pdf`, `docs/FINAL_PROJECT_AUDIT.md`, `docs/IMPLEMENTATION_PLAN.md`, `docs/MANUAL_TEST_PLAN.md`, and `docs/COMPLETION_ROADMAP.md` together. Historical audit/test results describe the recorded execution, not proof of a later hosted deployment.

The seven official modules are:

1. User Authentication.
2. Home and Navigation.
3. Campus Map and Location.
4. Student Procedures.
5. Ask Campus / FAQ.
6. School Information.
7. Favorites and Personal Notes.

Flutter/Dart remains the mobile application. Next.js App Router, TypeScript, React and Tailwind provide the web frontend. Both clients must use the same Supabase Auth/PostgreSQL backend and stable content identifiers. The intended Vercel root is `next-app`. Do not create duplicate hosted projects without checking for an existing project.

## Development standards

- Inspect the current implementation and user changes before editing. Keep changes focused and preserve working behavior.
- Keep source modular, typed and formatted. Reuse existing services/components and provide appropriate loading, empty, validation, success and error states.
- Preserve whole-word rule-based FAQ matching, including `ID`. Reject unrelated substring matches; add meaningful regression coverage for search changes.
- Use explicit location categories. Keep card/UI state attached to record IDs and refresh it after detail mutations.
- Preserve the supplied interactive map and its pan/zoom/reset/full-screen behavior. Do not invent coordinates, GPS features or school facts.
- Prefer the configured Supabase catalog as the shared source. Clearly label offline/preview data. Never silently upload device favorites into an account.
- Flutter requires a confirmed, valid Supabase session for Home and every campus module. Preserve Splash -> Login/Register -> confirmation -> Login -> Home, validate restored sessions, and replace the complete stack on logout/account changes. No Flutter Guest Mode, preview/offline bypass, guest prompt or local-favorite fallback is allowed. Keep per-screen entry guards and service ownership checks; preserve existing device data without reading, importing or deleting it automatically. Next.js public campus information remains open, but `/dashboard` and `/favorites` require a server-verified, email-confirmed Supabase user and redirect to `/auth` otherwise. Login/registration and personal-feature prompts must not offer Continue as Guest or a student-portal authentication bypass. Successful web login/confirmation opens `/dashboard`; logout returns to `/auth`. Preserve the existing shared RLS and hosted Auth configuration.
- The December 6 permanent-configuration request supersedes the earlier mandatory local-file rule. Bundle only the reviewed public project URL/publishable key in `lib/services/public_client_configuration.dart`; default VS Code/terminal launches need no environment file. Keep explicit paired development overrides via ignored `.env.flutter.json` and configured VS Code profiles. Reject incomplete/invalid overrides; never silently replace them. Keep technical configuration diagnostics only in credential-free debug logs, never on Login/Register. Genuine connection failures show `Unable to connect. Please try again.`; Retry Connection is limited to genuine service/initialization failures. Build releases with `python scripts/build_flutter_release.py`; private release signing is required unless explicitly building a local evaluation candidate. Never bundle populated local files or signing credentials as assets.
- Keep Flutter auth forms and all seven modules responsive with constrained scrolling, large text and keyboard-safe dialogs. Verify startup, system back and the representative phone/tablet/landscape matrix after related changes.
- Refresh shared saved records on explicit refresh (and Flutter resume), replace stale server-prop state, and clear account-dependent data/dialogs when the owner changes. Bind pending mutations to the initiating owner; never describe refresh-based synchronization as realtime.
- Account profiles use the shared owner-only `profiles` table and private `campus-profile-avatars` bucket. Keep image signature/size/dimension checks, immutable owner/UUID paths, optimistic timestamp checks and private cache clearing. Never publish avatar URLs or other students' profile records. Preserve current-password verification and Supabase email verification flows.
- Every user-initiated logout requires the Cancel/Log out confirmation in both clients. Sign out through Supabase, preserve cloud records, clear private state and return to Login. Never restore a session cleared by the SDK merely to show a remote sign-out error.
- Review schema changes and add new migrations for future applied-schema changes; do not rewrite a migration already used by another environment.
- Preserve lockfiles. Do not commit dependency directories, generated build outputs or machine-specific configuration. Portable Flutter platform registration/type declaration files may be intentionally tracked; review them rather than excluding all generated source indiscriminately.
- Record results honestly with PASS, FAIL, PARTIALLY IMPLEMENTED, NOT IMPLEMENTED or NOT VERIFIED. Code existence is not a behavioral test.

## Security requirements

- Never commit or print passwords, service-role/secret keys, tokens, database connection credentials, signing keys or populated local environment files. Keep empty public-value examples tracked.
- Keep private student records and signed academic originals out of the index, including the local project proposal PDF. Preserve these local files; do not delete or publish them. Review future academic uploads and exported records manually, since credential-pattern checks cannot establish privacy clearance.
- Client configuration accepts only the public project URL and publishable key. RLS is the authorization boundary; client filters alone do not establish security.
- Keep RLS enabled. Only owners may access their favorites/notes. Notes must reference the same owner's favorite; duplicate favorites must be prevented. Students must not modify official content.
- Validate note length/nonempty content and form inputs. Confirm deletion when removing a favorite also deletes its notes. Clear personal UI when the account/session changes.
- Test with isolated records and two dedicated accounts. Do not modify real student records for testing.
- Obtain explicit user approval before pushing, deploying, changing any hosted database/configuration, destructive operations, rewriting history, or major architecture/scope changes.
- The user subsequently requested consistent Guest Mode and shared-record UX in both existing apps; local implementation and isolated guest/authenticated testing are authorized. The earlier bounded hosted A/B approval remains recorded in `docs/AUTHENTICATION_AUTHORIZATION_TESTING.md` (one favorite/note per account, AÃ¢â€ â€™LOC001 and BÃ¢â€ â€™LOC002, specific negative attempts; stop at an unexpected mutation). Guest Mode made no hosted changes. The later Flutter requests authorize local authentication/responsive work, correcting compile-time setup and removing Flutter guest access, isolated tests and appropriate build verification. They do not authorize new hosted accounts or changing shared RLS/Auth settings. Planned cleanup/account deletion, new hosted schema/configuration changes, release/distribution work, Vercel deployment and publication of new local commits still require separate approval. Keep confirmation and RLS enabled; use ordinary client credentials. Report live authenticated synchronization separately from simulated tests.

## Flutter visual standards

Use `docs/FLUTTER_DESIGN_SYSTEM.md` and the shared theme/UI/map components for future work. Preserve constrained scrolling, typography, original map aspect ratio, 48-pixel touch targets, mandatory authentication and phone/rail state. Verify changed screens at large text/keyboard/landscape sizes and inspect actual rendered output. Record simulated evidence separately from hosted/native acceptance. Native Flutter redesign was explicitly authorized without Impeccable; do not claim that skill was used.

## Testing requirements

Run checks relevant to actual changes and record the commands, results and limits. Do not rerun the whole application suite for documentation-only or ignore-rule changes unless a new concern justifies it.

- Flutter source changes: `flutter analyze` and `flutter test`; build affected platforms when appropriate. Use meaningful regressions for fixed defects. Web compilation is not proof of native Android/iOS behavior.
- Web source changes, from `next-app`: `npm run lint`, `npm run typecheck`, `npm test`, and `npm run build` when application/build behavior changes. For interactive/layout/routing changes, run `npm run test:e2e` against the correct local server and inspect relevant screenshots.
- The Next.js server process needs network access to Supabase for proxy/server Auth verification. If browser login succeeds but server checks fail with transport status 0, restore the server process's network access; never bypass guards or change RLS. Keep profile-query errors separate from session validity and observe Auth changes in initially signed-out layouts too.
- Schema/security changes: run the isolated database tests and, after separate authorization, hosted A/B account tests from `docs/MANUAL_TEST_PLAN.md`. PGlite mock identities are not hosted Supabase Auth/JWT evidence.
- Native release work: test on the intended device/emulator and build the APK with real commands. Do not claim successful builds, signatures or device tests before observing their results.
- Git/configuration/documentation changes: review candidate/staged files, validate ignore rules, scan content for credentials, inspect diff/whitespace and confirm preservation of application/data/assets. Do not invent application retest results.

## Git workflow

- First inspect `git status`, repository identity, remotes and history. Recover real original history when available. If none is available, request confirmation before initializing a new repository.
- This working implementation predates repository initialization. Its first commit must be labeled an honest current-state baseline. Do not split old code into pretend historical feature commits, backdate commits or invent collaboration/PR evidence.
- **After each future completed feature, configuration change, test improvement or bug fix, review and create a clear, specific local commit.** User instructions to stop before committing take precedence. Do not leave completed authorized changes uncommitted without explaining a blocker.
- Keep genuinely independent changes in separate commits when their boundaries are real. Use messages such as `fix(flutter): refresh favorite icons after location edits` or `test(database): reject cross-owner note inserts`, describing actual changes.
- Before staging, inspect every candidate path and contents appropriate to its format. Use `git add --dry-run` and explicit reviewed paths or a reviewed manifest; avoid blindly staging unrelated user work. Recheck the full staged diff, credential scan and `git diff --cached --check`.
- Run `python scripts/check_source_secrets.py --git-candidates` for all unignored files and `--staged` for the actual index when the repository exists. Pattern scans are limited checks; manually review config, text/binary references, filenames and any new credential format too.
- Use the user's configured Git author identity. If missing, ask for the intended identity; never invent one or change global identity settings. Never embed authentication credentials in a remote URL.
- Default branch for a newly approved repository is `main`. Use short feature/fix/docs branches and real PR/review workflows when collaborating. Do not claim branch protection or reviews exist until verified.
- No force pushes, history rewriting, resets, cleanup deletions, remote overwrite, pushes or deployments without explicit permission. The prior GitHub publication approval is completed; publishing this phase's new commits requires new authorization.
- Finish with commit hashes/subjects, branch, clean/dirty state, actual checks, remaining manual actions and approval gates. A local commit does not prove GitHub publication or satisfy missing historical collaboration evidence.

## December 5 finalization publication authorization

The user explicitly approved normal origin/main publication of completed, security-reviewed work in `docs/ai-prompts/2026-12-05-flutter-finalization-publication-request.txt`, section 7. Preserve all genuine commits, recheck the remote ancestor/clean tree/scans, then verify public history/source and record actual results. The initial ordinary push/public source verification succeeded at f50ab20; its genuine result-documentation follow-up is covered by the same approval. This authorization covers this finalization handoff; it does not authorize Next.js redesign, hosted mutations, Vercel or APK release. Future phases still require their applicable approvals.

## Current web, shared data and navigation standards

The subsequent user request explicitly authorizes local Next.js redesign, reviewed data/assistant expansion, shared walking navigation, Flutter compatibility and local APK compilation. It supersedes the previous phase's stop-before-web scope. It does not authorize this phase's GitHub push, public APK release, hosted migrations/configuration or Vercel deployment.

- Treat `shared/campus-knowledge.json` and `shared/campus-navigation.json` as the canonical shared additions/metadata/graph. Original 25 catalog IDs/bodies and original map/logo remain preserved. Hosted records win; gate saving newly reviewed IDs until they actually exist in the shared backend.
- Record public source, review date, status and uncertainty. Never invent school processes, rooms, deadlines, fees, contacts, GPS coordinates, distances, walking times or accessibility claims. Correct conflicting original facts only with credible evidence and a reviewed additive migration.
- Every route must say “Map-based guidance — physical verification pending.” Trace identifiable paths only; stop at path-side references, never invent a door or cut through a building. Unknown/disconnected/restricted paths show the exact documented position-only fallback.
- Preserve normalized coordinates under the original map hash/aspect ratio and one shared image/overlay transform. Derive left/right from travel vectors. Respect enabled/status/restriction/bidirectional fields. Hosted map/hash/permission/network errors disable routing; only absent new relations permit the explicitly labelled bundled review.
- Regenerate prepared SQL with `python scripts/export_shared_data.py`, review changes and run TS/Dart graph, matcher, preservation and isolated database regressions. Never rewrite applied migrations or run hosted changes without approval.
- Verify public/owner-only global search and clear personal UI on Auth changes. Keep private records out of the public assistant. Bound conversation context and conservative typo/phrase matching; ask for clarification rather than guessing.
- APKs/signing material/populated download manifests stay ignored. Verify actual version, byte count, checksum, minimum SDK and signature with the provided script. The present debug-signed APK is a local evaluation candidate, not a production release. Never fabricate a release link.
- Continue the established clear, specific milestone commits after reviewed completed changes. Eleven genuine task records are preserved after this phase; attachments/follow-up approvals for one objective count once. Team evaluation, native acceptance and authentic ChatGPT evidence remain distinct requirements.

## AI documentation and handoff

Preserve actual prompts verbatim in `docs/ai-prompts/`; update `docs/AI_ASSISTED_DEVELOPMENT.md` with purpose, tool, actual results, evaluation and modifications. Do not split one prompt into several records or manufacture past prompts, outputs, screenshots, commits or tests. Twenty-three genuine task records are now preserved; the team must still verify required lifecycle/tool coverage, including evidence of ChatGPT plus Codex/Claude Code. These Codex records alone do not establish ChatGPT use.

Keep the roadmap and status evidence current. Present the final video in the required order: title; description; official modules; frontend/backend technologies; GitHub integration/history, then the actual live deployment.
