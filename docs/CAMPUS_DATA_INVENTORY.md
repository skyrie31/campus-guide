# Reviewed campus inventory

December 5, 2026 (Asia/Manila). Local implementation; hosted additions are **PREPARED, NOT APPLIED**.

| Kind | Preserved original | Added | Local combined |
| --- | ---: | ---: | ---: |
| Locations | 4 | 61 | 65 |
| Procedures | 4 | 2 | 6 |
| FAQs | 5 | 55 | 60 |
| School information | 12 | 4 | 16 |
| Total | 25 | 122 | 147 |

`shared/campus-knowledge.json` is the canonical reviewed addition/metadata bundle. Flutter loads it as an asset; Next.js imports it; `scripts/export_shared_data.py` generates the two new migrations. Existing hosted records win. Original IDs, bodies, original migration/seed and original logo/map are preserved. Until publication, new IDs are public local reference entries with saving disabled; neither client inserts favorites with a missing catalog FK.

The two new procedures are freshman and transferee admission **preparation checklists**, compact paraphrases of DNSC's official admission requirements. They do not invent fees, deadlines, complete transaction workflows or office locations. Four new information articles describe official program offerings, source limitations and implemented shared-account/download behavior. See the canonical records for their individual provenance/status/date.

## Location inventory

All readable labels in the supplied map were inventoried, including compound labels as distinct references, original office records and label-conflict notes. A coordinate marks the printed building/reference, never a verified entrance. Fields absent in the source remain unverified.

| ID | Location | Category | Routing status |
| --- | --- | --- | --- |
| LOC001 | Registrar's Office | Offices | Connected path reference |
| LOC002 | Library / LIRC | Academic | Connected path reference |
| LOC003 | Accounting Office | Offices | Connected path reference |
| LOC004 | Student Affairs Office | Services | Connected path reference |
| LOC005 | Administration Building | Administration | Connected path reference |
| LOC006 | Clinic | Health and wellness | Connected path reference |
| LOC007 | Cafeteria | Food and dining | Connected path reference |
| LOC008 | Gymnasium | Sports | Connected path reference |
| LOC009 | Student Center | Student services | Connected path reference |
| LOC010 | Laboratory Complex Building | Laboratories | Connected path reference |
| LOC011 | IAAS Building | Academic | Connected path reference |
| LOC012 | IAAS Office | Administration | Connected path reference |
| LOC013 | BUGSAI TBI Office | Campus support | Position only |
| LOC014 | Dormitory | Residential | Connected path reference |
| LOC015 | IAAS Building 2 | Academic | Position only |
| LOC016 | IAAS Building 3 | Academic | Position only |
| LOC017 | IAAS Building 4 | Academic | Position only |
| LOC018 | Food Technology Laboratory Building | Laboratories | Position only |
| LOC019 | Food Innovation Center | Campus support | Position only |
| LOC020 | Chapel | Campus support | Position only |
| LOC021 | Multimedia Resource Center | Learning facilities | Position only |
| LOC022 | GAD Health and Wellness Complex | Health and wellness | Position only |
| LOC023 | College Hostel | Residential | Position only |
| LOC024 | DRM Building | Academic | Position only |
| LOC025 | Executive House | Residential | Position only |
| LOC026 | Clustered Apartment A | Residential | Position only |
| LOC027 | Clustered Apartment B | Residential | Position only |
| LOC028 | NSTP Building | Academic | Position only |
| LOC029 | Cottage 1 | Residential | Position only |
| LOC030 | Cottage 2 | Residential | Position only |
| LOC031 | Cottage 3 | Residential | Position only |
| LOC032 | Cottage 4 | Residential | Position only |
| LOC033 | Cottage 5 | Residential | Position only |
| LOC034 | Cottage 6 | Residential | Position only |
| LOC035 | Cottage 7 | Residential | Position only |
| LOC036 | Cottage 8 | Residential | Position only |
| LOC037 | Cottage 9 | Residential | Position only |
| LOC038 | Cottage 10 | Residential | Position only |
| LOC039 | Covered Court | Sports | Connected path reference |
| LOC040 | HRMO Building | Administration | Connected path reference |
| LOC041 | Navigational Building | Academic | Connected path reference |
| LOC042 | IC Building | Academic | Connected path reference |
| LOC043 | ITED Building 1 (east) | Academic | Connected path reference |
| LOC044 | ITED Building (north) | Academic | Connected path reference |
| LOC045 | Academic Building | Academic | Connected path reference |
| LOC046 | RDE Building | Campus support | Connected path reference |
| LOC047 | Materials Recovery Facility | Campus support | Connected path reference |
| LOC048 | Powerhouse | Campus support | Position only |
| LOC049 | Freshwater Hatchery | Campus support | Position only |
| LOC050 | TLE Building | Academic | Position only |
| LOC051 | ILEGG Building 1 | Academic | Connected path reference |
| LOC052 | ILEGG Building 2 | Academic | Connected path reference |
| LOC053 | OSDS Building | Student services | Position only |
| LOC054 | Grandstand | Sports | Position only |
| LOC055 | Track and Field Oval | Sports | Position only |
| LOC056 | Tennis Court | Sports | Position only |
| LOC057 | Sepak Takraw Court | Sports | Position only |
| LOC058 | Volleyball Court | Sports | Position only |
| LOC059 | Bus Parking Area | Parking | Position only |
| LOC060 | Motorpool | Campus support | Position only |
| LOC061 | Motorcycle Parking | Parking | Position only |
| LOC062 | Guardhouse (original map) | Security | Position only |
| LOC063 | Guard Post 2 | Security | Connected path reference |
| LOC064 | Guard Post 3 | Security | Position only |
| LOC065 | Guard Posts 1 (south reference) | Security | Position only |

## Sources

- **map**: Supplied DNSC campus map — https://dnsc.edu.ph/dnsc-map/
- **official-map**: DNSC Engineering and Infrastructure map — https://dnsc.edu.ph/wp-content/uploads/2025/04/dnsc-map.jpg
- **admissions**: DNSC Admission Requirements — https://dnsc.edu.ph/admission-requirements/
- **programs**: DNSC Program Offerings — https://dnsc.edu.ph/program-offerings/
- **website**: DNSC official website — https://dnsc.edu.ph/
- **project**: Preserved CampusGuide catalog
- **application**: Implemented CampusGuide features

No real student record, credential, signed academic document or extracted private report is part of this inventory.
