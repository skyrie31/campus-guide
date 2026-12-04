# Flutter responsive and interaction verification

December 5, 2026 (Asia/Manila). Scope: redesigned native Flutter widgets, configured browser release and Android debug compilation. Ordinary tests use isolated FakeBackend responses. Browser tests intercept every Auth/REST request and hold synthetic private records in memory. No hosted test account or mutation was performed.

## Commands and results

| Check | Actual result |
| --- | --- |
| dart format on changed Dart source/tests | PASS |
| flutter analyze --no-pub | PASS, no issues |
| flutter test --no-pub --reporter expanded | PASS: 61 tests; two opt-in network tests skipped |
| flutter build web --release --no-pub --dart-define-from-file=.env.flutter.json | PASS, JavaScript release; Wasm dry run reported success; no Wasm build/runtime acceptance claimed |
| flutter build apk --debug --no-pub --dart-define-from-file=.env.flutter.json | PASS; ignored APK, no installation/distribution |
| node scripts/check_flutter_redesign_ui.cjs after | PASS: 36 screenshots, 56 intercepted requests, five in-memory writes, zero hosted requests/page errors |
| flutter devices | Windows and Edge only; no Android runtime target |

Launch built app with `python -m http.server 4300 --bind 127.0.0.1 --directory build/web`, then run the browser review script from the repository root. It uses installed Edge/Playwright from next-app, local CanvasKit and the installed SDK Roboto fallback. The app is compiled with the existing ignored public client configuration; a mismatched backend origin fails the harness. All intercepted test data remains outside app source and hosted storage.

## Widget layout matrix

| Logical size | Auth/keyboard/splash | All authenticated modules/details/private records |
| --- | --- | --- |
| 320 x 568 | PASS | PASS |
| 360 x 640 | PASS | PASS |
| 390 x 844 | PASS | PASS |
| 412 x 915 | PASS | PASS |
| 600 x 960 | PASS | PASS |
| 768 x 1024 | PASS | PASS |
| 844 x 390 | PASS | PASS |
| 568 x 320 | PASS | PASS |
| 1024 x 768 | PASS | PASS |

Forms/modules use 1.6x text; splash uses 2x. Auth forms and the notes editor are checked with simulated keyboard insets at 40% of viewport height, validation displayed and buttons scrolled into view. Modules are scrolled; layout exceptions fail tests. The added rail-resize regression verifies that Campus remains selected and its Academic filter stays selected. Reduced-motion splash completes exactly once. FAQ selection reveals the answer heading below the app bar. Map zoom buttons, pan and reset are exercised.

## Functional coverage

Existing regressions cover mandatory startup Login, separate Register/back, confirmation instructions, session restoration/validation/refresh failures, duplicate-submit prevention, account switching, logout stack reset/system back, direct protected routes, private editor clearing, pending owner-bound actions, favorites/cascade behavior and rule-based/ID matching.

The final actual Edge traversal captures every screen plus empty/error states, performs synthetic signup/login, note create/edit/delete, favorite save/remove with confirmation, map controls, search results/no-results, FAQ selection, session reload, logout and signed-out deep-link denial. Phone and tablet/rail screenshots are visually reviewed. Additional Login snapshots cover 320/360/412/600/768 widths and landscape. Details, list content and dialogs remain vertically scrollable; first-viewport screenshots do not imply that all content fits without scrolling.

## Evidence and outstanding acceptance

Seventeen baseline captures are retained; the baseline walkthrough did not finish. Final after/result.json records the successful rendered-app run: 36 screenshots, 56 intercepted requests, five in-memory writes, zero hosted requests and zero page errors. review.json records checks, artifact fingerprint, preservation and security review. Raw logs and APK remain ignored. Browser fixtures show synthetic identity only.

No physical-device, TalkBack, native IME/predictive-back, iOS or release-signing result is claimed. Simulated keyboard insets are not native keyboard execution. Hosted authenticated CRUD/ownership and real Flutter/Next.js synchronization still require the controlled accounts and approval boundaries in the existing testing plan. The currently required email confirmation setting was not changed.

## Finalization follow-up

The December 5 publication phase reran analysis, 61 local tests, configured builds, SDK/GET-only catalog checks and the isolated 36-capture release walkthrough without changing application source or overwriting the original screenshots. No UI regression was found. See [actual finalization/publication evidence](FLUTTER_FINALIZATION_PUBLICATION.md); earlier local-only statements describe the original redesign checkpoint.
