# AI-assisted development evidence

Status: PARTIALLY IMPLEMENTED. No prompt records predating this conversation were found. Two actual user requests are now preserved: the audit attachment in `ai-prompts/2026-12-04-audit-request.txt` and the Git/version-control request in `ai-prompts/2026-12-04-git-version-control-request.txt`. Each request counts once; broad multi-phase wording does not create additional records.

## Record 1: audit and implementation request

- **Actual prompt**: See the verbatim text file linked above, beginning "Act as a senior full-stack developer, software quality assurance engineer, database engineer, and technical reviewer."
- **Date/tool**: December 4, 2026; OpenAI Codex, this workspace session.
- **Purpose**: Inspect the existing Flutter project and PDFs, assess compliance, add the approved web/shared backend layers, fix verified defects, test and document actual results.
- **User clarification**: The user confirmed the app originated in Flutter, asked to reuse any existing integration found, and approved local Next.js/Supabase implementation. No production database execution, push or deployment was approved.
- **Evaluation**: Agent assessment: partially correct initial implementation, refined after tests. Initial tests found a remaining campus-toolbar overflow, a stale splash timer, missing ID token support, incorrect test assumptions about the valid word "account", and a missing web favicon. Tests and fixes are documented in the audit. The student team still needs to review the resulting code and explain it independently.
- **Modifications before finalizing**: Preserve the catalog and assets; add explicit preview/setup states; enforce database owner policies and composite relationships; serialize device favorite writes; confirm note cascades; clear personal UI on account changes; weight title relevance; fix actual layout and lifecycle failures; separate local PostgreSQL evidence from unverified hosted Supabase results.
- **Outputs/evidence**: Source files, tests, `IMPLEMENTATION_PLAN.md`, `FINAL_PROJECT_AUDIT.md`. No AI screenshots or prior conversations have been invented.

## Record 2: Git and GitHub version-control setup

- **Actual prompt**: `ai-prompts/2026-12-04-git-version-control-request.txt`, with the actual authorization/security follow-up in `ai-prompts/2026-12-04-git-baseline-approval.txt`. The approval continues this same record; it is not counted as another lifecycle prompt.
- **Date/tool**: December 4, 2026; OpenAI Codex, this workspace session.
- **Purpose**: Recover real project history when available; prepare safe version-control exclusions/review, an honest authorized baseline, shared agent instructions and the remaining completion roadmap without repeating application scaffolding.
- **Results**: No original project history recovered in the inspected scope (536 common-location directories; three inaccessible). After explicit user approval, `git init -b main` and baseline commit `1e3e897e87fc3563e789428a34cb01073bd1c62b` succeeded. It tracks 238 reviewed files. Configured author/committer identities are valid; no identity/date overrides were used. No credentials were printed. Forty actual Git inclusion/exclusion checks, four credential-gate regressions, candidate/staged scans and staged whitespace checks passed after correcting one final blank line in `.gitignore`. Hash comparisons confirmed 211 original application/reference files unchanged, including the signed proposal retained locally and excluded from the index. Map/logo bytes in the index match the originals. No remote, push, hosted database change or deployment occurred. A subsequent documentation-only commit records these actual results; it is not reconstructed development history.
- **Evaluation**: Agent assessment: PASS for the authorized local repository/baseline phase, with explicit privacy exclusions and actual Git evidence. GitHub publication remains NOT VERIFIED. Historical local application tests remain historical; no new hosted/native result is claimed. Student review is still required.
- **Modifications/refinements**: Keep all existing app/data/assets and original history evidence; distinguish Flutter SDK revision metadata from application commits; perform a bounded recovery search rather than claim a whole-disk/cloud search; add exact candidate/index scanning instead of scanning only app subdirectories; exclude the signed academic proposal from Git without deleting it in response to the user's approval conditions; preserve the prohibition on hosted Supabase setup after this phase without new approval.
- **Outputs/evidence**: `AGENTS.md`, `.gitignore`, `docs/COMPLETION_ROADMAP.md`, `docs/VERSION_CONTROL_REVIEW.md`, credential-gate scripts and the actual Git results recorded at completion. No invented commit history, deployment evidence or AI records.

## Remaining documentation

Retrieve at least four additional **actual** prompts from the team's real development conversations. The six-record set must include initial scaffolding, frontend implementation, backend/database work, and debugging/refactoring, spanning the project lifecycle. Evidence of **ChatGPT plus at least one of Codex or Claude Code** is required by Section III; these Codex requests alone do not establish ChatGPT use or the full phase coverage.

Use this blank template for each genuine record. Leave unknown fields incomplete instead of inventing them.

```text
Record number:
Actual date and AI tool:
Actual prompt (verbatim, or link to authentic export):
Purpose and project phase:
Response/output reference:
Team evaluation (correct / partially correct / incorrect, with reasons):
Modifications made before implementation:
Changed files and actual validation:
```
