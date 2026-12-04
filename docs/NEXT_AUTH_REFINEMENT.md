# Next.js authentication refinement

December 5, 2026 (Asia/Manila). Implemented locally, preserving DM Sans/Source Serif, original logo, green-and-white colors and the existing `/auth` and `/auth?mode=signup` routes.

## Result

- Centered, content-sized card with a 45/55 branding/form split; removed the fixed 600px minimum height. The desktop Login card is about 520px tall. Registration grows naturally with its additional field and messages.
- Enlarged/aligned logo and brand name; compact logo row on mobile with the longer editorial text hidden. Consistent 50px inputs/buttons, spacing and borders, full-width submission and text mode-switch links. Existing shell and other-page designs remain intact.
- Independent in-field, keyboard-accessible eye controls for password and confirmation. Browser validation covers email/length/required values; password mismatch and Supabase failures appear in readable alerts. Busy forms disable submission/inputs, show a spinner and restore controls on failure. Registration clears submitted fields and displays email-confirmation instructions.
- Removed Continue as Guest from Auth and personal-feature prompts. `/dashboard` and `/favorites` now redirect to `/auth` unless `getUser()` verifies an email-confirmed user. This is server-side enforcement, not a hidden button. Public campus information remains public; no other-page redesign was performed.
- Successful sign-in and confirmation go to `/dashboard`; logout returns to `/auth`. Fixed an observed local confirmation bug: Next normalized the callback URL to localhost, causing a redirect away from 127.0.0.1 and losing its host-only session cookie. A restricted same-port loopback-host helper preserves local cookies; arbitrary Host/forwarded-host destinations are not trusted. Production canonical origins are unchanged.
- Supabase project/environment configuration, email confirmation, database schema/RLS, Flutter, Campus Locator, FAQs, content and assets are unchanged. No hosted accounts/data/configuration or deployment was created or modified; no push was attempted.

## Actual checks

| Check | Observed result |
| --- | --- |
| `npm run lint` | PASS |
| `npm run typecheck` | PASS |
| `npm test` | 18 existing web/database/locator regressions passed |
| `tsx --test tests/auth-redirect.test.ts` | 1 new callback-origin security regression passed |
| `npm run build` | PASS after resolving the observed encoding/callback issues |
| Scoped Playwright suite | 46 passed, 2 skipped, 0 failed in final run |

The two skips avoid running the manually controlled viewport matrix again under tablet/mobile projects. They are not skipped functional authentication cases. Browser coverage includes 1440x1000, 768x1024 and 390x844; additional Login/Register checks cover 320x568, 375x667, 390x420 (short keyboard-like viewport), 844x390 landscape and 1920x1080. Checked container centering, uniform input/button heights, in-field controls, text/URL mode switches, no horizontal overflow, reachable submission, loading/rejection, invalid inputs, mocked registration/PKCE confirmation/login, logout, protected routes, denied unconfirmed sessions and existing owner isolation. The focused unit regression rejects arbitrary, malformed and different-port Host redirects.

Final command, from `next-app` with the isolated fixture/server running:

```text
PLAYWRIGHT_BASE_URL=http://127.0.0.1:3010 RUN_AUTH_SIMULATION=true
npm run test:e2e -- e2e/auth-polish.spec.ts e2e/auth-guest.spec.ts e2e/auth-signed-in.spec.ts e2e/public-pages.spec.ts --grep-invert "location search|conversational questions|refreshing map"
```

Auth calls, accounts, confirmation code and private-record operations in this suite are synthetic loopback fixtures. This does not prove live email delivery or actual hosted student-account behavior. The empty Login/Register forms were also captured on the actual configured local website at desktop/tablet/mobile sizes without fixtures. Desktop/tablet/mobile captures were visually inspected; no final alignment or overflow failure remains in these checks. A physical phone's native keyboard was not exercised.

The initial browser run exposed one real callback-host defect plus ambiguous test selectors introduced by the accessible eye buttons/Next route announcer. The local fix and exact/scoped selectors passed on rerun. Initial test-file UTF-8/BOM corruption was corrected before the successful final lint/type/build run. An incomplete mobile baseline capture stalled on a hidden lazy image; it was not presented as baseline proof, and final captures use eager image decoding.

Local screenshot evidence remains ignored under `tmp/auth-polish/final-{login,register}-{1440,768,390}.png`; the Playwright run also generates `next-app/test-results/*-auth-*.png`. No credentials or populated environment files are included in the committed evidence. Sanitized counts/limits are in `verification/next-auth-refinement.json`. Team design review and a real existing-account/email walkthrough remain manual acceptance steps.

## Modified files

- `AGENTS.md` (current web authentication policy and genuine-record count)
- `next-app/src/app/auth/page.tsx`
- `next-app/src/app/auth/callback/route.ts`
- `next-app/src/components/auth-form.tsx`
- `next-app/src/components/guest-auth-prompt.tsx`
- `next-app/src/components/icon.tsx` (eye icons only)
- `next-app/src/app/globals.css` (authentication selectors only)
- `next-app/src/app/dashboard/page.tsx` (guard only)
- `next-app/src/app/favorites/page.tsx` (guard only)
- `next-app/src/lib/auth-redirect.ts`
- `next-app/tests/auth-redirect.test.ts`
- `next-app/e2e/auth-polish.spec.ts`
- `next-app/e2e/auth-guest.spec.ts`
- `next-app/e2e/auth-signed-in.spec.ts`
- `next-app/e2e/public-pages.spec.ts` (new protected-route expectation only)
- `next-app/e2e/support/mock-auth.mjs` (synthetic confirmation/unconfirmed cases only)
- `docs/NEXT_AUTH_REFINEMENT.md`
- `docs/verification/next-auth-refinement.json`
- `docs/AI_ASSISTED_DEVELOPMENT.md`
- `docs/ai-prompts/2026-12-05-next-auth-refinement.txt`

The pre-existing generated development declaration `next-app/next-env.d.ts` is excluded from this commit. Read the actual local commit hash/subject from Git; it is not GitHub publication evidence. Publishing requires separate approval.
