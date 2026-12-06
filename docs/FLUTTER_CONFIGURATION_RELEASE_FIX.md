# Permanent Flutter configuration and local release verification

December 6, 2026, Asia/Manila. Local implementation and evaluation build; no GitHub push, APK publication, Vercel deployment or hosted settings/schema changes.

## Confirmed cause

`BackendService` previously used two `String.fromEnvironment` declarations with empty defaults. The ignored `.env.flutter.json` was valid and the existing VS Code profiles correctly passed it, but profiles do not affect plain terminal commands, other launchers or already built binaries. Read-only process inspection found an existing `flutter run` without either define; its frontend compilation also lacked those defines. Saving the file or hot reload could not change that binary. The older local release APK did contain the correct public values in all three ABIs, so the evidence does **not** establish that every previous APK was unconfigured.

## Implementation

- `public_client_configuration.dart` intentionally holds only the existing hosted HTTPS project URL and `sb_publishable_` client key. No local file is loaded as an asset. Supabase documents these as client-visible values; existing Auth and RLS still protect student data. [Public API keys](https://supabase.com/docs/guides/getting-started/api-keys).
- `BackendConfiguration.fromEnvironment` selects that identity only when both overrides are omitted. Supplying either override requires both. Invalid overrides cannot silently select another backend. Runtime validation continues rejecting secret/service-role/authenticated JWTs, non-HTTPS URLs and malformed keys. Explicit development anon keys retain their existing supported behavior; the production script accepts only the reviewed publishable identity.
- Default VS Code debug/Edge/CodeLens profiles have no machine-file dependency. Original explicitly configured profiles remain available. Both debug and production forms show a student-safe setup message; precise technical configuration diagnostics are logged only in debug mode, without values. A setup fault does not offer fake connection Retry or guest access. Genuine connection failures show exactly `Unable to connect. Please try again.` and retain Retry. All confirmed-session guards, account data, modules, designs and original assets remain.
- Android signing reads only ignored `android/key.properties` and its private keystore. Production no longer silently uses debug signing. Without those files the default release command and direct Gradle release task fail. `--allow-debug-signing` passes an explicit Gradle project argument for local evaluation only; the first environment-only attempt was rejected and corrected.
- `build_flutter_release.py` validates and snapshots only the public pair, invokes the same Dart validator, checks hosted email/signup/confirmation and all original catalog records, compiles the APK, verifies signature/version/minimum SDK/Internet permission/configuration in every ABI, checks unchanged source and rechecks the hosted service. Errors stop download eligibility. It never publishes.
- Download metadata stays ignored. The web helper checks schema, successful build/configuration/connectivity/signature checks, source hashes, length and SHA-256. Production additionally blocks unpublished/debug-signed/unaccepted builds. The prior standalone verifier can only recheck a current build receipt; it can no longer bless an arbitrary old APK. The APK browser regression was moved out of an unrelated globally skipped Auth-simulation file into its own spec.

## Observed checks

| Check | Result / limits |
| --- | --- |
| `flutter analyze` | PASS, no issues. Ignored `tmp/` test/render harnesses now excluded; initial whole-tree run exposed those pre-existing temporary warnings and validator import lints, which were resolved. |
| `flutter test --no-pub` | PASS: 76 tests, 4 expected opt-in/environment skips. Explicit invalid-config tests run separately. |
| Empty override authentication/configuration selection | PASS: 19 tests, 2 expected skips. No Home/guest access; one safe form message and credential-free debug log. Login/Register connection failure and Retry recovery covered. |
| Actual SDK initialization with no defines | PASS: 4 tests, 1 environment skip; no account login. |
| `RUN_HOSTED_CONNECTIVITY=true` with no defines | PASS: Flutter SDK read the original 25 hosted catalog records. |
| Python release regressions | PASS: 2 tests, including incomplete/secret/malformed/wrong-project configuration rejection. |
| Actual `flutter run -d web-server --web-port=4302 --no-pub` | PASS: stopped the exact tested process tree and launched a new debug process without defines; real Edge Login/Register enabled with no technical setup messages at 390x844, 844x390, 768x1024. |
| `flutter build web --release --no-pub` + loopback launch | PASS without defines; real app startup/Register at the same sizes. Rendered captures visually inspected. |
| VS Code F5 / Run Without Debugging | Profile/source inspection PASS; actual IDE key/menu execution NOT VERIFIED. Both use the same default program/configuration. |
| Android emulator / physical device | NOT VERIFIED: `flutter devices --machine` lists only Windows/Edge; `flutter emulators` reports none. No installation/native persistence/IME/back/device network claim. |
| Default production script | PASS fail-closed check: missing private release signing aborts and disables the previous download. |
| Evaluation release build | PASS: actual release-mode APK built via explicit debug-signing option; detailed receipt below. |
| Web lint/typecheck/build | PASS; final checks recorded at handoff. |
| Web unit/security tests | PASS: 24, including 3 download regressions. Simulated database identities remain distinct from hosted Auth. |
| Local development download e2e | PASS: 3 viewports, HEAD/range/full checksum/byte count and download page. |
| Production publication gate e2e | PASS: 3 viewports; HTTP 503/no APK link for this unpublished evaluation candidate. |

The initial Flutter compile check caught a const-object field access error; corrected to resolved static finals before successful builds. The old startup smoke test relied on missing configuration and later exposed an async-fixture teardown issue; it now uses the existing isolated backend with normal setup/teardown. Those failed intermediate runs are not counted as passes.

Principal verification commands (repository root unless stated):

```powershell
flutter analyze
flutter test --no-pub
flutter test --no-pub test/backend_initialization_test.dart test/authentication_flow_test.dart --dart-define=SUPABASE_URL= --dart-define=SUPABASE_PUBLISHABLE_KEY=
flutter test --no-pub test/backend_initialization_test.dart --dart-define=RUN_SUPABASE_INITIALIZATION=true
flutter test --no-pub test/hosted_connectivity_test.dart --dart-define=RUN_HOSTED_CONNECTIVITY=true
dart -DSUPABASE_URL=https://example.invalid scripts/validate_flutter_configuration.dart
# Previous command deliberately returns 1: partial override rejected.
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=4302 --no-pub
# Separate terminal, against the completely restarted debug server:
$env:FLUTTER_TEST_URL='http://127.0.0.1:4302'
node scripts/check_flutter_configuration_ui.cjs
flutter build web --release --no-pub
python -m http.server 4300 --bind 127.0.0.1 --directory build/web
# Separate terminal, FLUTTER_TEST_URL=http://127.0.0.1:4300:
node scripts/check_flutter_configuration_ui.cjs
python scripts/test_flutter_release.py
python scripts/build_flutter_release.py --allow-debug-signing
python scripts/prepare_android_download.py
# From next-app, with the correct local development server on port 3000:
npm run lint
npm run typecheck
npm test
npm run build
npm run test:e2e -- e2e/android-download.spec.ts
# Separate production server on 3015, then separate test terminal:
npm run start -- --port 3015
$env:PLAYWRIGHT_BASE_URL='http://127.0.0.1:3015'
$env:EXPECT_PUBLIC_APK_UNAVAILABLE='true'
npm run test:e2e -- e2e/android-download.spec.ts
```

Some SDK worker processes stalled inside the sandbox; actual successful checks were rerun with process/network access. These local servers are loopback only. Production build validation does not publish an artifact.

## Actual APK receipt

- Path: `build/app/outputs/flutter-apk/app-release.apk` (ignored).
- Version: **1.1.1+3**, **56,245,085 bytes**, minimum SDK **24**.
- SHA-256: `f1cb6ff4576e2141a0cdd6eaf328b5630bec8ed49357006dac906a331a06671d`.
- Signature verified: **Android Debug**, explicitly a local evaluation candidate.
- Public configuration found in `arm64-v8a`, `armeabi-v7a`, `x86_64` compiled `libapp.so`; no environment/keystore files bundled.
- Matching client values reached hosted Auth settings and original catalog before/after compilation, and the Flutter SDK independently read the catalog. This is **not** proof of an installed APK making requests on Android.
- `python scripts/prepare_android_download.py` recheck passed. `nativeInstallationVerified`, `authAcceptanceVerified` and `published` remain false; acceptance for a web build cannot certify Android.

## Authorized dedicated hosted account

The user's follow-up authorizes one isolated account, manual email confirmation, actual Flutter/Next.js login/logout/restart/protected-entry checks, and no account/record deletion without another approval. The ignored `.env.auth-test.json` contains its credentials; no values, tokens, raw Auth responses, browser profiles or private screenshots are included in tracked evidence. The test runner never mocks hosted requests and never creates favorites/notes/profile records.

Registration was attempted once through the actual Flutter release-web UI. The runner initially expected a wrapped `user` response and stopped its assertion on the direct-user shape; the check was corrected without repeating signup. A separate sanitized same-account login returned HTTP 400 `email_not_confirmed`, confirming the account requires confirmation. After both user confirmation reports, the actual Flutter Login response still returned that code. **Hosted successful Login/restart/shared access is NOT VERIFIED**, rather than a configuration failure being hidden. Local simulated Login/Register/session/logout checks pass. The user's final follow-up narrowed work to the recurring configuration message, so no resend or further account workflow was performed. The prior hosted runner/receipts remain ignored under `tmp/configuration-fix/`; the committed UI checker now performs startup only and cannot create accounts. No second account, existing student modification, hosted RLS/Auth change or cleanup was performed. The isolated account remains; deleting it requires separate approval.

The final APK was rebuilt after the final form-message change. An intermediate build correctly rejected concurrent source changes and left the old download disabled; the subsequent stable-source build passed. The final actual debug launch was a full process stop/start, not hot reload. A test-only debug-print capture was restored before Flutter's invariant checks, and a mock exception constructor was corrected to match the installed SDK before final tests passed. Browser checks use separate per-port profiles to avoid overlapping test-profile locks.

## Remaining release gates

Supply the existing approved private release signer locally; rebuild without the evaluation option; install/test that exact APK on an Android device/emulator; complete actual confirmed-account native acceptance. Obtain separate approval before pushing or publishing an APK. The production website deliberately offers no APK while these gates remain open. No public APK URL is invented. Root `package-lock.json` was pre-existing untracked user work and remains untouched/excluded from this commit.
