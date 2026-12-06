# Walking directions selection and Clear Route

December 7, 2026, Asia/Manila. Implemented in Flutter and Next.js without changing the map image, graph, campus records, Supabase or routing geometry.

- Normal entry has empty selections with “Select starting location” and “Select destination”, an unhighlighted full map and disabled Get Directions/Swap. The printed reference is an explicit selectable option.
- Contextual links retain only choices the user explicitly requested; they never generate directions on entry. Flutter FAQ no longer supplies an implicit reference start.
- Both fields exclude the opposite selection. Selecting or swapping clears any previous route; only Get Directions generates one. Flutter now accepts the existing printed reference as a destination, matching web reversal over the same graph.
- Clear Route resets both choices, selected destination, route/error/instructions/numbered overlays and map camera, including when the user has only zoomed/panned. Permanent markers/image remain. Flutter invalidates pending refresh results so they cannot restore a cleared route; web clears contextual URL choices so a later refresh cannot restore them.

Validation: Flutter analysis PASS; full suite **81 passed, 4 expected skips**; focused default/generate/swap/clear/pending-refresh/layout cases PASS. Web lint/typecheck/build PASS; **26 unit/database tests** PASS; final selected browser run **24/24 PASS** at desktop/tablet/phone, including route controls, public routes, path closure, geometry/fullscreen and position-only fallback. Existing seven-width layout matrix PASS (one test, 320–1920 px). The closure test was updated to wait for refreshed data and explicitly request directions, rather than expecting the removed automatic generation. New browser captures were visually inspected and remain ignored; the matrix now writes future captures to ignored test results rather than overwriting historical evidence images.

Flutter widget sessions and web Auth/catalog fixtures are isolated; these tests do not establish installed Android acceptance or hosted student CRUD. Native acceptance will be reported separately with the subsequent confirmation-link work. No push, hosted change or deployment performed.
