# Account customization and confirmed logout

December 5, 2026 (Asia/Manila). Local implementation complete; real authenticated hosted/native acceptance remains pending. No push or deployment occurred.

## Delivered behavior

Both clients display the verified account's email and its private profile, using initials until a picture is saved. Full name, preferred display name, avatar replacement/removal, current-password verification, password change and verified email-change requests reuse the existing Supabase project and authentication service. Save/Cancel, validation, loading/error/success states and unsaved-leave confirmation are implemented. Dashboard/navigation identities use the same profile state. Synchronization occurs on refresh/reopen/resume, not realtime.

Every user-initiated logout opens the requested Cancel/Log out dialog. Confirmed local-scope SDK sign-out clears private UI/image state and returns to Login without deleting cloud favorites, notes or profiles. Protected routes remain guarded after Back. The installed Dart SDK clears its local session before the remote request: a remote failure therefore shows an explanatory Login message rather than restoring a cleared session. If web sign-out fails while its session remains, the Account page shows a retryable error.

Images are private authenticated downloads, never public URLs. JPEG/PNG/WebP signatures, 2 MB size and 4096 × 4096 dimensions are validated; immutable owner/UUID filenames prevent overwrites. Optimistic updated_at matching rejects stale saves. Failed saves attempt cleanup only under the initiating owner. A network failure can leave an owner-private orphan image; the UI reports failed old-image cleanup. Do not use administrative deletion without reviewing/authorizing the exact objects.

## Hosted database evidence

The user transferred a read-only preflight showing no profiles table or avatar bucket. The exact additive migration `202612050003_private_profiles.sql` passed isolated security tests before approval. After explicit approval, the user ran it and reported "Success. No rows returned". The user then supplied the complete read-only `05_profile_verification.sql` JSON; [preserved schema receipt](verification/private-profile-schema.json) contains metadata/counts only.

Verified: six columns; UUID primary key and auth.users foreign key; name/path checks; timestamp trigger; RLS; three owner SELECT/INSERT/UPDATE policies; restricted column grants; no anonymous table grants or client profile DELETE. Bucket `campus-profile-avatars` is private, maximum 2097152 bytes, JPEG/PNG/WebP only. Storage RLS and six ownership/anonymous/no-overwrite policies match the approved migration. Restrictive fences also deny cross-owner access when broad permissive policies exist. Counts at verification: **profiles=0, avatar objects=0**. The applied migration is preserved unchanged; its preparatory header describes the original approval gate, not current deployment status.

A real anonymous API request after migration returned 401 / 42501 permission denied for profiles. The existing read-only hosted connection check also confirmed both client configurations match, all **25 original campus records** match, and anonymous favorites/notes reads are denied. No hosted personal profile writes, image uploads, password/email changes, test accounts or destructive operations were performed by the agent. SQL metadata plus isolated identities do not prove real hosted authenticated Storage/JWT behavior.

## Actual validation

| Check | Actual result |
| --- | --- |
| `flutter analyze --no-pub lib test` | PASS, no issues. Whole-project analysis additionally encounters pre-existing lints in ignored tmp/web-expansion/export_routes.dart; that unrelated file was not changed. |
| `flutter test --no-pub --reporter expanded` | PASS: 73 passed, 2 opt-in skipped. |
| `flutter test --no-pub test/profile_account_test.dart --reporter expanded` | PASS: final seven account regressions. |
| `flutter build apk --debug --dart-define-from-file=.env.flutter.json` | PASS; ignored build/app/outputs/flutter-apk/app-debug.apk. Debug compilation only, not device/gallery/release acceptance. |
| Flutter account render harness web build | PASS with actual AccountScreen/theme/services and isolated session; final build 61.2 s. |
| `npm run lint`, `npm run typecheck`, `npm run build` in next-app | PASS. |
| `npm test` in next-app | PASS: 21 tests, including profile/storage RLS and all existing locator regressions. |
| Profile plus existing Auth/public browser regression selection | PASS: 64 passed, 2 deliberate skips, zero failures. Synthetic backend, desktop/tablet/mobile; [receipt](verification/account-profile.json). |
| Cross-platform rendered exchange | PASS: web → Flutter and Flutter → web name refresh; both downloaded identical private avatar bytes; Flutter removal appeared on web refresh; no page errors. Isolated loopback fixture, no hosted writes. |
| Hosted public connection preservation | PASS: matching configs, exact original 25 records, anonymous private reads denied. |

Browser command: `npm run test:e2e -- e2e/account-profile.spec.ts e2e/auth-polish.spec.ts e2e/auth-guest.spec.ts e2e/auth-signed-in.spec.ts e2e/public-pages.spec.ts --grep-invert 'location search|conversational questions|refreshing map'`, with RUN_AUTH_SIMULATION=true against the isolated local production server. Unrelated interactive search/map cases were outside this account selection; unit regressions still passed. The two skips avoid repeating the same special viewport matrices in every browser project.

Rendered Next.js desktop/tablet/phone account and editor screens and Flutter phone/tablet/landscape/editor/dialog captures were inspected. Flutter widget regressions additionally exercise keyboard-like view insets. Synthetic screenshots remain ignored locally; they are not pictures of a real student's account. A corrupt initial PNG fixture was correctly rejected and replaced with valid PNG bytes. Older logout tests initially navigated during the intentional hard reload; they now wait for the rendered Login heading before testing protected routes.

## Modified files

- Flutter: lib/screens/profile_screen.dart, account_screen.dart, home_screen.dart, main_navigation_screen.dart; lib/services/profile_service.dart, backend_service.dart; lib/widgets/profile_identity.dart.
- Gallery dependency/platform integration: pubspec.yaml, pubspec.lock; ios/Runner/Info.plist (photo-library description only); reviewed Linux/macOS/Windows plugin registrants/CMake files.
- Web: next-app/src/lib/profile.ts; components/account-panel.tsx, profile-provider.tsx, auth-form.tsx, site-shell.tsx; app/account.css, auth/page.tsx, dashboard/page.tsx, layout.tsx.
- Regressions/fixtures: test/profile_account_test.dart, authentication_access_test.dart, authentication_flow_test.dart, support/fake_backend.dart; next-app/tests/private-profiles.test.ts; e2e/account-profile.spec.ts, auth-polish.spec.ts, auth-signed-in.spec.ts, support/mock-auth.mjs.
- SQL: one approved additive migration and verification/04_profile_preflight.sql, 05_profile_verification.sql.
- Documentation: this report, schema/test receipts, genuine prompt, AI Record 15, AGENTS.md and completion roadmap.

Existing campus data/map/logo, applied earlier migrations, Auth confirmation/configuration, unrelated modules and populated local environment files are preserved. A pre-existing next-env.d.ts dev-generated modification is excluded from the commit if present.

Final credential scans passed for 472 candidate files and 43 staged blobs; staged whitespace checks passed. Ignore checks confirmed populated local configs, raw reports, dependencies/builds and the signed proposal stay excluded. The normal development server was restored at http://127.0.0.1:3000; its Login/Register rendered with HTTP 200 and no page errors, without submitting any form.

## Remaining acceptance

Use existing controlled accounts locally; never send passwords or links in chat. Open Account in each app, edit a synthetic name/picture and refresh the other client. Verify own-only access with the approved dedicated A/B accounts and exact bounded records; obtain separate approval for additional hosted personal fixtures or cleanup. Verify real password changes, current/new email confirmation delivery and session refresh without disabling confirmation. Test gallery permission/cancel/selection and actual keyboard/system Back/session persistence on Android. iOS/gallery runtime needs the appropriate device/build environment. No new hosted settings are needed for the delivered local implementation.

GitHub push, deployment and expanded hosted testing still require applicable approval. Existing comprehensive Auth/CRUD, native acceptance, Vercel and submission roadmap gates remain open.

API references reviewed: [Supabase JS updateUser](https://supabase.com/docs/reference/javascript/auth-updateuser), [Dart updateUser](https://supabase.com/docs/reference/dart/auth-updateuser), [private Storage access control](https://supabase.com/docs/guides/storage/security/access-control), [image_picker platform setup](https://pub.dev/packages/image_picker). Installed SDK source/signatures were checked for the used methods.
