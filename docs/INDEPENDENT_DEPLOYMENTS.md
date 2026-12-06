# Independent frontend deployment and Android distribution

December 7, 2026, Asia/Manila. **Both public frontends PASS for observed public/
signed-out checks; confirmed Auth, private CRUD and native release remain pending.**
The previous source publication is complete: read-only `git ls-remote` matched
`4e8e78ffa8c4b443899581220106dad5bea8dadc`. This phase changes deployment files
only; it does not repeat previous commits or certify all seven hosted modules.

## Current targets and approval boundary

| Target | Actual state |
| --- | --- |
| Next.js `campus-guide` | Created/deployed by authenticated CLI/API after approval; GitHub `main`, root `next-app`, Next.js preset and both public variables for Production/Preview. READY. |
| Flutter `campus-guide-mobile` | Separate actual prebuilt Flutter app with responsive phone wrapper. READY; no remote Flutter SDK required. |
| Public frontend URLs | [Next.js](https://campus-guide-beryl.vercel.app), [Flutter](https://campus-guide-mobile.vercel.app). Verified in fresh Edge sessions after stopping local servers. |
| Android | Existing `1.1.1+3` is debug-signed evaluation only. Private release signing absent; no connected Android device or emulator. No public release asset. |

Vercel CLI 68.6.0 sign-in succeeded. Before creation its workspace listed only the
unrelated portfolio; the user confirmed CampusGuide was still on Import. Approval
then covered the two exact projects. The portfolio is untouched. Do not complete
the old Import form and accidentally create another project.

The initial four deployment commits and corrective `4aedd44` were pushed with
their explicit approvals. Additional local runtime/test/result commits require
fresh push approval. Project creation/public deployment is approved/completed.
Production Supabase URLs were separately approved and user-reported saved.
Final GitHub Release publication remains separately gated. Preserve confirmation, RLS, accounts
and all existing redirect entries. Do not deploy the entire working folder using
an unreviewed upload manifest.

## Next.js build and configuration

Root directory: `next-app`; preset: Next.js; Node: 24.x; install: `npm ci`;
build: `npm run build`; output: framework default, **not static export**.
Enable access to source outside the root because `shared/`, bundled fonts and
the reviewed Flutter public-configuration source are shared repository inputs.
`next-app/vercel.json` records install/framework/build settings. The production
configuration validator rejects missing, incomplete, secret or foreign-project
client values without printing their contents. Auth verification still runs on
the server; campus public routes remain public.

Required Production and Preview environment variables, with the exact values
from the reviewed ignored local file:

```text
NEXT_PUBLIC_SUPABASE_URL
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
```

The actual `.env.local` contains exactly these two names; both are nonempty and
match the bundled approved public configuration. No additional Supabase secret
is required. Local production build, public hosted reads and anonymous denial of
private records PASS. `npm run check:hosted` compares against the public Dart
source; it no longer requires a populated `.env.flutter.json` in a fresh checkout.

```powershell
cd next-app
npm.cmd ci
npm.cmd run lint
npm.cmd test
npm.cmd run build
npm.cmd run typecheck
npm.cmd run check:hosted
```

The app remains independent: no Flutter iframe, mobile-preview page or recreated
Flutter UI inside Next.js. Existing screenshots and modules remain.
`.vercelignore` and output-tracing exclusions keep local credentials, signing,
builds, private data and the signed academic original out of deployment sources.

## Independent Flutter Web package

```powershell
# Repository root; uses only the reviewed bundled public client values.
python scripts/build_flutter_site.py
# Optional exact public-pair override (must match production):
python scripts/build_flutter_site.py --config-file .env.flutter.json
python scripts/build_flutter_site.py --verify-only
python scripts/serve_flutter_site.py
```

The builder runs actual `flutter build web --release --base-href=/app/` with a
validated ignored snapshot of the public values. It performs read-only hosted
Auth/catalog checks, verifies both values in compiled JavaScript, excludes source
maps and rejects local credential files. It fingerprints current source and every
deployment output file. Failed attempts invalidate the preparation receipt.

Output is **`build/flutter-site/.vercel/output`**, Build Output API v3. Use a
separate project with Framework **Other** and no remote Flutter build. The SDK is
required only on the controlled build machine; never assume Vercel supplies it.
After approval and linking this directory to the correct static project, deploy
the already prepared output using `vercel deploy --prebuilt --prod` from
`build/flutter-site`. Do not upload populated environment files or native signing.
No environment variables are needed on this static host; its two public client
values are already compiled into the app.

Root `/` presents a neutral background and a dark rounded device containing the
real same-origin Flutter app at `/app/`. Desktop viewport is 390 × 844, scaled to
fit. Narrow screens and coarse-pointer touch browsers remove all decoration and
fill the viewport, including phone landscape. Native APK sources are unchanged.
Only a static wrapper surrounds Flutter; forms, navigation, maps and dialogs are
still Flutter. The visual implementation follows the written requirements; no
separate screenshot attachment was available in this task.

Direct `/app/` callbacks enter the shell before Flutter boots. The shell forwards
the original query/fragment to the iframe once and removes them from its own
history without logging them. Flutter then handles PKCE and cleans its URL.
Both use the same origin/storage; no token is copied into another origin or log.
Callbacks must be opened in the browser/profile where registration started.
The filesystem routes serve actual assets and both index URLs; existing Flutter
hash routing survives refresh. All static responses use `no-store` to avoid stale
unhashed Dart/bootstrap/assets; missing assets remain 404. Same-origin framing
is permitted while unrelated framing is denied.

## Exact production authentication URLs

The user explicitly approved these settings and reports saving them in the
existing Supabase project. This is user-operated evidence, not independent
administrative dashboard inspection:

- Site URL: `https://campus-guide-beryl.vercel.app`.
- Next.js Redirect URL: `https://campus-guide-beryl.vercel.app/auth/callback`.
- Flutter Web Redirect URL: `https://campus-guide-mobile.vercel.app/app/?campusguide_auth=callback`.
- Preserve already approved Android: `com.campusguide.app://auth/callback`.
- Preserve local previews and existing web callback entries, including
  `http://127.0.0.1:4300/?campusguide_auth=callback`.

Use these canonical origins for registration and instructor links. Other Vercel
aliases are not automatically approved Auth callbacks. Do not add wildcard production redirects. Stable production aliases are the
instructor links; ephemeral Preview origins need their own reviewed callbacks if
confirmation is to be tested there. Login itself needs no added redirect variable.
The Android custom scheme uses the existing PKCE implementation; it is not a
verified HTTPS Android App Link. Keep hosted email confirmation enabled.

## Private Android signing and release

Run this **yourself in a local terminal**; enter the signing password only into
the hidden prompts, never chat or a command argument:

```powershell
python scripts/create_android_signing.py
```

It refuses existing signing material, checks ignore/untracked status, creates
`.secrets/signing/campusguide-release.jks` and `android/key.properties`, and passes
the password to keytool via a child-process environment rather than command-line
arguments. Retain the same key for future updates. Securely back up the keystore
and local properties/password; never upload them. The properties file is local
plaintext signing configuration. The script is prepared, **not executed**; no
release identity or password was invented.

Then use the existing release gate, without the evaluation-signing override:

```powershell
python scripts/build_flutter_release.py
python scripts/prepare_android_download.py
```

The final build is blocked until private signing exists. Configuration, actual
APK ABIs, version, signature, minimum SDK, checksum and source stability must pass.
Installed native acceptance remains pending without an Android target; do not
change receipt flags simply to enable publication. Actual confirmed Auth/session,
callback lifecycle and personal-record acceptance must be recorded honestly.

After observed native/Auth acceptance and updating the ignored receipt with that
evidence, `python scripts/prepare_github_release.py` prepares the versioned APK,
SHA-256 file and honest notes under `tmp/release/github/`. This **does not publish**.
Request approval for the exact tag, commit, APK and checksum before upload. For
current app version `1.1.1+3`, the proposed tag is `v1.1.1-3` and filename is
`CampusGuide-1.1.1-3.apk`; neither exists as a verified public artifact here.

After approved publication, `python scripts/prepare_github_release.py
--verify-published` checks the public final release/tag, downloads the actual
asset, matches all bytes/checksum and prepares public website metadata locally.
Review/commit/deploy that real metadata separately. The Next.js download API then
redirects to that exact versioned GitHub asset; Vercel never needs a local APK.
Invalid, unaccepted or absent metadata keeps the production button unavailable.
No placeholder URL enables a download. APKs are Android-only; iPhone users can use
either independently deployed browser application.

## Observed local checks and limits

- Flutter release web compilation and read-only hosted Auth/catalog: PASS.
- Real compiled Flutter in the frame: PASS at 1440 × 1000, 768 × 1024,
  390 × 844 and 844 × 390; touch landscape also removes decoration. Signup redirect,
  PKCE callback, URL cleanup, Home, restart, default/Clear Route and expired-link
  checks use **synthetic HTTP**, not actual hosted account acceptance. No hosted writes.
- Next.js lint, production build and typecheck: PASS. Initial redundant narrowed
  condition failed TypeScript and was corrected before the successful build.
- Web unit/database/security suite: **28 PASS**. Real isolated PostgreSQL is not
  hosted JWT/ownership evidence.
- Production browser selection: **9 PASS** across three sizes; real hosted public
  reads, signed-out guards, invalid callback, loaded static preview and unavailable
  APK response. No Auth/private writes. Screenshots visually inspected locally.
- Python configuration/packaging/acceptance regressions: PASS. Release preparation
  correctly refuses the existing debug-signed/unaccepted evaluation receipt.
- Candidate source secret scan: PASS, no findings. No secrets, keystores, APKs,
  private records or populated environment files are staged.

Actual email confirmation/login/personal CRUD across deployed origins,
production-signed APK installation and download acceptance remain
**NOT VERIFIED**. Public frontends and public/signed-out acceptance now PASS.
The current module report remains **4/7 achieved**; procedures
facts/correction and confirmed-account Auth/private records are not fixed by
hosting. No database/RLS/content changes are part of this phase.

### Approved deployment execution checkpoint

The user approved source push and both deployments. The four commits through
`8a8a0d0` were normally pushed and the remote ref matched. Both exact projects
were then created: Next.js uses root `next-app`, Node 24.x, the two public values
for Production/Preview and shared-source access; Flutter uses independent prebuilt
static output. No Supabase settings or APK release was changed.

Flutter deployment is READY at `https://campus-guide-mobile.vercel.app`; a fresh
public browser session passed the framed/synthetic callback suite, including
touch landscape. Actual hosted Auth is still not verified. Next.js's first cloud
build failed before compilation because a bare ignore pattern also removed its
tracked lockfile. The correction anchors `/package-lock.json` to the unused root
file, preserves `next-app/package-lock.json`, and excludes native build caches,
SDK sources and academic documents from Next.js deployment inputs. The actual
Vercel dry-run lists 200 upload entries with no credential/privacy findings.
Corrective `4aedd44` was separately approved/pushed. Git integration built it
successfully; deployment `dpl_GX6bUAJ3EMY7JReb7xB7WpBCKBQT` is READY and serves
`https://campus-guide-beryl.vercel.app`. All nine browser checks pass at that
primary public origin with local servers stopped. A mobile lazy-image check
initially raced loading; polling image readiness corrected the test, not the app.
The original broad Node engine range selected Node 26 despite project Node 24.
Local commit `254fd0c` pins the tested Node 24 in package/lock metadata; `npm ci
--dry-run` passes without dependency changes. Publication of this runtime pin and
test commit `dbb015f` remains pending approval; the current live build uses Node 26.

### Actual hosted authentication and email delivery

The deployed Flutter Login form reached real Supabase and received HTTP 400
`email_not_confirmed` for the existing dedicated account. The user then approved
one controlled Register attempt using that same account. Actual deployed Flutter
received HTTP 200, requested the exact Flutter production redirect and displayed
the confirmation notice. Only one signup request was sent; no new dedicated
account was authorized and no private records were written. An accepted request
is not proof of delivery or confirmation.

The user reports the correct inbox/Spam contains no email and Custom SMTP is
disabled. No further email was sent. Production delivery is a blocker; the exact
missing-message disposition has not been established from Auth/provider logs.
Supabase's default SMTP restricts recipients and is not intended for public
student registration. Email confirmation remains enabled, with no Auth bypass.

Brevo Free is recommended for its current 300/day allowance and SMTP support.
The user confirms control/authorization of a sender domain. Provider setup is
guided separately; account/sender/domain verification and explicit hosted SMTP
approval are still pending. SMTP credentials belong only in Supabase's hosted
settings, never Vercel variables, Flutter defines, source or chat. After verified
sender setup, request approval for the exact SMTP host/port/sender change, then
one controlled confirmation test. Never resend automatically or manually confirm
a user through an admin bypass.

Sources checked December 7: [Supabase SMTP restrictions](https://supabase.com/docs/guides/auth/auth-smtp),
[Brevo plans](https://help.brevo.com/hc/en-us/articles/208589409-About-Brevo-s-pricing-plans),
[sender-domain authentication](https://help.brevo.com/hc/en-us/articles/12163873383186-Authenticate-your-domain-with-Brevo-Brevo-code-DKIM-DMARC).

References: [Vercel prebuilt deployment](https://vercel.com/docs/cli/deploy),
[Build Output API](https://vercel.com/docs/build-output-api/configuration),
[Flutter web deployment](https://docs.flutter.dev/deployment/web).
