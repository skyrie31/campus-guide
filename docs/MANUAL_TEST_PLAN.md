# Hosted acceptance tests

## Independent deployment acceptance — December 7

Actual public [Next.js](https://campus-guide-beryl.vercel.app) browser selection:
9 PASS with no local server; Flutter at `https://campus-guide-mobile.vercel.app`
passes exact-byte/header and framed synthetic acceptance. Real dedicated Flutter
login is blocked by `email_not_confirmed`. One approved hosted Register request
received 200/correct redirect; email delivery is unverified and user reports none.
Production URL changes were approved/user-saved, but Custom SMTP is disabled.
Provider/sender setup is guided before separately approving SMTP changes/another
email attempt. Do not set acceptance flags from an accepted signup request alone.

Use [deployment preparation](INDEPENDENT_DEPLOYMENTS.md) for commands/approval gates.
Local production public-read browser checks pass 9/9; compiled Flutter frame/
callback checks pass with synthetic HTTP. Neither proves real confirmed accounts.
Current mandatory-authentication policy supersedes historical guest instructions:
Flutter always requires a valid confirmed session; Next.js `/dashboard` and
`/favorites` redirect to `/auth` while public information remains accessible.

After approval, record real public origins and test with no local servers in a
fresh browser profile: public routes/static screenshots, protected access,
desktop Flutter phone frame, touch/mobile full screen, assets, refresh, forms,
scrolling, dialogs and map controls. Register/confirm in the same browser/profile
and origin so persisted PKCE verification remains available.

After exact production callback approval, test actual registration/confirmation,
login, restart persistence, confirmed logout, invalid links and access denial.
Use approved dedicated credentials locally; no additional account/private records
without approval. Keep hosted CRUD/cross-client refresh/A-B ownership separate
from mocks. Obtain approval before cleanup/deletion. Keep confirmation and RLS.

Native: create/back up private signing, build through the release script, install
on a real Android target and test foreground/background/cold confirmation plus
modules/Auth. None is currently available. Before release approval, record actual
version/signature/size/checksum/acceptance. After publication, download through
Next.js and match the exact published bytes/hash. A 503 or evaluation artifact
does not pass public download acceptance. Record PASS/FAIL/NOT VERIFIED honestly.

## Current Flutter mandatory-authentication checks

Flutter now has no Guest Mode. Use the existing ignored `.env.flutter.json` through the configured VS Code profiles or `flutter run -d edge --dart-define-from-file=.env.flutter.json`; stop the old run first. The configuration omission and actual checks are documented in `FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md`. Next.js keeps its existing public behavior; do not change shared anonymous catalog RLS to enforce this Flutter-only UI policy.

Verify fresh startup shows the original Splash then Login, with no campus module or guest link. Open Register, validate inputs, submit with an approved account only, confirm email, return to Login and sign in. Confirm a valid restored session opens Home, invalid/unconfirmed/expired sessions cannot enter, and logout/session loss clears all pushed campus/profile/private routes. Check Android hardware/predictive back and direct/deep-link access. Missing definitions must show one developer diagnostic; genuinely failed connection/initialization must show a clear error and Retry Connection. No configuration problem may enable offline/preview entry.

Exercise all seven modules after authentication at the nine logical viewport sizes recorded in the responsive report, including landscape, increased text and a real keyboard. Confirm legacy local data is neither imported nor deleted and both clients retain the shared backend. Native storage/restart, real IME/touch/back and live cross-platform CRUD remain acceptance work; local widgets and synthetic browser sessions do not establish those results. Do not create additional hosted accounts, expand existing fixture approval or perform cleanup without approval.

## Next.js guest checks

Next.js remains unchanged: public home/map/search/procedures/FAQ/information remain accessible without authentication; personal actions/pages keep Sign In/Create an Account/Continue as Guest. Historical Guest Mode evidence remains in `GUEST_MODE_IMPLEMENTATION.md`. Those Flutter guest expectations are superseded by the current mandatory-authentication request.

## Remaining hosted acceptance

Use the existing shared CampusGuide project and the two approved controlled test accounts A and B. Do not create another project or test with real student records. This plan is NOT VERIFIED until executed; local PostgreSQL tests simulate identities and cannot prove hosted Auth settings, HTTP API behavior or deployment.

Configuration checkpoint: the existing CampusGuide project already has the approved migration and all 25 original seed records; do not rerun the migration. Matching client configuration, reported schema/RLS/permissions and initial read-only connectivity passed in `HOSTED_SUPABASE_CONFIGURATION.md`. At that checkpoint no accounts/personal CRUD had been tested; the subsequent user-reported Student A registration and explicit login are recorded in `AUTHENTICATION_AUTHORIZATION_TESTING.md`. No hosted personal CRUD was performed in the Guest Mode task. This checkpoint does not mark the remaining acceptance steps complete.

Authentication-phase checkpoint: the user has now approved the bounded plan in `AUTHENTICATION_AUTHORIZATION_TESTING.md`: two controlled A/B accounts, one favorite/note each and specific expected-denied attempts. Account/fixture approval is not evidence of execution. Follow that phase report first; the full CRUD/synchronization steps below and planned cleanup/account deletion remain separately gated. Report 03 verified all hosted column/default/nullability/function details. Five local tests and four web guest/validation/mocked-error checks passed; real account/session and A/B results remain pending.

1. Verify the existing migration/25-record seed evidence and matching public project URL/publishable key in Next.js and Flutter. Do not rerun the applied migration or seed. Never put a service-role key in either app.
2. In the web UI, create A with an invalid email, a short password and mismatched confirmation: each should fail clearly without creating an account. Register with valid values, confirm email, log in, refresh, and log out. Repeat with B. Confirm expired/invalid credentials show errors and submit buttons recover after a network failure.
3. Open `/favorites` signed out: expect the Sign In/Create an Account/Continue as Guest gate without loading private rows. Guest save actions show the same choices. Visit a public campus page while signed out: it should remain readable. No personal records should be shown in the signed-out state or after switching accounts/back navigation.
4. As A, save a location and a procedure. Save either twice: one record per item. Refresh and confirm persistence. Add a note, refresh, edit it, refresh, delete it, refresh. Empty/whitespace and over-2000-character notes must fail. Cancel a deletion and confirm no change. Remove a favorite with notes and confirm the warning and cascade.
5. As B, confirm A's favorites and notes are invisible. From a test client using B's normal session, attempt SELECT/UPDATE/DELETE on A's note ID and INSERT with A's user_id. Select should return no records; writes must fail or affect zero records. Attempt to attach B's note to a favorite only A owns: it must fail. Ordinary students and anonymous clients must fail to insert/update/delete campus content.
6. As A in Flutter, verify the web favorite and note appear. Edit in Flutter, refresh the web page, and verify the edit. Delete on the web, refresh/pull to refresh in Flutter, and verify deletion. Confirm B's login never shows A's records.
7. On each platform, test map pan, zoom, reset, full-screen open/close; search Library and Registrar; filter Offices/Academic/Services; open every location and procedure detail, including responsible-location links. In FAQ search, `ID` should work and fragments `reg`, `lib`, `accounti` should not. Read all school information pages.
8. Test 390px, 768px and 1440px web viewports, touch pinch/drag on a real phone, keyboard navigation, zoomed browser text, loading, empty lists, offline failures and retry. Inspect console and network. Flutter widget tests are not native-device acceptance tests.
9. Repeat tests 2-8 against the actual production URL after an approved deployment. Verify callback redirect URLs and production environment configuration; record the literal URL, commit SHA, date and actual results. Do not infer production success from a local build.
10. After separate cleanup approval, delete only the dedicated records created for testing. Keep test account credentials out of logs, documentation, screenshots and source control.

Record results in `FINAL_PROJECT_AUDIT.md` using PASS, FAIL, PARTIALLY IMPLEMENTED, NOT IMPLEMENTED or NOT VERIFIED, with evidence and date.

## December 5 final Flutter/publication verification

Fresh results: 38-file formatting check, clean analysis, 61 local tests (two opt-ins skipped), configured web release/debug Android builds, separate SDK initialization (two passed/one missing-config case skipped), hosted GET-only catalog equality (25 records) and isolated actual-release Edge walkthrough (36 captures; five in-memory note/favorite writes; zero hosted requests/page errors). Nine-size widget matrix and simulated keyboard are described in FLUTTER_RESPONSIVE_VERIFICATION.md. These are not native-device or live authenticated CRUD results. No new source regression was observed. See FLUTTER_FINALIZATION_PUBLICATION.md.

For student-operated review, run `flutter run -d edge --dart-define-from-file=.env.flutter.json` using the saved public configuration and an existing confirmed approved account. Review startup, empty-field validation, all modules and detail links, original map controls, category filters, FAQ whole-word/ID behavior, responsive navigation, existing saved-record displays and logout/back. Register/modify/delete hosted fixtures only within explicit approval. Keep registration confirmation enabled. Do not assume the native app passed because browser widgets did.

For Android acceptance, connect an authorized test phone/emulator and record the actual target identity, installation result, real IME/rotation/text scaling, touch pan/pinch/reset/full-screen, session restoration/process restart and back behavior. The existing debug APK is local only; this publication task authorizes no APK release or public download. Walking routes/landmarks require school-verified data and currently have no acceptance claim.

Publication checkpoint: the separately approved normal push at f50ab20 passed public history/tree/source checks. This does not upgrade any unexecuted hosted or native acceptance case above to PASS. The results commit is verified separately; see verification/flutter-publication.json and actual Git history.

## Web, data and navigation phase acceptance (December 5, 2026)

See the nine dedicated phase reports and `verification/web-expansion/results.json` for local evidence. Keep the following manual acceptance separate:

1. Start Next.js with its existing ignored public client config and Flutter with `--dart-define-from-file=.env.flutter.json`. Web public pages remain guest-accessible; Flutter must show Login without a confirmed session.
2. On both clients, inspect original four offices plus Clinic, institutes, facilities and uncertain map labels. Verify original IDs/bodies, original image aspect ratio, readable source notes and explicit missing facts. Test newly reviewed-entry save gating before hosted additions.
3. Test REF→Library, an explicit reverse route, a same-building Registrar→Accounting request, a disconnected hatchery destination and zoom/pan/reset/fit/fullscreen. Left/right must follow travel. Verify the exact physical-verification label and position-only fallback. Route endpoints are path references, not confirmed doors.
4. Ask the tested English/selected Filipino/Cebuano questions, a conservative typo, procedure requirements/steps, an ambiguous institute and unsupported questions. Follow-ups must have real context. Clear conversation and check source/review labels. Private notes must never become public assistant content.
5. With separately approved controlled accounts, test owner-only global search, favorite duplicates, notes CRUD, refresh/resume synchronization, logout/account switch and stale dialogs/actions. Do not create new accounts or mutate records outside the bounded approval. Isolated fixtures are not hosted acceptance.
6. Before hosted publication, review both new migrations and existing data for conflicts, obtain explicit approval, apply content additions then graph once, and read-only verify 147 content rows, 39 nodes, 40 edges and 65 location links, original-25 equality, keys/indexes/RLS/grants. Never disable RLS or overwrite conflicts.
7. Install the actual evaluation APK only on an authorized Android device. Check version/minimum SDK/hash, portrait/landscape/tablet/IME/touch/pinch/session restart/system back, route markers and logout cleanup. Current debug signing is not public release readiness. Set up a dedicated release keystore securely outside Git only as a separately reviewed release step.
8. Walk pathways with campus-authorized staff and record dated access/closure/landmark corrections; accessibility needs its own audit. Obtain separate approval for GitHub push, GitHub Release and Vercel. Verify actual remote/release/deployed evidence afterward rather than claiming it in advance.
