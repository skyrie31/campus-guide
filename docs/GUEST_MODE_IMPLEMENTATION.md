# Guest Mode implementation and verification

Current Flutter access policy was superseded on December 5: all modules now require authentication and configured launch arguments. This report preserves its earlier observed results. See [the current review](FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md); Next.js guest behavior is unchanged.

December 4, 2026 (Asia/Manila). This implements the user's actual Guest Mode request in the existing Flutter and Next.js apps. It continues the existing shared Supabase project and preserves all seven modules, original assets/catalog, navigation and green-and-white branding.

## Resulting behavior

Both apps open public campus information without requiring login. Home, the interactive map, location search, procedures, FAQs and school information remain public. Favorites and personal notes require an account. Guests attempting a save see Sign In, Create an Account and Continue as Guest; opening a personal-record page shows the same choices without loading private rows. Continue returns to public browsing. The create-account option selects the existing registration form; no second authentication system was introduced.

Flutter now gates each location/procedure star, favorites screen and notes screen, including when backend configuration is absent. Existing device-favorite data is preserved on disk and is never silently uploaded; guest UI no longer creates or exposes those legacy personalized records. The original device adapter remains for storage compatibility.

Next.js renders a friendly guest gate at `/favorites` instead of forcing a login redirect. Save controls show an accessible native dialog; Escape/Continue dismiss it without saving or losing the public detail page. Account pages also offer a public-browsing exit. Signup links select the existing form with `mode=signup`; the email callback URL remains unchanged. Logout returns to the public homepage.

## Shared records and account isolation

Both clients keep using the same project URL/publishable key, Auth accounts and stable campus content IDs. No project, migration, table, hosted setting or RLS policy was created/changed. Existing RLS already permits anonymous/authenticated read-only campus content and owner-only personal records; client prompts supplement that server-side boundary.

- Web saved-record refresh previously could receive new server props while retaining old `useState` values. A server-generated data revision now remounts the manager when its actual data changes. Refresh saved records retrieves cross-device changes, including when the list is empty.
- Flutter favorites/notes reload on explicit refresh, pull-to-refresh where available, and app resume. Auth changes clear private state and reload for the new owner. Async load generations prevent an earlier account's delayed response replacing current records.
- Detail-star state follows account changes even on a pushed route. Pending favorite removals and note edits/deletions stay bound to the initiating owner. Completing an old dialog cannot mutate the newly signed-in user's records.
- A new regression exposed an existing privacy issue: an open Flutter note editor retained the previous account's text after an account switch. It now closes on an owner change, cancels the pending action, and clears the prior records. The failing regression passed after the fix.
- Web private mutations check the component's owner; account-change callbacks clear state, and late results cannot repopulate the previous owner's list. Auth refresh errors are handled so they do not block public navigation.

Synchronization is refresh/resume based. No realtime publication/subscription, automatic legacy-data import or offline note cache is claimed. Use the same confirmed account on both platforms.

## Actual verification

| Check | Actual result / scope |
| --- | --- |
| Flutter analysis | PASS: no issues |
| Flutter web release build | PASS with ignored public configuration; not deployed and not native-device evidence |
| Full Flutter local suite | PASS: 22 tests; the separate hosted test intentionally skipped without opt-in |
| Separate opt-in Flutter hosted read | PASS: one SDK/model test reads the 25 original public records; no personal data or real account session |
| Flutter guest/account tests | Synthetic sessions and mocked HTTP: three-choice prompts/personal-feature gates, signup/guest-return routing, public navigation, saved-state filtering, account switch/logout, other-client refresh, stale responses, private-editor dismissal and canceled cross-account removal |
| Web lint/typecheck | PASS |
| Five Node/PostgreSQL/search tests | PASS, including expanded anonymous private-write/public-write denial and two-user read/update/delete isolation in local PostgreSQL; Auth identities are simulated |
| Next.js production build | PASS; local build only |
| Browser suite | PASS: 36 checks across desktop/tablet/mobile Edge projects; public navigation/details/map/search/FAQ, guest prompts/account-mode exits/validation/callback errors and signed-in save/refresh/switch/logout |
| Authenticated web browser cases | Nine of the 36 cases use synthetic sessions plus a separate loopback Auth/SSR fixture; no real hosted account or record is created |
| Hosted JS catalog/configuration read | PASS: both client configurations match; all 25 original content records match exactly (4 locations, 4 procedures, 5 FAQs, 12 information records) |
| Hosted anonymous/invalid-token GET checks | PASS: private reads rejected; invalid Auth token 403 `bad_jwt`, invalid-token private read 401 `PGRST301`; no sign-in or writes performed |

Desktop and mobile guest-dialog screenshots were visually inspected: all choices are readable within the viewport and use the existing green-and-white styles. Screenshots/raw browser reports remain ignored in `next-app/test-results/`. The sanitized receipt is `verification/guest-mode.json`.

Test refinements are not application defects: the initial mock transport lacked the originating request required by the installed PostgREST SDK; it was corrected. SDK fixture creation was moved outside the widget fake-clock zone to prevent isolate-disposal stalls. A browser-fixture module-loading issue and a cookie literal type were corrected. The private-editor test finder was aligned with the actual Edit button before it reproduced the real privacy failure. Guest prompt busy-state handling was refined so an unrelated save spinner does not run behind the dialog.

## Repeat the isolated browser checks

Use separate terminals from `next-app`. The normal app uses the existing ignored public configuration; the test instances use only synthetic identities/data. Never apply the test SSR preload to a normal/hosted application process.

```powershell
# Normal application (terminal 1)
npm run build
npm start

# Loopback fixture API (terminal 2)
node e2e/support/mock-auth.mjs --serve

# Isolated SSR test instance (terminal 3 only)
$fixtureModule = (Get-Item e2e/support/mock-auth.mjs).FullName
$env:NODE_OPTIONS = '--import=' + ([Uri]$fixtureModule).AbsoluteUri
$env:CAMPUSGUIDE_AUTH_PRELOAD = 'true'
npx --no-install next start --hostname 127.0.0.1 --port 3001

# Browser checks (terminal 4, without the SSR preload)
$env:RUN_HOSTED_AUTH_GUEST_TESTS = 'true'
$env:RUN_AUTH_SIMULATION = 'true'
npm run test:e2e
```

Stop the fixture processes after testing. The ordinary browser command without opt-in flags runs the public cases and skips the configured-auth fixtures. Isolated tests do not establish hosted JWT/A-B authorization, email delivery, native browser behavior or deployment.

## Remaining verification

The ignored Student A test file is still empty; no real authenticated session or cross-platform personal-record synchronization was exercised in this Guest Mode task. The optional request for local test values remains pending. Do not send credentials through chat. Actual same-account Flutter/web CRUD, email callback resolution, A/B hosted authorization, real expired-session handling, native device/APK testing and deployment remain unverified. Earlier user-reported Student A confirmation/login observations are retained separately in `AUTHENTICATION_AUTHORIZATION_TESTING.md`; they are not new automated results here.

No hosted test accounts or personal records were created, modified or deleted in this task. No existing campus information was overwritten. Publication of the new local commits requires separate approval; no push or deployment is included.

## Local commits and security review

- `96a302f`: `feat(flutter): add guest prompts and account-safe saved records` (15 reviewed source/test files).
- `6224cdb`: `feat(web): add guest gates and refresh shared saved records` (12 reviewed source/test files).

The documentation/evidence commit follows those real feature commits; obtain its hash from Git history. All 269 candidate files passed the credential-pattern scan, and no populated local configuration value appeared in candidate contents. Thirteen ignore checks passed for local environments, raw reports, signed academic originals, dependencies, builds, private records and signing material. The configured Git author identity was present. The signed proposal remains on disk and ignored. Source commits passed exact staged-path/content comparisons, staged credential scans and whitespace checks. No remote push was performed.

## File inventory

- Flutter: `lib/main.dart`, `lib/services/backend_service.dart`, `lib/screens/account_screen.dart`, `campus_screen.dart`, `favorites_screen.dart`, `location_detail_screen.dart`, `personal_notes_screen.dart`, `procedures_screen.dart`; new `lib/widgets/guest_account_prompt.dart` and `account_aware_state.dart`.
- Flutter tests: updated `test/navigation_regression_test.dart`; new `test/guest_mode_test.dart` and `test/support/fake_backend.dart`. `pubspec.yaml`/`pubspec.lock` declare the already installed HTTP 1.6.0 as a direct dev dependency for transport mocks; its version is unchanged. The client override is annotated for testing and unused in normal operation.
- Web: updated auth/favorites pages, auth/save/favorites-manager components and dialog CSS; new `next-app/src/components/guest-auth-prompt.tsx`.
- Web tests: updated public/guest browser and database tests; new `next-app/e2e/auth-signed-in.spec.ts` and `e2e/support/mock-auth.mjs`. The fixture is outside production imports, binds loopback only, and intercepts only its synthetic test sessions in the separate SSR process.
- Documentation: this report, sanitized receipt, README, shared instructions, roadmap, manual test plan and the sixth genuine AI task record. Original migrations, seed, campus JSON and image assets remain unchanged.
