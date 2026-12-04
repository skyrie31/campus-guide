# Search and answer matching verification

The engines normalize case/punctuation and selected stored phrase aliases, use meaningful whole words (including ID and IC), prioritize titles/aliases, require coverage and allow conservative one-character/transposition typos only in words at least five letters long. Prefix fragments such as reg remain rejected. Source URLs, record IDs and provenance metadata are not search vocabulary. Limited Filipino/Cebuano phrase handling is explicitly bounded; there is no general translation model.

Location/procedure intents return the stored building, requirements, steps and responsible office. Ambiguous institute names ask for a choice. Context is used only for a small allowlist of follow-up questions with a real preceding record. Unsupported/unknown questions produce a safe no-match. The web assistant never reads private favorites/notes.

Next.js global search covers public records and, after server-side getUser verification, only the current owner's favorites and notes. RLS and explicit owner filters apply. Auth changes clear personal search UI and refresh the server payload. Synthetic A/B browser checks and separate PGlite authorization tests must be distinguished from live hosted authentication.

Actual test cases live in `next-app/tests/assistant.test.ts`, `search.test.ts`, `navigation.test.ts`, `e2e/public-pages.spec.ts`, `e2e/auth-signed-in.spec.ts`, Flutter `shared_navigation_test.dart` and the preserved search regressions. See the phase receipt for exact executed commands/counts. During implementation, a context-normalization bug, missing building detail in location answers and an ambiguous duplicate FAQ field label were found and fixed. No claim is made that every possible natural-language question is understood.
