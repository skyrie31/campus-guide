# Authentication and authorization testing

Started December 4, 2026 (Asia/Manila). This phase follows the user's actual GitHub publication/authentication request. Status: IN PROGRESS; controlled user-operated Student A authentication has begun, while SDK/A-B authorization remains pending. Existing configuration/read-only evidence remains in `HOSTED_SUPABASE_CONFIGURATION.md`.

## Publication checkpoint

The user explicitly approved only the existing commits `de78d2d` and `117d708` for publication. The branch was clean, the live remote was at `16e7766`, and an ordinary push advanced it to `117d708c74806bae7f9c78de07021597c1c3e21d`. Local `main` and `origin/main` were synchronized (0 ahead / 0 behind). Unauthenticated GitHub API checks confirmed the public owner/repository and exact parent chain; three public source/documentation files matched committed bytes. Both commits were reviewed: 492 path versions, 246 distinct blobs, zero credential/privacy-pattern findings. The 249-file working-tree scan and eleven targeted ignore checks passed. No force push or history rewrite occurred. New testing-phase commits need separate publication approval.

## Approved bounded hosted test data

- Two new controlled Supabase Auth users, Student A and Student B, using two distinct email addresses the user can access. These are application test accounts, not mailbox credentials. The user enters passwords locally; passwords, confirmation links and session tokens must not enter chat, tracked files, screenshots or logs.
- One favorite for A linked to existing `LOC001`, and one for B linked to existing `LOC002`. Campus content is read-only and remains unchanged.
- One synthetic personal note per favorite, containing only a clear authorization-test label. No real student information.
- Duplicate and forged-owner INSERT attempts, cross-owner reads, and expected-denied cross-owner UPDATE/DELETE attempts target only these synthetic records. If an unexpected write succeeds, stop and report the failure; do not automatically repair or clean up hosted data. Negative DELETE attempts must be explicitly included in the approval because a broken policy could remove a synthetic fixture.
- Official-content write checks must be non-destructive even if permissions are wrong: INSERT uses a null primary key (cannot create a row), and UPDATE/DELETE target a confirmed nonexistent ID. Require privilege rejection; a successful zero-row response is a failed authorization check, not proof that RLS rejected it.
- No service-role/admin key, RLS bypass, confirmation disabling, schema mutation, official-content overwrite or test-account deletion. Planned cleanup of test fixtures/accounts requires another explicit approval.

The user explicitly answered “Approve these test accounts, fixtures and denial attempts” after reviewing this concrete scope. Expected successful fixtures are two favorites and two notes. Rejected requests should create none. Approval is not evidence that any account or fixture exists. If duplicate/forged requests unexpectedly create extra data, stop at the first unexpected success and report the actual state. Cleanup/account deletion remains a separate approval gate.

## Hosted definitions and source review

The user ran report 03 and saved the complete JSON locally. All seventeen column definitions match isolated execution of the exact migration: sixteen NOT NULL columns and only `campus_content.location_id` nullable. Six defaults match: details `{}`, note UUID generation and four timestamps. Both complete function definitions match after line-ending normalization, retain security-invoker behavior and empty search paths; both ordinary roles have neither superuser nor RLS bypass. All twelve primary-key/foreign-key/check constraints are validated. Hosted PostgreSQL reports 17.12. No schema modification was needed. Sanitized results: `verification/hosted-schema-definitions.json`.

Source findings (review evidence, not runtime acceptance):

- Both clients use the shared Supabase project. Flutter delegates Auth persistence/refresh to `supabase_flutter`; the web uses SSR cookie clients and a refresh proxy. Actual refresh/reopen behavior needs controlled sessions.
- Flutter registration/login/logout, email syntax, signup length/confirmation validation and busy/error states exist in `lib/screens/account_screen.dart`. Automatic mobile confirmation/deep-link sign-in is not configured; confirming email then returning to sign in is the documented path.
- Next.js validates email/required fields/minimum signup length in the form, checks matching confirmation, sends the originating `/auth/callback` URL and exchanges PKCE codes in the callback. `/favorites` verifies the user with Auth before reading account data. Failed callbacks use a generic error page.
- Flutter services require a current account and filter personal queries by its ID; personal screens clear account state on auth events and check the owner before displaying async results. Next.js account-dependent components clear/redirect on account changes. Server RLS remains the authorization boundary; these client filters alone do not prove isolation.
- No confirmed application defect or passing authenticated behavior is inferred from this source review. Missing/invalid-session, validation/loading and actual account tests are recorded separately as executed.

The user reports custom SMTP enabled. Credentials were not requested or inspected. Student A delivery is user-confirmed below; delivery to B remains NOT VERIFIED. The [Supabase SMTP documentation](https://supabase.com/docs/guides/auth/auth-smtp) explains default-recipient/rate restrictions; SMTP being enabled alone does not prove successful delivery.

## Actual guided Student A observations

Source: the user's replies while operating the real configured application; no mailbox/password/session values were requested through chat. Student A registration displayed the check-your-email message. The confirmation email arrived, but following its link initially produced a browser site-unreachable page. The exact failing origin/device has not yet been established; do not call this a confirmed application code defect or successful automatic callback. Independent requests confirmed the local `/auth` and `/` routes return HTTP 200. The user then opened the explicit HTTP `127.0.0.1:3000/auth` address, signed in with A, and confirmed Favorites & personal notes opened. This supports actual email confirmation/login through the guided UI, with independent ordinary-SDK verification still pending. Refresh/tab-reopen persistence, logout, B and A/B isolation are still being tested. No favorite/note fixture has been created by the assistant.

## Executed preparation checks

- `npm test`: PASS, five local Node/PostgreSQL/search tests. Added assertions execute report 03 and check seventeen columns, sixteen NOT NULL flags, six defaults, two invoker trigger functions, non-bypass client roles and twelve validated key/check constraints. These use simulated local Auth, not hosted account sessions.
- `RUN_HOSTED_AUTH_GUEST_TESTS=true npx playwright test auth-guest.spec.ts --project=desktop`: PASS, four checks against the configured local Next.js app in headless Edge. Signed-out `/favorites` redirected to `/auth` with no-store responses; missing/invalid confirmation codes showed the safe error; malformed email, short password and mismatch made zero signup requests; a mocked rejected login displayed an error and released its disabled loading state.
- Registration requests were blocked in validation tests, and the login response was mocked. These checks created no account or personal record and do not prove actual invalid-login rejection, delivery, persistence or A/B authorization. No application source fix was required by these results.
- Local preparation commit: `0ed2006` — `test(auth): cover guest guards and hosted schema definitions`. It contains the read-only query and passing local/guest tests; staged scans/whitespace checks passed. It has not been published, and the existing publication approval does not cover it.
- `node scripts/check-auth-readonly.mjs`: PASS against the actual configured hosted service. Public catalog count remains 25; anonymous private reads are denied; deliberately invalid token GET `/user` returned 403 `bad_jwt`, and the invalid-token private read returned 401 `PGRST301`. No accounts, sign-in attempts or data writes were performed by this script. A real expired-session/refresh test is separate and remains pending. Sanitized receipt: `verification/auth-readonly-checks.json`.

## Execution order and evidence

1. Close the previous metadata gaps with read-only `supabase/verification/03_columns_and_functions.sql`: column types/defaults/nullability, complete function source, client bypass flags and validation status. Preserve the user's original report locally and compare with the migration; do not infer hosted results from source existence.
2. Complete local source review and unprivileged/invalid-session checks without creating accounts. Record source findings separately from observed behavior.
3. After fixture/account approval, guide registration A, email delivery/confirmation in the originating browser, then B, one step at a time. Use only normal public client configuration and the user's controlled accounts.
4. Check valid/invalid login, duplicate signup response, logout, refresh/reopen persistence, protected routes/screens, callback errors and expired/invalid sessions. User emails remain local; evidence uses A/B labels.
5. Run ordinary-client owner/cross-owner/anonymous/official-content permission checks with the minimum approved fixtures. Verify the preserved catalog afterward. No full CRUD or synchronization acceptance is claimed here.
6. Verify the same controlled account through Flutter and Next.js. Distinguish browser UI, Flutter SDK/model tests, simulated identities, native/emulator/device observations and untested cases.
7. Fix only observed defects, run relevant regressions, update the roadmap/manual plan/AI evidence, and create actual local commits. Request separate approval before publishing new commits or cleaning up hosted fixtures/accounts. Stop before full CRUD/synchronization, native APK testing and Vercel deployment.

## Current results

| Area | Status | Evidence/limit |
| --- | --- | --- |
| Approved prior commits published | PASS | Live public commit chain and selected source bytes verified |
| Additional hosted definitions | PASS | Complete user-transferred report compared with exact migration; all columns/function bodies/defaults/security flags match |
| Auth source review | PASS for inspection | Existing forms/session clients/route guards/callback/personal services inspected; runtime claims remain separate |
| Guest routes/callback failures | PASS | Actual configured Next.js local pages in headless Edge; no authenticated session |
| Validation/loading/error recovery | PASS for covered web cases | Browser validation plus mocked login response; not a real hosted login result |
| Anonymous and invalid-token API access | PASS | Actual hosted GET-only checks; not a real expired-token/session test |
| Student A signup/email confirmation/login | PASS for user-reported guided UI | Email arrived; after an initial unreachable redirect, explicit local login opened the protected page; direct SDK verification pending |
| Valid automatic callback | NOT VERIFIED | Initial confirmation redirect was browser-unreachable; cause unresolved |
| Real logout/persistence/Student B | NOT VERIFIED | Guided cases pending |
| Hosted A/B authorization | NOT VERIFIED | Bounded fixtures/negative attempts approved; ordinary authenticated sessions pending |
| Same-account Flutter/Next.js | NOT VERIFIED for authenticated behavior | Earlier public catalog read evidence does not establish account behavior |
| Cleanup | NOT AUTHORIZED | No planned fixture/account deletion without separate approval |

Do not treat this plan as completed testing evidence. Record actual results as execution proceeds.
