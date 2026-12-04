# Shared campus walking graph

Graph `dnsc-original-v1`, version `2026-12-05.1`. One normalized graph is consumed by Flutter, Next.js and SQL export. No GPS or external directions provider is used.

- Original source map: 1024×589, north-up, SHA-256 `170f1f51fc0f7ab0b02a614bc8fa32a6517e02c81bdabf297a055bc9c9981126`.
- 39 nodes, 40 bidirectional/reviewed connections, 25 location-to-path references, 65 printed location positions.
- Default start `REF` is the printed YOU ARE HERE reference, not the student's measured position. Initial instructions give a compass-facing direction from the first segment.
- Dijkstra costs are aspect-correct image-pixel lengths for selection only; these are never exposed as metres or minutes.
- Turn direction uses travel vectors and image y-down coordinates: positive cross-product is right. Straight turns under 25 degrees are consolidated; near reversal is a turnaround. Identical building references explain that indoor office directions are unavailable.
- Nodes/edges have enabled flags; edge status/restriction and bidirectionality control eligibility. Closed, restricted, disabled and unverified paths are excluded. Explicit building exclusion polygons reject unsafe graph edits.
- Destinations without a connected, reviewed path show their position and the exact fallback: “Walking directions are not yet available for this location. You can view its position on the campus map.”
- Stops are path-side references. No route claims a specific door or crosses a building to reach an office.

The Next.js image and SVG share one transformed stage; Flutter image and CustomPainter share one fixed-aspect-ratio InteractiveViewer child. Zoom, pan, reset, fit and fullscreen preserve alignment. Route controls, swaps, numbered steps and location details use stable content IDs. Shared closures are read from `campus_nav_nodes`, `campus_nav_edges`, `campus_location_navigation` after approved publication; map ID/hash mismatches and network/permission errors fail closed.

## Nodes

| Node | Landmark |
| --- | --- |
| REF | printed YOU ARE HERE reference |
| SCJ | junction beside Student Center |
| SC | path beside Student Center |
| DORM | path below Dormitory |
| SC_E | Student Center south junction |
| BEND | bend toward Laboratory Complex |
| SPINE | junction west of Navigational Building |
| IAAS_OFFICE | path beside IAAS Office |
| LAB | path beside Laboratory Complex |
| NW | north campus path junction |
| ITED_N | path below the northern ITED building |
| NC | north junction beside Clinic |
| CLINIC | path beside Clinic |
| ACADEMIC | path below Academic Building |
| NE | northeast path junction |
| IAAS | path beside IAAS Building |
| ITEDEJ | junction toward eastern ITED building |
| ITED_E | path beside eastern ITED Building 1 |
| EC | eastern campus path |
| EN | junction east of LIRC |
| ILEGG1 | path beside ILEGG Building 1 |
| ES | southeast paved reference |
| ILEGG2J | south path by ILEGG buildings |
| ILEGG2 | path below ILEGG Building 2 |
| SP_S | junction north of Gymnasium |
| NAV | path below Navigational Building |
| LIRC | path beside LIRC north side |
| IC | path below IC Building |
| COURT | path beside Covered Court |
| HRMO | path beside HRMO Building |
| MAIN | central south junction |
| GYM | path below Gymnasium |
| ADM | path beside Administration Building |
| CAFE_J | junction southeast of Cafeteria |
| CAFE | path beside Cafeteria southeast side |
| RDE | north path below RDE Building |
| MRF | north path below Materials Recovery Facility |
| NWJ | northwest campus path junction |
| GUARD2 | path near Guard Post 2 |

## Future corrections

Review the original map and obtain campus confirmation before changing a path. Edit canonical JSON, regenerate SQL, run both graph tests and visually inspect the overlay. For hosted data, prepare a new migration and request approval before execution; never rewrite the applied original migration. Verify a closure on both refreshed clients. A new background map requires new reviewed coordinates and map hash, not rescaling old points by assumption.
