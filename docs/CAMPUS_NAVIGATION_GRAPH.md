# Shared campus walking graph

Graph `dnsc-original-v1`, version `2026-12-05.2`. The canonical `shared/campus-navigation.json` remains compatible with both clients and the existing SQL exporter. This phase completes the Next.js Campus Locator; no Flutter application, authentication, FAQ, other-page UI, database policy or hosted data change was made.

## Source and routing rules

- Original DNSC map: 1024 x 589, north-up, SHA-256 `170f1f51fc0f7ab0b02a614bc8fa32a6517e02c81bdabf297a055bc9c9981126`. All 65 existing marker coordinates and IDs are unchanged.
- 111 nodes, 118 reviewed bidirectional connections, 58 location-to-path references and 50 building/facility exclusions. Geometry was inspected against enlarged original-map regions and the full overlaid graph. No nearest-node connection through unmarked ground is assumed.
- Retained Dijkstra selection with aspect-correct image-pixel costs; no metres, minutes, GPS, entrance or accessibility claims. Left/right are relative to travel with the original image's y-down coordinates. Straight segments are consolidated and identify relevant intervening landmarks. Names and stable LOC-number suffixes identify start/destination references.
- `REF` remains the unchanged printed YOU ARE HERE point, not live position. It now works in either selector and in reverse URL routes. Swap reverses an already displayed route immediately.
- The existing map rendering, controls, marker/step numbering, green route style and shared image/SVG transform are preserved. Shared-lane references explain that the locations need not occupy the same building.
- Disabled, closed, unverified, restricted and one-way edges remain authoritative. Exact segment/polygon intersections reject unsafe shortcuts without a stale validation cache.
- Every route retains: "Map-based guidance — physical verification pending." Routes stop at identified lanes/paved references beside or opposite a location; final approaches remain unverified.

## Coverage measured on December 5, 2026

The denominator is every distinct ordered pair of the 65 campus locations (65 x 64 = 4,160); both travel directions count. Sharing a path reference is covered without drawing a fictitious walking segment.

| Measurement | Before | After |
| --- | ---: | ---: |
| Connected locations | 25 / 65 | 58 / 65 |
| Walking routes | 592 | 3,290 |
| Shared-reference pairs | 8 | 16 |
| Covered distinct pairs | 600 / 4,160 (14.42%) | 3,306 / 4,160 (79.47%) |
| Unavailable distinct pairs | 3,560 | 854 |

All 58 x 57 = 3,306 distinct pairs among the supported locations resolve. The automated suite also covers all 65 x 65 = 4,225 ordered combinations including self selections, plus all 131 cases involving REF (116 supported journeys, 14 unavailable approaches and REF to itself): 4,356 selectable combinations in total. Self selections are excluded from the coverage percentage. Unsupported self selections retain position-only guidance.

Added mapped routes cover the western academic loop and cottages, Chapel, Food Innovation, residential southern loop, apartments, Executive House, Hostel, GAD, DRM, Multimedia, southern guard posts/parking/Guardhouse, Powerhouse/BUGSAI and the TLE/Guard Post 3 approach. Earlier approximate bends near Student Center, Cafeteria, the northern path and Administration were aligned to the visible pathways.

## Remaining position-only locations

- `LOC049` Freshwater Hatchery: an internal path is drawn, but its connection to the main campus is not identifiable without crossing the Academic Building/service area. No through-building connection is invented.
- `LOC053` OSDS Building, `LOC054` Grandstand, `LOC055` Track and Field Oval, `LOC056` Tennis Court, `LOC057` Sepak Takraw Court and `LOC058` Volleyball Court: no connected pedestrian approach is drawn from the Guard Post 3 pathway. Unmarked green space, buildings, the track and courts are not treated as walking lanes.

The 854 remaining distinct journeys all involve these seven locations. Display their existing marker and the established position-only fallback with an explanation. Campus-verified connecting paths are required before expanding their coverage.

## Actual verification

- `npm test`: 18 passed, including all 4,225 campus combinations, REF reversals, shortest-path reverse costs, instruction indices/turns, closures/detours, one-way edges, building-shortcut rejection, map/marker preservation and isolated PostgreSQL/RLS regressions.
- `npm run lint`, `npm run typecheck`, `npm run build`: passed.
- Scoped `npm run test:e2e`: 12 passed across desktop (1440), tablet (768) and mobile (390): new areas, swapping/REF URL reversal, unsupported approaches, shared lanes, original search/categories and map controls, overlay alignment and synthetic hosted-closure refresh. Desktop/mobile rendered captures were visually inspected.
- Actual configured local website: HTTP 200 at widths 1440/390, Cottage 7 to Motorcycle Parking and reverse worked without fixtures; zero page errors. This is a public-content connectivity check, not authenticated or physical-route acceptance.
- Read-only GET checks returned `PGRST205` for all three hosted navigation relations. The existing explicitly labelled bundled-graph fallback is active. No hosted writes were made. The previously unapplied prepared navigation SQL was regenerated with the same schema/RLS and new graph values; it is not execution/deployment evidence.
- The existing Flutter shared-graph regression fixture was adjusted only for the new path vertices and complete REF isolation. `flutter test --no-pub test/shared_navigation_test.dart --reporter expanded`: four tests passed, including all 58 x 58 supported pairs. No Flutter application source changed.

## Future corrections

Review visible paths and obtain campus confirmation for currently unmarked approaches, restrictions, closures and accessibility. Edit canonical JSON and regenerate prepared SQL with `python scripts/export_shared_data.py`; verify all pairs and inspect the overlay. Never rewrite an applied migration. An installed hosted graph overrides the bundle: prepare an additive migration preserving reviewed closures and request approval before any hosted execution. Network/permission/partial-schema/map-hash errors continue to fail closed. A changed background image requires a new map review, not assumed rescaling.

## Modified files in this completion phase

- `shared/campus-navigation.json`
- `next-app/src/lib/navigation.ts`
- `next-app/src/components/campus-explorer.tsx`
- `next-app/src/app/campus/page.tsx`
- `next-app/tests/navigation.test.ts`
- `next-app/tests/locator-coverage.test.ts`
- `next-app/tests/data-migrations.test.ts`
- `next-app/e2e/locator-completion.spec.ts`
- `next-app/e2e/support/mock-auth.mjs` (navigation-closure fixture only)
- `test/shared_navigation_test.dart` (shared-graph expectations only)
- `supabase/migrations/202612050002_campus_navigation.sql` (unapplied prepared graph values only)
- `docs/CAMPUS_NAVIGATION_GRAPH.md`
- `docs/verification/locator-completion.json`
- `docs/AI_ASSISTED_DEVELOPMENT.md`
- `docs/ai-prompts/2026-12-05-campus-locator-completion.txt`

The original applied migration/seed, content, map/logo assets, authentication and all other application pages are unchanged. The pre-existing generated `next-app/next-env.d.ts` development declaration is outside this commit. The normal development server is restored at http://127.0.0.1:3000; isolated test servers were stopped. Changes are committed locally on main; no push was authorized or attempted.
