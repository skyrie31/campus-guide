# CampusGuide Git/version-control phase

Date: December 4, 2026 (Asia/Manila). Scope: local recovery investigation, repository hygiene, honest baseline preparation, project instructions and completion planning. Hosted Supabase setup is explicitly outside this phase and awaits a later approval.

**Subsequent GitHub-phase checkpoint:** The local-setup evidence below is historical. The user supplied `https://github.com/skyrie31/campus-guide`; read-only Git/API checks verified a public repository with the expected owner and no remote commits/refs. It is now configured as local `origin`. Existing authentication matches the intended account and has push permission. Both original commits passed the history-wide review. Actual publication, documentation committing and upstream tracking await the requested explicit push approval. See `GITHUB_PUBLICATION_REVIEW.md` for the current phase; no hosted Supabase or Vercel work is authorized.

**Later approved publication result:** The user granted that approval. Commit `cfea11b49c8fd1ffc47d120526a9ded979ae2f20` and both original commits were published without force, and upstream is `origin/main`. Public Git/API checks verified exact history/tree and source-file contents at the initial publication. A genuine results-documentation commit records the observed receipt and is published under the same authorization. The local-setup statements below remain historical; current GitHub evidence is in `GITHUB_PUBLICATION_REVIEW.md`. Supabase/Vercel remain outside the approved scope.

## History and repository findings

**Original finding:** this workspace was not a Git repository. No original `.git` directory/pointer, bare project repository, nested repository or ancestor repository was found. No Git directory/work-tree/index override was set in the inspected process environment. **Approved follow-up:** `git init -b main` succeeded, followed by the honest current-state baseline `1e3e897e87fc3563e789428a34cb01073bd1c62b` with 238 tracked files. Its author/committer timestamp is December 4, 2026, 19:38:25 +08:00, using the configured identity with no date/identity overrides. No remote work is authorized.

A bounded, read-only search inspected 536 directories to depth four in Desktop, Documents, Downloads and their usual OneDrive counterparts. It found one additional CampusGuide logo image and no matching original checkout/history. Three directories were inaccessible. The search was not exhaustive and did not inspect a signed-in GitHub account, unknown external disks/cloud backups or arbitrarily named repositories. The user may still supply an original checkout/bundle/repository URL.

The `.metadata` revision is the Flutter SDK revision, not an application commit. IDE metadata supplied no original project VCS mapping. Existing repository-like URLs in platform templates refer to tooling/upstream sources, not proof of a CampusGuide remote. Git author name/email are already configured; the values were not exposed. GitHub CLI was not found in PATH. No remote or GitHub authentication has been configured or claimed.

## Review and security preparation

All unignored candidates are enumerated before staging, read in full as bytes and checked by the credential gate. Text/configuration/scripts are inspected for credential literals and unsafe local material; binaries are classified as original/reference images, icons, screenshots or the unsigned guidelines PDF. Both local reference PDFs and the high-risk Auth/environment/database/build scripts were reviewed; the signed proposal is now excluded from Git under the user's approval conditions and preserved unchanged locally. The candidate manifest in `verification/git-candidates.json` records paths, byte sizes, types and SHA-256; its own entry cannot contain a self-referential digest.

Root and platform `.gitignore` files were reviewed. Added coverage for nested build/coverage output, dependency caches, local credentials and signing material, Supabase CLI temporary state, release APK/AAB/IPA files and local agent settings. Existing Flutter rules already exclude Android SDK paths, Gradle state, Apple generated configuration/Pods/ephemeral files and editor state. `AGENTS.md`, source, tests, lockfiles, migrations, seed, original campus assets, unsigned guidelines and curated documentation evidence remain included. Private student-record folders, signed-document folders and the specific signed project proposal are excluded. Portable generated Flutter plugin registration files and Next type declarations are deliberately retained as support source; dependency/build trees are excluded.

`.gitattributes` sets predictable text endings and explicitly preserves image/PDF bytes. No original asset or reference PDF was edited. Existing application features were not rebuilt or rescaffolded in this phase.

`scripts/check_source_secrets.py` now supports:

- `--files-from <reviewed-list>` before initialization.
- `--git-candidates` for tracked plus unignored files after initialization.
- `--staged` for actual index blobs, so a different working-tree value cannot hide what will be committed.

Checks include private keys, Supabase secret/JWT tokens, GitHub/AWS token patterns, credential-bearing URLs, literal password/secret assignments, credential/signing filenames and nonempty environment examples. Output includes paths/check labels only. Four standard-library regression tests cover the gate, with synthetic credentials assembled only in memory. These limited checks are not a guarantee that every secret format or compressed PDF payload is detectable.

Both environment examples contain empty public configuration only. No populated project environment file was found. Existing actual screenshots/JSON evidence from the previous phase is retained and labeled historical; this phase does not invent new application, native or hosted test results.

## Commit plan and approval gate

The user explicitly approved local initialization and an honest **current implementation baseline**. Commit `1e3e897e87fc3563e789428a34cb01073bd1c62b` is that baseline, with subject `chore: establish current CampusGuide implementation baseline`. It contains the already developed application plus reviewed repository hygiene, instructions, roadmap and evidence prepared in this phase. It does not establish earlier development dates or collaboration.

After observing the baseline hash/result, a separate documentation-only change records it in README, this review, roadmap, AI record and the audit checkpoint, with refreshed evidence. Its subject is `docs: record Git baseline verification and remote setup guidance`; find its actual hash with `git log --oneline -2`. This is genuine follow-up verification/documentation work in the same phase, not fabricated historical feature activity. A commit cannot embed its own final hash in its contents.

If a genuinely independent completed follow-up is committed separately, its message and timestamp will describe the actual work done in this phase. Do not divide existing application features into fictional earlier development commits. Future completed features, configuration changes, tests and fixes require specific local commits under `AGENTS.md`.

Initialization and the local baseline are now explicitly approved. There is no authorization to push, create a hosted repository, deploy or change hosted Supabase.

## Files changed in this phase

- `.gitignore`: additional local/credential/cache/build exclusions.
- `.gitattributes`: text/binary handling.
- `AGENTS.md`: official scope, development/security/testing standards and required future commit workflow.
- `scripts/check_source_secrets.py`, `scripts/test_source_secrets.py`: candidate/index credential checks and meaningful gate regressions.
- `docs/COMPLETION_ROADMAP.md`: nine remaining phases, evidence gates and hosted-Supabase stop point.
- `docs/AI_ASSISTED_DEVELOPMENT.md` and `docs/ai-prompts/2026-12-04-git-version-control-request.txt`: actual second prompt, purpose, tool, results, evaluation and modifications.
- `docs/VERSION_CONTROL_REVIEW.md` and `docs/verification/git-candidates.json`: local findings and file-review evidence.

## Checks actually performed so far

| Check | Result |
| --- | --- |
| Local/ancestor/nested Git discovery | No original project history found in inspected scope |
| Bounded external matching-folder recovery search | 536 directories; no original checkout; three inaccessible directories |
| `python scripts/test_source_secrets.py` | PASS: four tests |
| Pre-initialization candidate credential scan | PASS: zero matching credential patterns or populated examples in the reviewed candidate set |
| Ignore rules against real Git | PASS for checked proposal/private/environment/signing/dependency/build paths using `git check-ignore` |
| Actual baseline index scan | PASS: 238 actual staged blobs, zero matching credential/private-path patterns |
| Staged path inventory and whitespace | PASS: exact reviewed 238-file path set; whitespace check clean after removing one extra final blank line in `.gitignore` |
| Preservation | PASS: 211 application/reference file hashes unchanged; signed proposal intact locally and absent from index; staged map/logo byte-identical |
| Baseline commit | PASS: `1e3e897e87fc3563e789428a34cb01073bd1c62b`, current timestamps and verified configured author; clean `main` immediately after commit |
| GitHub remote, push and collaboration | NOT VERIFIED; no push authorized |
| Application test/build reruns | Not performed for this repository/documentation phase; earlier audit results retained separately |

## Exact manual actions

1. Local initialization and baseline are complete; no author details are missing. Review the actual commit report and keep the signed proposal/private records locally.
2. For GitHub publication later, provide the exact owner/repository URL and visibility, and explicitly approve the remote write/push. Existing remote history must be inspected first. Authenticate locally if required; do not paste a PAT/password here.
3. Separately approve the hosted Supabase phase when ready. This Git phase will stop without starting it.

## Completion checkpoint

Local Git initialization and the reviewed baseline are PASS. Local application implementation remains PARTIALLY IMPLEMENTED overall, as in the application audit. GitHub publication, hosted Auth/RLS/UI CRUD, native testing and deployment remain NOT VERIFIED. Two authentic AI prompt records, including the real approval follow-up, are documented; at least four additional genuine lifecycle records and required tool/phase coverage remain outstanding. Stop here until the user separately authorizes a remote push, hosted Supabase setup or deployment.

## Connecting GitHub later (instructions only)

Supply and verify the exact owner/repository URL and visibility. If it is an existing repository, inspect its actual history before integrating. If creating an empty one, leave automatic README/.gitignore/license initialization off to avoid unrelated root history. Authenticate locally; never embed a token/password in a URL or paste it into documentation.

After the destination is confirmed:

```powershell
git remote add origin https://github.com/OWNER/REPOSITORY.git
git remote -v
```

These placeholder commands were not executed. If `origin` already exists, inspect it rather than replace it automatically. Inspect/fetch any remote history before integration; obtain approval for any push. No push, hosted Supabase configuration or Vercel action is authorized by the local-baseline approval.
