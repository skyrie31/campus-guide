# Next.js login/session investigation

December 5, 2026, Asia/Manila. Scope: authentication only. Existing Login/Register design, Supabase configuration, RLS, email confirmation, protected server guards and password-manager behavior are preserved.

## Actual root cause

The local Next.js development server had been launched in a restricted process without the network access required for server-side Supabase verification. The browser could reach Supabase and authenticate, while the proxy/server guard could not. The guard correctly refused access; the return to Login was therefore not an incorrect-password result or a missing-profile authorization rule.

Observed in a dedicated real-account browser, without recording credentials, email addresses or tokens:

- Password grant returned HTTP 200, a session and an email-confirmed user. One incorrect attempt in the first diagnostic returned 400 / invalid_credentials.
- Browser Auth user verification returned HTTP 200. One session cookie was present at path `/`, with secure=false appropriate to the HTTP loopback origin. JWT expiry was approximately 3600 seconds ahead, not expired.
- The server proxy received the cookie but returned no verified user with a transport error (SDK status 0). A separate read-only profile-schema request likewise returned transport status 0 inside the restricted process.
- Repeating the same read-only request with approved network access returned actual HTTP 401 / 42501, the expected anonymous profile denial. This establishes transport recovery, not authorization bypass.
- Restarted the normal server with approved network access and no fixture preloads. The user then confirmed the existing session opened `/dashboard` and remained after refresh without another sign-in. This final real dashboard result is **user-observed**, not a fabricated automated browser pass. Temporary server diagnostics were removed.

The initial client-state change alone did not fix the user's real attempt; their explicit failure report prompted the deeper server-network check. The password popup is unrelated and remains enabled.

## Focused code changes

- `next-app/src/components/auth-form.tsx`: capture values before changing busy state; preserve entered email on errors; keep loading active during successful navigation; use a fresh same-origin document request to `/dashboard` after the SDK persists its session instead of racing client replacement against a root refresh. Registration design/confirmation behavior is unchanged.
- `next-app/src/components/profile-provider.tsx`: subscribe to Auth changes and resume events even when the server initially rendered a signed-out layout. While a new session is being independently verified, hold the loading state instead of treating the intermediate empty identity as a completed sign-out. Existing verified-user checks and private-state clearing remain in place.
- `next-app/e2e/auth-session.spec.ts`: meaningful regressions for delayed navigation/cookie persistence, missing/unavailable profile queries, invalid credentials/email retention/loading, and a signed-out tab learning another tab's login.

The retained signed-out layout defect was separately reproduced: the original code failed the two-tab/resume regression, while the corrected development build passed it. Standard single-tab mocked login already passed before the patch; do not claim the mocks alone reproduced the real network restriction. Profile errors were already caught separately from Auth and were not the real cause.

Both clients still use the existing public frontend configuration. The SSR browser SDK persists cookies; server clients read Next's cookie jar; the proxy refreshes cookies and verifies Auth; dashboard/favorites continue to require a server-verified, email-confirmed user. No new service key, local-storage-only session, schema, guest access or RLS change was introduced.

## Validation and running locally

Final automated results are preserved in [the sanitized receipt](verification/next-login-session-fix.json). Lint, typecheck, 21 unit tests and production build passed. The final desktop/tablet/mobile browser selection passed **73 tests, with two deliberate duplicate-viewport skips and no failures**, including all 12 new session cases. The targeted four-case regression also passed against the development server. Browser tests use isolated Auth fixtures and actual rendered application code; hosted dashboard/refresh confirmation is recorded separately above. Screenshots/raw diagnostics remain ignored.

The normal development server is running at http://127.0.0.1:3000. Start `npm run dev` from `next-app` in a normal terminal. When an agent starts it under a restricted execution environment, grant that server process network access to Supabase. A successful browser password grant does not prove that the SSR process has connectivity. If the server reports transport failures, restore its connectivity; do not weaken guards, disable TLS/RLS, change keys or ask students to repeatedly reset passwords.

Modified documentation: this report, genuine prompt, AI Record 16, AGENTS.md and the sanitized receipt. Pre-existing root package-lock.json and generated next-env.d.ts changes are excluded from the commit. No hosted data/configuration, Flutter files, push or deployment were changed.

Framework references checked: [Next.js retained layouts](https://nextjs.org/docs/app/api-reference/file-conventions/layout), [router.refresh](https://nextjs.org/docs/app/api-reference/functions/use-router), [Supabase SSR cookies and prefetching](https://supabase.com/docs/guides/auth/server-side/advanced-guide). Installed SSR/Auth SDK source was also inspected. These references support the implementation choices; the transport diagnosis comes from the actual local measurements above.
