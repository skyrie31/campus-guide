# Hosted acceptance tests

## Current Flutter mandatory-authentication checks

Flutter now has no Guest Mode. Use the existing ignored `.env.flutter.json` through the configured VS Code profiles or `flutter run -d edge --dart-define-from-file=.env.flutter.json`; stop the old run first. The configuration omission and actual checks are documented in `FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md`. Next.js keeps its existing public behavior; do not change shared anonymous catalog RLS to enforce this Flutter-only UI policy.

Verify fresh startup shows the original Splash then Login, with no campus module or guest link. Open Register, validate inputs, submit with an approved account only, confirm email, return to Login and sign in. Confirm a valid restored session opens Home, invalid/unconfirmed/expired sessions cannot enter, and logout/session loss clears all pushed campus/profile/private routes. Check Android hardware/predictive back and direct/deep-link access. Missing definitions must show one developer diagnostic; genuinely failed connection/initialization must show a clear error and Retry Connection. No configuration problem may enable offline/preview entry.

Exercise all seven modules after authentication at the eight logical viewport sizes recorded in the responsive report, including landscape, increased text and a real keyboard. Confirm legacy local data is neither imported nor deleted and both clients retain the shared backend. Native storage/restart, real IME/touch/back and live cross-platform CRUD remain acceptance work; local widgets and synthetic browser sessions do not establish those results. Do not create additional hosted accounts, expand existing fixture approval or perform cleanup without approval.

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
