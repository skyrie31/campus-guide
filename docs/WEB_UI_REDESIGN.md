# Web redesign and local completion report

## Initial audit

Started from clean main at ab43846393895c58a49c21e8cd762948f84be657: 19 genuine commits, 370 tracked files, existing published Flutter/Next.js/shared Supabase implementation. Reviewed root AGENTS, implementation/manual/roadmap/publication reports, existing source/tests and supplied proposal/guidelines. The official seven-module scope is preserved. The signed proposal remains local and ignored. Existing public web pages were a small card/catalog layout with five FAQs and four mapped location records; Flutter already had a tested native redesign and mandatory authentication. No new scaffold/project or backend was needed.

## Implemented local experience

Forest green, warm paper, bundled DM Sans/Source Serif 4, restrained surfaces and editorial typography carry the Flutter identity onto the web. Public landing, feature tour, first-day links, genuine Flutter phone previews, About, Download, authenticated dashboard, desktop sidebar, mobile navigation, map/directions, Ask Campus, public/private search, procedure/info lists/details, account forms and saved records use consistent components and spacing. Original logo/map and seven modules remain.

Shared local data expands 25 to 147 entries, including 65 locations and 60 FAQs. Hosted records win over bundled additions. The 122 new rows and public-read-only graph schema are prepared separately; new favorites are gated until their IDs exist remotely. No hosted change has been executed. See data inventory, source review, matcher, graph and parity reports.

## Actual rendered evidence

Screenshots under `verification/web-expansion/` are captures of the running implementation with isolated Auth/REST fixtures and synthetic personal data, not mockups or hosted acceptance. The responsive browser test exercises 320, 375, 390, 768, 1024, 1440 and 1920 widths, reduced motion, loaded media, mobile menus and route/image alignment. Separate browser tests cover public detail links, map controls/turns/fallback/swaps, assistant relevance/context/ambiguity, owner-specific search, favorite/note CRUD, guest prompts and Auth validation/errors. Exact final results are recorded in `verification/web-expansion/results.json` after execution.

During review, fixed the Turbopack shared-root configuration, incomplete building answers, duplicate FAQ input label, route-arrow/Flutter-marker scaling, compact category scrolling, phone-caption overlap and premature screenshots of lazy/animated media. Screenshot checksum URLs require an exact Next.js local-image allowlist; that production-build issue was corrected. A production test caught registration fields being remounted during a mode change; the form now owns its heading/mode without replacing entered fields. Corrected test assertions for the preserved Services category and Next.js 16's deliberate stripping of Content-Length framing headers. These intermediate failures are not represented as passes.

The final Flutter rendered walkthrough passed 38 captures, 53 intercepted requests and five in-memory personal mutations, with zero hosted requests or page errors. Six reviewed public previews include checksum/source metadata in `next-app/src/data/flutter-previews.json`; they are actual Flutter web renders at a mobile viewport, not native Android screenshots. The complete capture run is in ignored `tmp/web-expansion/flutter-final-ui/`; selected evidence is retained in the public previews and this phase's verification directory.

## Android/download status

Version 1.1.0+2 is compiled locally with the existing ignored shared Supabase configuration. No release keystore exists; Gradle still uses its existing debug signer. `scripts/prepare_android_download.py` verifies real APK version/minimum SDK/signature/hash and writes ignored metadata. `/download` and the fixed-path local `/api/download/android` endpoint offer only a verified present artifact; otherwise they show public-release-unavailable status. HEAD, byte-range, invalid-range and complete byte-count/SHA checks exercise the real file. No APK binary or populated manifest/config is committed. No GitHub Release URL is invented. Proper release signing, application ID review, native device testing and explicit release approval remain required.

## Completion boundaries

Local data milestone: `56eaa85` — `feat(data): add sourced campus references and reviewed walking graph`. Local application milestone: `f5aa962` — `feat: redesign web portal and integrate shared campus directions`. This report, prompt/evidence records and the final whitespace-only cleanup of copied web license text follow in a separate genuine documentation commit. No history was rewritten.

Actual verification: analysis/66 Flutter tests (two ordinary opt-ins skipped), three configured SDK/read tests (one incompatible missing-defines case skipped), fourteen web unit/database tests, lint/typecheck and configured web/APK/Next production builds passed. The production browser suite passed 46 tests with two duplicate width-matrix runs skipped. A targeted seven-width follow-up passed after the last caption-only CSS spacing adjustment and explicitly checked caption/phone separation. All 625 Dart/TypeScript route statuses, paths and instruction texts matched. Exact command scopes, changed paths and APK hash are in the receipt. These are not hosted mutation or native-runtime results.

This phase implements and tests local web/data/Flutter compatibility changes. It does not establish physical route verification, new hosted table counts, real authenticated A/B synchronization, native APK installation, public release or Vercel availability. Required approvals/manual checks are in the completion roadmap. Original applied migrations/seed, source catalog and logo/map remain preserved. Local milestone commits are genuine and require separate push approval.
