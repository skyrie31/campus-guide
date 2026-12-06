# CampusGuide official module compliance

**Superseded count:** the [original-scope completion follow-up](MODULE_COMPLETION_REPORT.md) now records **4/7 ACHIEVED and 3 PARTIALLY ACHIEVED**, with new official-source and test evidence. The report below preserves the earlier 2/7 audit as historical evidence.

December 6, 2026 (Asia/Manila). The latest module-only request narrows the earlier general grading audit. This report evaluates the seven approved modules, not additional features, deployment scoring or presentation deliverables.

**Result: 2 of 7 modules ACHIEVED in the verified local functional scope; 5 PARTIALLY ACHIEVED. All seven are implemented. The complete official functional scope cannot yet be declared achieved.** No claim of installed Android acceptance or successful hosted cross-platform personal CRUD is made.

The approved descriptions were read from Section IV of the local signed `lib/services/docs/FINAL_TERM_PROJECTPROPOSAL.pdf`, with the technical floor in Sections III-IV of `lib/services/docs/IT415-Final Project Guidelines.pdf`. The signed original remains local and ignored. Current source, original catalog, shared additions, migration/RLS definitions, existing manual plans and fresh tests were inspected. Twenty earlier genuine task records provide historical context; they are not substitutes for execution in this review.

## Status and evidence rules

- **ACHIEVED:** the original module's functional requirements were observed using actual client code in the widget/browser environments named below. This is not certification of untested native devices or public production.
- **PARTIALLY ACHIEVED:** implementation and some checks pass, but a required content or shared-service acceptance check remains incomplete.
- **NOT ACHIEVED:** a required function is absent or demonstrably broken. No entire official module is classified this way after the local map repair.
- **BLOCKED:** a particular verification needs an Android target, a confirmed dedicated account/approval, or authoritative campus information. Blocked subchecks remain visible inside partial modules.

Flutter widget tests execute the real screens/services with isolated backend fixtures. Next.js browser tests execute the actual production build with a separate loopback Auth/catalog fixture. Neither establishes hosted JWT ownership or native Android behavior. The separately described live checks are GET-only requests to the existing Supabase project.

## Seven-module compliance matrix

| Official module | Flutter status | Next.js status | Actual supporting evidence | Missing requirements / necessary action | Overall |
| --- | --- | --- | --- | --- | --- |
| **User Authentication** - register, log in/out to access personal information | PARTIALLY ACHIEVED | PARTIALLY ACHIEVED | Real forms/gates; widget and browser signup, invalid credentials, confirmed/unconfirmed sessions, persistence simulation, Cancel/Log out and route-stack checks. Fresh SDK configuration and hosted email-provider checks pass. | Hosted successful confirmed-account login, actual restart and the same account in both clients remain BLOCKED. Last observed dedicated-account Flutter response was `email_not_confirmed`, not a missing-config error. Obtain approval before further hosted account operations. | **PARTIALLY ACHIEVED** |
| **Home and Navigation** - quick access to major features | ACHIEVED locally | ACHIEVED locally | Flutter navigation/rail, module entry, responsive and system-back widget cases passed; web dashboard/module links, every public/detail route, desktop/tablet/phone navigation and not-found handling passed in the actual browser build. | No confirmed local navigation defect remains. Native touch/IME/hardware-back acceptance is not claimed. Deliberately protected signed-out pages are not broken links. | **ACHIEVED** |
| **Campus Map and Location** - interactive map, search/filter and location details | ACHIEVED locally | ACHIEVED locally after repair | Flutter InteractiveViewer pan/zoom/reset and layout tests; web location search, categories, details, SVG/image alignment, zoom/pan/reset/fullscreen/Escape tests. A new fullscreen hit-test regression failed before the repair and passed at all three browser sizes afterward. | Original scope is verified locally. Per-location number badges are not implemented: existing circles/name labels and numbered **route steps** must not be described as numbered location markers. Directions are an additional map-only enhancement; physical access is not certified. | **ACHIEVED** for the original module |
| **Student Procedures** - guides, requirements and responsible offices | PARTIALLY ACHIEVED | PARTIALLY ACHIEVED | All four required stable records exist, load from the hosted catalog and render description/requirements/numbered steps/office/related-location/save controls; isolated favorite flows pass. | Current official completeness is not verified. Original requirements are generic; Clearance names a building rather than a specific responsible office. Obtain undergraduate office confirmation and a reviewed future content migration; do not silently rewrite hosted originals. | **PARTIALLY ACHIEVED** |
| **Ask Campus / FAQ** - keyword-based campus answers | PARTIALLY ACHIEVED | PARTIALLY ACHIEVED | Predefined FAQs, input, actual SearchMatcher/rule-based answers, context, language variants, conservative typo matching, whole-word `ID`, clarification and no-result feedback pass. Eleven representative questions were evaluated separately in each client. Web question entry/conversation tests passed. | Matching works; full answer accuracy inherits the unresolved procedure/school-content review. Some specific wording still requests clarification. Review those stored answers, preserving conservative matching; no external AI chatbot is needed. | **PARTIALLY ACHIEVED** |
| **School Information** - history, institutional identity, institutes and contacts | PARTIALLY ACHIEVED | PARTIALLY ACHIEVED | Shared original IDs/bodies match hosted content; all required topics are present in both clients. Official profile/history, vision, published contact and website references were compared. Actual detail navigation and responsive rendering pass. Bullets render correctly. | Institute naming is inconsistent even across official references/map labels; confirm current names/completeness before declaring every record current. Keep the original records and documented uncertainty until a reviewed correction is approved. | **PARTIALLY ACHIEVED** |
| **Favorites and Personal Notes** - save/view/update/remove personal records | PARTIALLY ACHIEVED | PARTIALLY ACHIEVED | Actual widget/browser frontend save/remove/note CRUD, owner changes, duplicate protection, refresh, confirmations, feedback and private search pass using isolated fixtures. PostgreSQL tests exercise owner policies/composite FK/cascade. Hosted anonymous private reads are denied. | Actual confirmed-account frontend CRUD, persistence after a real restart, same-account cross-platform refresh and hosted A/B JWT ownership remain BLOCKED. Do not count mock identities or source ownership filters as live RLS acceptance. | **PARTIALLY ACHIEVED** |

Public Next.js campus information intentionally remains open. `/dashboard`, `/favorites` and personal actions require a server-verified, email-confirmed user. Flutter requires a confirmed valid session for all campus modules. No guest authentication bypass was restored.

## Procedure records: presence versus verified school policy

| Required procedure | Description | Requirements | Numbered steps | Stored responsible office | Related record | Verification limit |
| --- | --- | --- | --- | --- | --- | --- |
| Enrollment `PROC001` | Present | 3 generic items | 5 | Registrar's Office | `LOC001` | A generic "required enrollment documents" item is not a complete approved freshman/transferee checklist. |
| Student ID Application `PROC002` | Present | 3 items | 6 | Student Affairs Office | `LOC004` | Official OSDS information supports ID-related services, but replacement/validation instructions do not establish the complete initial-ID process. |
| Document Request `PROC003` | Present | 3 generic items | 6 | Registrar's Office | `LOC001` | Current Registrar guidance includes online and walk-in options and document-specific requirements omitted by the generic guide. |
| Clearance `PROC004` | Present | 3 generic items | 6 | Administration Building | `LOC001` | This is a building, not a verified responsible office/checklist for each undergraduate clearance purpose. Graduate procedures must not be assumed to apply to freshmen. |

The UI has save controls for all four; cloud mutations are tested only with isolated identities. Existing IDs/bodies were preserved. No fees, processing durations, office locations or policies were invented.

Evidence for review, checked December 6: [DNSC admissions](https://dnsc.edu.ph/admission-requirements/), [College Registrar](https://dnsc.edu.ph/college-registrar/), [Student Development and Services](https://dnsc.edu.ph/osds/). These support a content review; they do not certify the app's original four guides as complete. No official form was submitted during verification.

## Map: original requirements and extra navigation

Original map exploration, search, explicit categories and detail views are present in both clients. The map/logo and normalized coordinates remain unchanged. Nearby-landmark metadata, start/destination controls, highlighted paths, route swaps and numbered instruction steps are already implemented and tested locally.

The combined reference bundle has 65 locations, 111 nodes, 118 edges and 58 routable destination references. Seven locations use the documented position-only fallback. Node graph tests exercised 4,225 ordered location pairs; they do not establish physical shortest paths or real walking distances/times. Each route retains "Map-based guidance - physical verification pending" in the UI's existing typographic form. No GPS, entrance or accessibility guarantee is introduced.

Fresh hosted checks returned `404/PGRST205` for all three new navigation relations. The labelled bundled map review is therefore used under the existing missing-relation rule; permission/network/hash failures must still disable routing. Applying graph migrations or adding location-number badges is not required to complete the original map module and was not done here.

**Fixed defect, commit `311dfb4`:** the sticky map column created a stacking context below outside header/route content. Raising that column only while its existing map is fullscreen fixes the overlap without moving the map DOM or redesigning it. The new test checks which element actually receives pointer hits inside the expanded map, rather than checking only a CSS class. [Before](verification/compliance-audit/fullscreen-map-overlap.png) and [after](verification/compliance-audit/fullscreen-map-fixed.png) were inspected. Pan/zoom/reset, geometry, filters, close/Escape and all three viewports still pass.

## Representative Ask Campus checks

These are representative test questions, not a claimed student interview/user study. Both existing matchers ran against the shared public bundle; the frontend interaction tests separately exercised question input and displayed replies.

| Question | Observed result in Flutter and Next.js |
| --- | --- |
| Where is the library? / Asa dapit ang library? | `LOC002`, Library/LIRC |
| Where is the registrar? | `LOC001`, Registrar's Office |
| What are the requirements for student ID? | `PROC002`, stored ID requirements |
| How do I enroll? | `PROC001`, stored enrollment guide |
| What documents do I need for clearance? | Both request clarification between two procedure candidates; conservative but less direct than desired. |
| What is DNSC's mission? | `FAQ034`, stored mission answer |
| Where can I see the core values? | Flutter selects `INFO005`; Next.js selects `FAQ035`. Both select the same topic, but answer IDs are not identical. |
| What is the official DNSC website? | `FAQ037`, official website answer |
| grid | No matching information; does not match `ID`. |
| Where is IAAS? | Five candidate buildings; asks for clarification instead of guessing. |

Useful location/identity answers and whole-word matching are verified. Returning the stored procedure checklist is not independent proof that the checklist is official/current. The existing rule-based SearchMatcher was not changed.

## School information checks

History/overview (`INFO001-002`), vision (`INFO003`), mission (`INFO004`), core values (`INFO005`), institute entries (`INFO006-009`), campus overview (`INFO010`), official site (`INFO011`) and contact/address (`INFO012`) are present in the original shared catalog. Both clients use the same hosted records and shared additions; the fresh hosted comparison matched all 25 originals exactly.

The [official College Profile](https://dnsc.edu.ph/college-profile/) and [Milestones](https://dnsc.edu.ph/dnsc-milestone/) support the institutional origin and 1995 transition. The [official identity/contact page](https://dnsc.edu.ph/vision-mission-core-values/) supports the vision and published contact details; the institutional PDF's footer also contains the mission/core values. The [official program listing](https://dnsc.edu.ph/program-offerings/) uses an IBPA heading with an ILEGG image label, while other official material uses ILEGG. This conflict requires school confirmation, not a guessed rename. Program lists should not be represented as exhaustive current offerings without review.

An apparent bullet-encoding problem was an audit extraction error: Python's default Windows decoding was initially used on a UTF-8 catalog. Explicit UTF-8 inspection and the browser check confirmed correct stored/rendered bullets. The unnecessary display-normalization edits were removed; neither source facts nor rendering code were changed for this false positive.

## Actual test evidence and limits

| Check | Observed result |
| --- | --- |
| Fresh `flutter analyze` | PASS, no issues |
| Fresh `flutter test --no-pub` | 76 passed, 4 expected opt-in/environment skips |
| SDK initialization + hosted catalog opt-ins, without defines | 5 passed, 1 expected environment skip; no account operations |
| Audit-only Flutter question set | 1 test passed; eleven question results recorded |
| Web lint/typecheck/production build | PASS, including checks after the CSS fix |
| Web unit/isolated database tests | 24 passed before and after the CSS fix |
| All-module browser selection | 97 passed, 2 deliberate duplicate-viewport skips before the repair; production-build server with isolated Auth/data only |
| New fullscreen regression | Real overlap assertion FAILED before the CSS fix; 3 passed after the fix, desktop/tablet/phone |
| Read-only hosted JS check | Both local client configurations match; 25 exact original rows, anonymous favorites/notes denied |
| Hosted Auth/profile/navigation GET checks | Email provider/signup enabled, confirmation required; profile anonymous read denied; navigation relations absent |
| Existing release APK re-verification | Version `1.1.1+3`, 56,245,085 bytes, minimum SDK 24, valid **debug** signature; approved public configuration found in all three ABIs |
| Android device/emulator | None available; installation, native restart/IME/touch and live native Auth are BLOCKED |
| Hosted confirmed-account CRUD/sync/A-B testing | Not performed in this task; no new account, resend, private mutation, deletion or hosted setting change |

The APK configuration fix is substantive: bundled public identity is compiled into the actual APK and used by SDK/read-only hosted checks. Hiding technical text alone is not counted as verification. No actual installed APK connection is claimed. Native release signing/distribution is separate from the seven module definitions.

The earlier broad check also verified public source history; it did not publish the local configuration fix. No GitHub push/deployment is part of this module task. Production availability is not inferred from running Next.js in production mode on loopback.

Reproducible commands and detailed results are in [the sanitized receipt](verification/module-compliance.json), the named tests and [configuration verification](FLUTTER_CONFIGURATION_RELEASE_FIX.md). Browser configuration used `PLAYWRIGHT_BASE_URL=http://127.0.0.1:3016`, `RUN_AUTH_SIMULATION=true`, and the separate `e2e/support/mock-auth.mjs` loopback fixture. Normal production guards were not weakened. Temporary server-start/fixture-output-path setup errors were corrected and are not counted as application failures or test passes.

## Only necessary remaining work

1. **Host acceptance - approval required:** confirm the existing dedicated test account, then approve a bounded real frontend Auth/CRUD/persistence/refresh/owner-isolation exercise using dedicated accounts. Additional account operations, test records and cleanup need the requested approval. Preserve email confirmation and RLS.
2. **Procedure accuracy - campus input and hosted approval required:** obtain office-reviewed undergraduate checklists/responsible offices for the four existing IDs. Prepare a reviewed future data correction only after facts are established; apply no hosted migration without approval. This also closes the dependent FAQ answer review.
3. **School information:** resolve institute terminology and current program coverage with the school while preserving IDs/original records and both-client consistency. Do not invent missing facts.
4. **Native acceptance - device required:** run the existing Flutter application on a device/emulator with a confirmed dedicated account, checking entry, back/navigation, keyboard, map interaction, restart and saved records. Until observed, retain the native limitation.

No new chatbot, modules, redesign, GPS, fees, route promises or extra campus records are needed. Per-location numbered badges and publication of the extended graph are enhancements, not reasons to expand the original seven-module scope. The recommended next action is approval for the bounded hosted verification plus obtaining authoritative procedure information, rather than more feature development.

Proposed hosted verification scope, **not executed or authorized by this report**: use two dedicated accounts with credentials kept locally; A saves only `LOC001`, B only `LOC002`, with one temporary note each. Exercise frontend create/read/edit/refresh, same-account cross-client persistence, expected-denied cross-owner attempts, and deletion only of those isolated test records, plus Cancel/Log out and restart checks. Stop on any unexpected mutation. Creating another account, resending confirmation, deleting test records/accounts or altering hosted configuration requires explicit approval covering the corresponding operation; do not touch existing student data.
