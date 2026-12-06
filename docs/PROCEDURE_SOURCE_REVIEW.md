# Official content review for the original modules

December 6, 2026, Asia/Manila. This is a source review and a **prepared local correction**, not a hosted publication receipt. No school transaction or institutional approval is implied.

## Student Procedures: actual gaps and prepared correction

The original proposal requires step-by-step guides, requirements and responsible offices. Those controls exist and render in both clients. The remaining defects are content gaps, not missing screens or transaction automation.

The [DNSC homepage](https://dnsc.edu.ph/) links its Citizen's Charter to the public [2026 first-edition manual](https://drive.google.com/file/d/14YW22T52FaJrYgP0xL7abYvY1RRbGpct/view). The retrieved manual has 138 pages; SHA-256 `132ee248d1a86c2a0fb6c15e3c89b11aee53b9c1bfce839ff5368913339fd0de`. Relevant tables were extracted with explicit UTF-8 and pages 18, 67 and 84 were visually inspected. Page references below use the printed PDF page numbers.

| Existing ID | Source comparison | Necessary correction / limit |
| --- | --- | --- |
| `PROC001` Enrollment | Charter pp. 18–22 distinguishes new undergraduate and transferee checklists and advising/enlistment/enrollment confirmation. [Admissions](https://dnsc.edu.ph/admission-requirements/) supplies complementary admission requirements. | Three generic requirements omit the category-specific documents and actual responsible stages. Prepared details identify those categories, conditional checklist, adviser/chairperson/Registrar stages and confirmation. Admission and enrollment remain distinct. |
| `PROC002` Student ID Application | [OSDS](https://dnsc.edu.ph/osds/) documents lost-ID replacement and semestral validation. Charter pp. 19/21 mentions validation and the separate LIRC ID. | These do **not** verify the app's initial school-ID form/photo/claim sequence or its complete requirements. Leave this record unchanged pending an OSDS initial-issuance checklist. Do not copy replacement fees or LIRC instructions into school-ID issuance. |
| `PROC003` Document Request | [Registrar](https://dnsc.edu.ph/college-registrar/) and Charter pp. 67–70 support RFC, document-specific clearance/outstanding requirements, assessed payment, authorized representatives and release instructions. | Prepared details add the supported workflow and conditional documents. They do not claim one checklist covers every certification or give a fee/deadline guarantee. |
| `PROC004` Clearance | Charter pp. 67–68 and 84–85 names the Registrar, form signatories, Assessment Section and Cashiering Services Unit. LMS online clearance is specified for graduate students. | “Administration Building” is not a responsible office. Prepared details name the offices and distinguish financial clearance from the complete signatory process. No universal undergraduate online-clearance claim. |

The exact before/after detail values are reviewable in [procedure-content-review.json](verification/procedure-content-review.json). The new [prepared migration](../supabase/migrations/202612060001_reviewed_procedure_details.sql) updates only details on `PROC001`, `PROC003` and `PROC004`. It preserves original bodies/titles/IDs/location links, other catalog rows, personal records, RLS and grants. It rejects concurrently changed relevant fields and rolls back the entire correction on conflict. Existing metadata is retained. It does not insert additional modules or alter applied migrations/seed files.

**Not executed on Supabase.** The real hosted clients still display the old details. Explicit hosted approval is required by `AGENTS.md`; this review is the concrete package to approve later. First obtain the missing `PROC002` initial-ID facts so the final publication can be assessed together. Local PostgreSQL execution verifies preservation, idempotence, authenticated-role denial and late-conflict rollback; it is not hosted acceptance.

## School Information: original coverage verified

| Existing information | Authoritative source / result |
| --- | --- |
| Overview/history `INFO001–002` | [College Profile](https://dnsc.edu.ph/college-profile/) and [Milestones](https://dnsc.edu.ph/dnsc-milestone/) support the fisheries-school origin, intermediate institution and 1995 DNSC transition. |
| Vision/mission/core values `INFO003–005` | [Official institutional identity](https://dnsc.edu.ph/vision-mission-core-values/). The mission and values are in the page's tab content/script, so the initial text-only page extract was insufficient; the retrieved HTML was checked too. Existing texts agree, allowing capitalization/punctuation. |
| Institutes `INFO006–009` | The [official program page](https://dnsc.edu.ph/program-offerings/) visibly uses IC, IAAS, IBPA and ITED headings. These support the app's original four institute entries. An ILEGG image alternative label conflicts with the visible IBPA heading; this does not invalidate the proposal's implemented institute-information requirement. |
| Campus, website and contact `INFO010–012` | [Official homepage](https://dnsc.edu.ph/) and profile support the New Visayas/Panabo address, official website and published telephone/email. This verifies the published contact reference, not successful delivery of a phone call/email. |

The additional programs on the current website are not an original requirement for an exhaustive program directory. Preserve original content; record the minor program-label variation: the app says “Disaster and Resilience Management” while the official program page says “Disaster Resilience and Management” (BSDRM). Adding all offerings or reconciling institution-wide alias labels is a separate content-maintenance item, not grounds to mark the original **institute information** module missing. No school body or institute was silently renamed.

All 12 original school information pages and their exact hosted bodies rendered in the actual local Next.js production build at three sizes. Flutter's real SDK independently retrieved the same preserved catalog; existing screen/widget tests cover presentation. Native installation remains separate. School Information is **ACHIEVED for the original scope**, with the above limited provenance rather than an assertion that every current school policy is exhaustively listed.

## Ask Campus: original keyword scope verified

Both matchers returned all five original predefined answers for their question and a representative keyword. Added regressions retain whole-word `ID`, reject `grid` and unrelated questions, and exercise actual Flutter selection, empty input and no-result UI. The actual Next.js browser used hosted public data with no request interception: suggested-question activation, all five original FAQ links, relevant topic answers and no-result handling passed at desktop/tablet/phone sizes.

This supports **ACHIEVED** for the proposal's keyword-based FAQ requirement. It does not certify the incomplete linked procedure checklist, general-language intelligence, external AI, arbitrary phrasing or physical route guidance. Procedure facts remain explicitly partial above; they are not disguised by a passing matcher test. No matcher or answer-generation behavior was changed.
