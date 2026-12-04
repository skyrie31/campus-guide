# Flutter responsive UI review

Current Flutter access policy was superseded on December 5: all modules now require authentication and configured launch arguments. This report preserves its earlier observed results. See [the current review](FLUTTER_MANDATORY_AUTH_CONFIGURATION_REVIEW.md); Next.js guest behavior is unchanged.

December 4, 2026 (Asia/Manila). Incremental changes to the existing seven-module Flutter app; green/white theme, logo, original map/catalog, navigation destinations and functionality are preserved. No additional package or unrelated Next.js change was needed.

## Screen audit and resulting behavior

| Module/screens | Existing issue or retained behavior | Result |
| --- | --- | --- |
| Splash | Extra navigation timer, unconditional Home, foreground could not scroll | Original animation/artwork preserved; central gate; scrollable safe foreground and session-wait feedback |
| Login/Register/account | Combined plain account form; no visibility controls or separate pages | Dedicated branded pages, 440px form maximum, SafeArea/LayoutBuilder/scrolling, keyboard actions, loading/validation/visibility; readable account page |
| Home and navigation | Section rows and fixed-height navigation failed with enlarged text | Wrapping section actions, existing adaptive quick-access grid preserved, text-aware bottom-bar height, readable constrained content; offline banner wraps instead of fixed 52px height |
| Campus/map/search | Map toolbar/location heading rows overflowed; fixed filter strip clipped larger labels | Wrapping actions/counts, taller text-aware filter strip, constrained scrolling; original image/InteractiveViewer retained |
| Full-screen map | Overlay title/instructions competed with controls | Bounded/flexible title and instruction text; pan/zoom/reset and full image aspect ratio preserved |
| Locations/details | Long content already scrollable; tablet text stretched | Shared readable width and SafeArea; original walking directions/details/stars preserved |
| Student procedures/details | Section title rows overflowed on small screens | Expanded wrapping titles and constrained scrolling; steps/requirements/responsible-location links retained |
| Ask Campus/FAQ | Existing search and long answers already scroll | Constrained readable width; existing whole-word matching including ID unchanged |
| School information/details | Long content already scrollable; tablet text stretched | Shared constrained width; all original school content preserved |
| Favorites | Saved-section headings overflowed at larger text | Wrapping expanded headings and readable scrolling for populated/empty states; ownership and removal confirmation preserved |
| Personal notes | Editor overflowed above a keyboard on small/short screens | Scrollable dialog title/content, constrained list, accessible actions; existing owner/editor cleanup retained |
| Search | Empty state overflowed in landscape; fixed header reduced keyboard space | One outer scroll for field/categories/results, bounded reading width, shrink-wrapped result list; matching/results unchanged |
| Shared dialogs | Long text needed room above the keyboard | Guest and favorite-removal dialogs can scroll; choices and destructive-action confirmation retained |

`ResponsiveContent` centralizes a maximum 960px reading width without clipping vertical content. Authentication forms use 440px. The home quick-access grid already adapted by width and text scale; it was retained. No coordinates, markers, GPS features, office facts or records were invented. No pre-change screenshot is presented as newly observed evidence.

## Actual layout verification

`test/responsive_screens_test.dart` has sixteen matrix cases (two per viewport). All passed:

- 320 -> 568, 360 -> 640, 390 -> 844, 412 -> 915.
- 600 -> 960, 768 -> 1024.
- Landscape 844 -> 390 and 568 -> 320.

Every viewport exercised Login/Register at 1.6? text with keyboard insets equal to 40% of screen height; submission and guest controls were scrolled into view. Splash was checked at 2? text. Main tabs and separate map/search/location/procedure/school-info/favorites/notes/account routes were checked at 1.6? text with scrolling; note editors were opened with keyboard insets and their actions accessed. These are logical Flutter widget viewports, not physical Android device screenshots.

Initial runs actually found overflow in navigation, map toolbar/counts, procedure/favorites headings, search empty state and a keyboard-visible note editor. The fixes passed the corrected matrix. A first draft changed a Row to Wrap without removing its Expanded child; that implementation mistake was corrected. Incorrect school-detail fixture member names and the old AppBar back-button test assumption were corrected as test maintenance, not reported as product defects.

The final full suite passed 52 tests with one hosted opt-in skipped. Flutter analysis passed. Flutter web release compilation passed. Android debug APK build also passed (`flutter build apk --debug --no-pub --dart-define-from-file=.env.flutter.json`), producing `build/app/outputs/flutter-apk/app-debug.apk` (156148291 bytes; SHA-256 `d2dec0a3752523f7ac3ac5cd8602c96ecbf1013214ffe251f7e3ebbd6be8f6dc`). The generated APK/raw build log remain ignored; this is not a release/distribution or native runtime result.

## Browser evidence and repeat commands

The local release app passed a separate headless Edge flow at 390x844 and 768x1024 using `scripts/check_flutter_auth_ui.cjs`. One synthetic signup/login, browser reload persistence, logout to Login and explicit guest/private gating passed, with zero page errors and no hosted Auth/REST requests or personal writes. The test intercepts all backend traffic and aborts mismatched project targets. Rendering/fonts still use ordinary Flutter web assets. An initial sandbox renderer fetch was blocked; the approved browser run loaded those assets successfully. Flutter semantics proxy inputs required real keyboard/focus timing, and the live announcement required a scoped message locator; those fixture refinements are not application failures.

Four screenshots were visually inspected: [phone Login](verification/flutter-auth-ui/phone-login.png), [phone Register](verification/flutter-auth-ui/phone-register.png), [tablet Login](verification/flutter-auth-ui/tablet-login.png), [tablet Register](verification/flutter-auth-ui/tablet-register.png). Forms fit the tested viewports, maintain the logo/colors and remain constrained on tablets. The screenshots contain empty forms, no real account details. Keyboard/landscape evidence is from the widget matrix, not a physical-device screenshot. Sanitized results: `verification/flutter-auth-responsive.json`.

From the repository root, build with `flutter build web --release --no-pub --dart-define-from-file=.env.flutter.json`, serve `build/web` using `python -m http.server 4300 --bind 127.0.0.1 --directory build/web`, then run `node scripts/check_flutter_auth_ui.cjs` in another terminal. The existing Next.js Playwright dependency and Edge are reused; no package installation or Next.js change is required. This command opens an isolated browser and overwrites only its four documented screenshots; it never intentionally contacts hosted Auth/REST. Stop the static server after local review.

## Remaining acceptance

No Android emulator/phone was connected; Flutter's device inventory listed Windows and Edge. Widget system-back events verify route-stack behavior but do not establish native predictive-back/device behavior. SDK license status was reported unknown by `flutter doctor -v`. Real touch/IME behavior, native restart persistence, target-device text accessibility and hosted account/CRUD/synchronization acceptance remain NOT VERIFIED. No Vercel deployment or GitHub push was performed.

## Affected files

All existing screen implementations were inspected. Layout changes are in home, campus, FAQ, school-info/detail, procedures/detail, location detail, favorites, notes, search, splash, account and full-screen map Dart files; main navigation was moved intact into its own screen file and refined. Shared widgets: new `responsive_content.dart`; updated `guest_account_prompt.dart` and `favorite_removal_dialog.dart`. Tests: new `responsive_screens_test.dart`, authentication-flow regressions and existing guest/system-back regression. Original image assets, school catalog, models, theme, migrations and seed are preserved. Detailed startup/service files are listed in `FLUTTER_AUTHENTICATION_REVIEW.md`.
