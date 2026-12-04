# Campus data review and limits

Reviewed December 5, 2026. **Map review is not campus confirmation.**

The primary navigation image is `assets/images/DNSC_MAP.jpg`, 1024×589, SHA-256 `170f1f51fc0f7ab0b02a614bc8fa32a6517e02c81bdabf297a055bc9c9981126`. It remains unchanged. The current official DNSC map page and its 2302×1352 image were cross-checked for labels; that newer image is not substituted under the original coordinates.

- **map**: Supplied DNSC campus map — https://dnsc.edu.ph/dnsc-map/
- **official-map**: DNSC Engineering and Infrastructure map — https://dnsc.edu.ph/wp-content/uploads/2025/04/dnsc-map.jpg
- **admissions**: DNSC Admission Requirements — https://dnsc.edu.ph/admission-requirements/
- **programs**: DNSC Program Offerings — https://dnsc.edu.ph/program-offerings/
- **website**: DNSC official website — https://dnsc.edu.ph/
- **project**: Preserved CampusGuide catalog
- **application**: Implemented CampusGuide features

## Conflicting / unverified information

- The supplied northern ITED building label is Building 1; the newer official map says Building 2. Keep the supplied label with a review note; ask campus staff to confirm numbering.
- A southeast Guardhouse label differs from IAAS Building 1 in the newer map. Do not silently rename or route through it.
- Original ILEGG labels differ from current Program Offerings' IBPA terminology. Preserve original records and distinguish map label from current institute terminology.
- Original project room/floor/office-hour/process facts remain unchanged and need current office confirmation. New entries do not inherit invented hours, contact people, room numbers or services.
- No verified closures, restrictions, entrance locations, accessibility audit, real distances, walking times or emergency service guarantees were supplied. Every route says “Map-based guidance — physical verification pending.”
- The user explicitly authorized map-based implementation and conservative position-only fallback. This does not establish physical walkthrough evidence.

## Database preparation

`202612050001_reviewed_campus_additions.sql` adds exactly 122 IDs and never updates the original 25. Repeating identical additions is safe; conflicting content aborts the transaction rather than overwriting it. `202612050002_campus_navigation.sql` creates three related public-read-only navigation tables and inserts 39 nodes, 40 edges and 65 location positions. Execute the additions first, then navigation, only after separate explicit approval and read-only hosted conflict/preflight checks. The navigation schema migration is one-time, not a repeatable seed.

Original `campus_content`, `favorites`, `personal_notes`, owner policies, uniqueness and composite note ownership FK remain intact. Prepared graph tables have RLS and only SELECT grants/policies for anon/authenticated roles. Students cannot create, modify or delete official paths. Isolated PostgreSQL tests exercise migrations, RLS, repeated additions, counts and conflicts; this is not evidence of hosted application.

Future campus-authorized corrections use a reviewed migration: update normalized node/marker coordinates, disable an edge/node, add a restriction or change status to closed/unverified. Both clients retrieve this shared graph; transport/permission failures disable directions rather than reinstating potentially closed bundled paths. Only a genuinely missing new relation permits the clearly labelled bundled map review.
