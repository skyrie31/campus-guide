# Flutter email confirmation callbacks

December 7, 2026, Asia/Manila. Local implementation and isolated callback tests pass. The user approved the two exact redirect additions below and reports saving them; real email confirmation is the next guided step. No confirmation policy, RLS, database records or Next.js callback were changed. Hosted changes were user-operated, not an agent dashboard/API action.

## Callback contract

- Installed Android signup explicitly requests `com.campusguide.app://auth/callback`. The Android VIEW/BROWSABLE filter accepts that scheme/host/path; `app_links` handles initial launch and resumed/foreground delivery. Flutter router and SDK automatic URI handling are disabled for this callback so only the application controller exchanges it.
- Flutter web signup requests its **own browser origin/base path**, for example `http://127.0.0.1:4300/?campusguide_auth=callback`. The query callback works with static preview servers and strips auth parameters from browser history after handling. It does not open Android or Next.js.
- Next.js signup still requests `<website-origin>/auth/callback`; its existing server callback is preserved. Local simulated website registration/callback and unconfirmed-session enforcement pass at all three sizes.
- Native/web Flutter use the SDK's persisted PKCE verifier and exchange a code, then verify the confirmed user with Supabase before allowing Home. URL bearer tokens, foreign callbacks and duplicate processing are rejected. Failed/expired callbacks show safe messages without logging codes/tokens. A late timed-out HTTP exchange cannot restore access.
- If an email link opens without the original verifier/session, Login explains that the confirmation link was opened and requests sign-in. A bare URI is **not proof** of confirmed identity, so it does not falsely claim verified confirmation. A server-verified confirmed identity without a usable session gets the confirmation-success Login message. No guest bypass is provided.

This is a private-scheme PKCE deep link, **not a verified HTTPS Android App Link**. HTTPS association requires an owned production domain and release-certificate association, neither established here; no domain or signing identity was invented. PKCE prevents another app claiming the scheme from redeeming the intercepted code without this installation's verifier.

## Approved hosted redirect additions

The user approved and reports saving exactly these entries under the **existing** project's **Authentication → URL Configuration → Redirect URLs**. Do not ask for the same approval again or replace existing entries:

```text
com.campusguide.app://auth/callback
http://127.0.0.1:4300/?campusguide_auth=callback
```

Keep the current Site URL and all existing Next.js `/auth/callback` entries. Keep email confirmation enabled. Do not add a service key, wildcard production origin or database change. If using another Flutter preview origin/port/base path, add that exact browser callback only after review; use port 4300 for the documented test:

```powershell
flutter run -d edge --web-hostname=127.0.0.1 --web-port=4300
```

For an already compiled preview, `python scripts/serve_flutter_preview.py` serves the same origin with request logging disabled, so confirmation parameters never appear in access logs.

Then, one step at a time: confirm the allowlist was saved; authorize one controlled confirmation-email attempt for a dedicated account with locally stored credentials; register/confirm from the actual originating client; observe callback plus Home or Login; check duplicate/invalid links and preserved web callback. Native lifecycle acceptance requires an Android device/emulator and the installed new APK. Never share confirmation URLs, codes or credentials in chat/logs. Do not create additional accounts or delete test data without their applicable approval.

## Observed checks

Flutter analysis PASS; **91 tests passed, 4 expected skips**, including callback security/lifecycle/duplicate/late-response cases and Home's retained compact header avatar. Flutter web release compilation PASS. The actual compiled Flutter browser harness passed simulated signup/PKCE exchange, URL cleanup, Home, restart, default/Clear Route and expired-link UI. It contacts no hosted Auth service. The preserved Next.js registration/callback and unconfirmed-session checks passed six browser cases across three sizes using the isolated fixture.

The browser test initially exposed loss of the expired-error fragment during Flutter's hash-route startup. Capturing the initial URI before framework initialization fixes it; the actual browser check failed before and passed afterward. Input-focus/merged accessibility labels in the temporary harness were also corrected; those automation failures were not application defects. Full Flutter selection/generation/swap/reset and pending-refresh cancellation are covered by widget tests; browser coverage of Flutter's route screen is limited to actual default/clear rendering. Next.js's full route interaction browser matrix passed separately.

Android release-mode evaluation build PASS: `1.1.1+3`, 56,261,693 bytes, SHA-256 `e439386d4834a938e126d963ed2938350299515800f25025de1e2649c908a92b`, public configuration/signature verified for all three ABIs. It is **debug-signed for local evaluation**, not a published production release. No Android device or emulator is available; installed link resolution and real native cold/background/foreground confirmation remain **NOT VERIFIED**. No public APK publication/push/deployment was performed.

Reproduce the compiled Flutter browser regression without an environment file:

```powershell
flutter build web --release
# Keep this server running in another terminal; it suppresses auth URL logs:
python scripts/serve_flutter_preview.py
node scripts/check_flutter_confirmation_ui.cjs
```

The real dedicated-account email request remains **pending the separate one-email approval**. No new account, email resend or real confirmation exchange was performed in this implementation phase. User approval/reporting of saved Redirect URLs is recorded separately from observed hosted Auth behavior.

Home removal is restricted to its body profile row and 20-pixel gap; header avatar, Account page and profile loading/customization are preserved. [Route-control evidence](ROUTE_SELECTION_RESET.md) records the preceding independent change.

References: [Flutter plugin deep-link flag](https://docs.flutter.dev/release/breaking-changes/deep-links-flag-change), [Supabase Flutter callback handling](https://github.com/supabase/supabase-flutter/blob/main/packages/supabase_flutter/README.md), [Android verified App Links requirements](https://docs.flutter.dev/cookbook/navigation/set-up-app-links). Implementation was also checked against the exact locally locked SDK, not inferred from latest documentation alone.
