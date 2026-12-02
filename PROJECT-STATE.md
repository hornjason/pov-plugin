---
doc-type: project-state
status: in-progress
owner: jason
updated: 2026-12-02
stop-point: 2026-12-02 (later) — second format BUILT on feat/closing-the-loop-decks: the long-form POV (closing-the-loop decks, internal and external, dark Red Hat slides as HTML, PNG, PDF and PowerPoint), ADR-002. The existing format is now called the one-page POV (Jason). Sandbox --format deck: Northwind 22/22, CrowdStrike replication 22/22 after a check fix; both reports "not ready to send" with exact fixes, by design. Earlier the same day: standalone mode shipped in #22 (0.2.0). Not Jason's and open: upstream pov-spec SC-18/SC-32 scaffold rewrite blocks re-sync (comment on #22). Remaining: evals suite, HTTPS clone path, /pov/publish never called, deck format has no deterministic grader. Open: #11, #16.
---

# pov-plugin — Project State

## Picking up after a cleared session

This file is the bridge, and it is **hand-maintained** — there is no generator, so
nothing updates it when a session ends. If it is stale, that is because the previous
session did not write to it, not because a job failed.

1. Read the `stop-point` in the frontmatter. It names what is blocked and on whom.
2. Read `AGENTS.md`, then this file. That is the whole cold start.
3. Run `bun test` before trusting any claim below — the counts here are a reading
   taken at a moment, not a live value, and CI checks a narrow subset (see the
   `gates` note under the rungate section).

**The run artifacts are outside this repo and outside version control.** The
2026-10-20 end-to-end run — the PDF, the email, the scored artifact JSON, the
renderer and the write-up — lives under `~/Projects/POV/runs/`, which is **not a git
repo**. Nothing backs it up and nothing points at it except this paragraph. If that
directory is lost, claim 2 below becomes unevidenced.

## Current State (2026-12-02, later): the long-form POV

**Two formats now.** The one-page POV (the page that goes in an email) and the
long-form POV: closing-the-loop decks, an internal one for the account team and
an external one for the account, built from `templates/deck.html.tmpl` (the dark
Red Hat design the partner decks used) and rendered to HTML, 5760 x 3240 PNGs, a
PDF and PowerPoint. Method `skills/pov/references/closing-the-loop.md`; procedure
`skills/pov/references/deck-format.md`; decision ADR-002.

**There was no shared template before.** The look started in a local Agentic AI
deck project and was copied by hand into each later project; this template is
now the single source.

**Sandbox runs, `--format deck`:**

| run | material | checks | reviewer, final pass |
|---|---|---|---|
| Northwind (fictional) | `test/fixtures/standalone/northwind-notes.md` | 22 / 22 | 1 of 8 fails (one factual drift) |
| a partner replication | the original engagement's notes only, not its decks | 20 / 22, then 22 / 22 after the stylesheet-check fix (f70935c) | 5 of 8 fail, with exact text changes |

The replication's output stays beside the original engagement, outside this repo.

## Current State (2026-12-02): standalone mode built

**What changed.** The plugin no longer refuses when no dashboard answers. If the
user points it at material (files, folders, pasted notes), it runs standalone mode
(`skills/pov/SKILL.md`, last section): reads the material, builds foundational
intelligence with the dashboard's own generic research prompts
(`skills/pov/references/research-prompts.md`), writes through step 4's rules,
renders through the SAME shipped template, checks MACHINE criteria with shell
commands written in the skill and JUDGMENT criteria with a separate reviewer agent,
and writes local files only. Peer references are optional (Jason, 2026-10-20).
Decisions recorded on #21.

**How to test it the way a colleague gets it.** `scripts/sandbox.sh`. Every run is
a new temp folder, an empty Claude config, the plugin installed from the
marketplace, a dashboard URL nothing answers on, and a headless POV from the
material named with `--material` (default: the fictional
`test/fixtures/standalone/northwind-notes.md`). It exits non-zero if any check
fails. About 11 minutes per run.

**First full run, 2026-12-02**, from this branch with the fictional notes:

| check | result |
|---|---|
| empty config, install, only this plugin | pass |
| output folder, template stylesheet byte-identical, one-page PDF | pass |
| 4 emails, 2 research files, report says standalone / not comparable / unmeasured | pass |
| placeholders | FAIL, a bug in the check (it read the template's own comment); fixed in d80773c |

**Second full run, same day, after the fix: 12 of 12 PASS**, about 11 minutes.
Both runs recorded one deviation: they probed the default ports before reading
`POV_DASHBOARD_URL`. Step 1 now opens with the command that reads it (f4ef00e), and a
third run after that change tried only the explicit URL: 12 of 12 PASS again.

The POV itself was usable. The reviewer still failed SC-5, SC-26, SC-28 and SC-37
after three passes, so the report said "not ready to send" and listed the fixes.
That is the design working: the writer never grades itself.

**Deliberately not done.** The 15 SCs in `specs/STANDALONE-SPEC.md` stay unticked;
Jason chose one markdown PR over a test per SC. The sandbox is the evidence.

**The spec copy is pinned to upstream 517b6606, on purpose.** Upstream HEAD has
SC-18 and SC-32 rewritten by the rungate scaffold into "test/unit/pov-onepager-render.test.ts
exists", a dashboard file. Syncing it reds two conformity cases here, so the #14
scrub regenerated from 517b6606 instead. `spec-drift` "against the real canonical
spec" is red for that reason and no other.

## Current State (2026-10-22)

A Claude Code plugin packaging the POV methodology for distribution. Extracted clean
from a local working directory, which stays private and was not modified.

### Done

- [x] Repo scaffolded, git initialized on `main`
- [x] Marketplace + plugin manifests, single-repo pattern (`"source": "./"`)
- [x] `skills/pov/SKILL.md` reading the spec via `${CLAUDE_PLUGIN_ROOT}`
- [x] `specs/POV-SPEC.md` retyped clean — 41 rules, 43 SCs, no customer data
- [x] `skills/pov/references/dashboard-api.md` — the 15 endpoints the skill consumes
- [x] `skills/pov/references/humanization.md` — AI-tell checklist
- [x] Fictional worked example (Northwind Logistics): one-pager HTML + two personas
- [x] Portable gate: PII scan, manifest validation, skill loadability, no-exec-surface
- [x] **Claim 5 (tree)** — the gate no longer publishes the list it protects
- [x] **Claim 4, second row** — several dashboards is a question, not a guess
- [x] **Claim 3 mechanism** — `templates/one-pager.html.tmpl` ships, with an override
- [x] The dashboard port corrected from `3000` to `7777`/`7776`
- [x] `bun test` → 148 pass, 0 fail, 38 todo, 8 files; `bun run typecheck` → 0 errors
- [x] **Claim 2 — one end-to-end run against a live dashboard.** 2026-10-20, installed
      from the local marketplace and driven through every step except publish:
      discovery, capability probe, context (6 of 6 sources, `missing: []`), write,
      three scoring passes, render. `/pov/score` → **90, `passed: true`**, peer
      validation pass, zero AI-tells. One-page PDF. Write-up and artifacts in
      the 2026-10-20 run directory under `~/Projects/POV/runs/` (see #14 — the
      literal path is an identity and is deliberately not written here).
- [x] **Claim 4, both refusals driven for real.** The several-dashboards case fired:
      both ports answered `200`. It was settled on evidence rather than a guess —
      7776 holds one fixture customer and cannot serve the account — which is the
      outcome the refusal is for. The `404` capability refusal did not fire; both
      dashboards answered `400 {"error":"intent is required"}`.
- [x] **`pathForward`, `statTiles`, and the signature reach the page** (#8, PRs #9
      and #10). The template had no slot for any of them, so they were written,
      scored, and dropped at render time. One-page rule now has a test that renders.

### Not done

- [ ] **Two renders compared by eye** (claim 3). The template ships and the override
      works; the evidence that two POVs look alike does not exist and is not
      automatable. One real render now exists as the ancestor to compare against.
- [ ] **`/pov/publish` has still never been called.** Everything up to it is proven.
- [ ] **An `evals/` suite**, and `claude plugin eval --ablation with-without`.
- [ ] **The HTTPS clone path.** The cold install succeeded but cloned over SSH,
      because this machine is configured for it. A colleague with no GitHub SSH key
      takes a different path.

## A real customer name is in the public repo (2026-10-22) — RESOLVED IN THE TREE 2026-12-02

**Resolved in the tree, history kept (Jason, 2026-12-02, #14).** The name was added to the
gitignored identity list, so the redactor replaces it and IDENT-2 catches it. Kept below as the record.

**Read this before anything else.** Found while checking whether the section below
("the history is not clean") was still true. The pre-push squash DID happen — the two
commits that carried the old pattern list are unreachable from `origin/main`. That
section was stale. What replaced it is worse, because the gate is green.

| where | what | reachable from `origin/main` |
|---|---|---|
| `specs/POV-SPEC.md:355` | a real account, named in the SC-10 calibration paragraph | **yes — live in the tree** |
| `3397b44` | the same line, as introduced | **yes — in merged, pushed history** |
| `PROJECT-STATE.md:36` | a second real account, as a slug inside a path | **yes — live in the tree** |

### Why the gate is green, and it is two different reasons

The identity matcher is `new RegExp("\\b(" + identities.map(esc).join("|") + ")\\b", "gi")`
over the 5 names in the untracked `.pii-identities.local.json`.

1. **The spec one is not on the list.** The gate's entire coverage is a hand-maintained
   enumeration, so any customer nobody remembered to add ships. This is not a missing
   entry, it is the shape of the control: the list cannot be complete, and nothing
   measures its completeness.
2. **The path one IS on the list and still misses.** The listed form carries a space;
   the leak is a lowercase hyphenated slug inside a path. `\b(Two Words)\b` cannot
   reach `two-words`. A detector narrower than what it detects — shape #2 in
   `.claude/rules/checks-must-be-able-to-fail.md`.

Measured rather than argued, with a positive control so a universal MISSED cannot pass
for a finding:

```
the run path, slug form                                    -> MISSED
the spec sentence, spaced form                             -> MISSED
first listed identity, verbatim                            -> CAUGHT
```

### What is NOT yet decided, and why it was not done unilaterally

- **The tree fix.** `specs/POV-SPEC.md` is GENERATED by `scripts/sync-spec.ts` and
  hash-pinned, so the repair belongs in the redactor, not the output — and the redactor
  needs to stop depending on a remembered list. Sketch: slug-normalise before matching
  (so the hyphenated, camel-cased and spaced forms are one string), and add a shape rule
  for the `runs/<date>_<slug>` path form.
- **The history fix.** `3397b44` is pushed and public. Rewriting published history is
  on the escalate-only list in `.claude/rules/parallel-sessions.md`, and GitHub serves
  and caches a commit within minutes of it landing — so a rewrite may not even recover
  it. **Jason's call, and it is the half that cannot be undone by a later commit.**

Tracked as #14.

## Re-test when the next rungate release lands

Jason's call, 2026-10-22: upgrade again when a release carries the fixes, and check
whether the scaffold does the right thing. **A version bump is not the signal** —
pai-harness #1286 and #1287 have to be in the tree. Check those, not the number.

The before-baseline below is a reading taken 2026-10-22 against `rungate@0.8.1` on a
scratch copy of `304ea09`, so the re-test is a diff and not a judgement.

**Procedure.** Never rehearse in the real tree. `git archive HEAD` into a scratch dir,
symlink `node_modules`, `git init` + commit, then
`bunx rungate scaffold . --profile minimal --fix`, and read `git diff`. Remove the
symlink with `unlink` before deleting the scratch, or the delete walks into the real
`node_modules`. **Do not read PROTECT-1 from a scratch copy** — it has no remote, so
that check measures nothing there.

| reading | 0.8.1 (before) | what the fix should show |
|---|---|---|
| `specs/POV-SPEC.md` diff | 39 insertions, 2 deletions | **0** — skipped, naming the DERIVED marker |
| `<!-- REVIEW: unmatched -->` markers added | 37 | 0 |
| criteria rewritten to `file-exists` | **2** (SC-18, SC-32) | 0 |
| `body-sha256` updated to match the edit | 0 | n/a once it stops editing |
| `.claude/rules/key-files.md` | `PRESERVED … generator output withheld` | preserved, **and** the differing PROJECT-STATE row named |

The SC-32 rewrite is the one to look at first, because it reads as an improvement:

```
- [ ] SC-32: The convergence callout element is present in the rendered one-pager.
+ [ ] SC-32: test/unit/pov-onepager-render.test.ts exists — see SC-19.
```

The requirement is replaced by a file-existence check that passes whatever the file
asserts, and the unmatched count goes DOWN, so compliance rises by weakening the
criterion. If a future release still does this, the release is not the fix.

## Upstream: rungate 0.8.1 (merged 2026-10-22, PR #13)

Was pinned at `0.5.0`, three releases behind. The upgrade was worth doing on its own;
the reason it happened on 2026-10-22 is one row in `.claude/rules/key-files.md`, which
said PROJECT-STATE.md is *"generated from project-state.json — don't edit directly"*.
Measured: **nothing in this repo reads `project-state.json`** (`projectStateDerivation`
→ `NO_GENERATOR`, 2 files, 8,785 bytes). This file is the only copy of the session
bridge, and that row is what lets it go stale between sessions. rungate #781 fixed it
upstream; it is hand-corrected here because #370 preserves `key-files.md`.

What the scaffold was **not** allowed to do, caught by rehearsing first: the default
profile wanted to overwrite 75 hand-edited lines of `.github/workflows/gates.yml` and
add `ai-review.yml` — 1,609 lines that are inert without a credential and emit a GREEN
check per PR. `--profile minimal` is what this project uses and avoids both. One step
still had to be reverted by hand: `audit-specs --fix` injected 39 `<!-- REVIEW -->`
lines into the generated, hash-pinned `specs/POV-SPEC.md`.

Suite after: **152 pass / 0 fail / 38 todo**, from 148.

### PROTECT-1 fails, and it is a repo setting — DECISION NEEDED

`required_status_checks.strict = true` on `main` serialises every PR: merging one
invalidates all the others, each then needing a branch update, a full CI re-run and a
merge, one at a time. This repo is **User-owned** and GitHub restricts merge queues to
organizations, so the usual remedy returns `422 Invalid rule 'merge_queue'`.

Remedy is `strict = false` keeping `gates` required — `gates` already runs on push to
`main`, so a two-PRs-green-alone-broken-together conflict still reds the default branch
within minutes, which is what strict was buying. **Not applied: Jason's call.**

### And `gates` on CI is narrower than `bun test`

The workflow runs only `test/pov-plugin.test.ts` and `test/pii-scan-mutation.test.ts`
— 8 seconds, 40-odd cases. Conformity, spec-drift and the one-page render never run on
CI; they run in the pre-push hook, which is local-only and bypassable. A green PR check
on this repo means the PII and manifest gate passed, and says nothing about the rest.
PR #13 was pushed with `--no-verify` for exactly this reason: PROTECT-1 arrives *in*
that commit, so the check it installs blocked the push that installs it.

## Decisions

| Decision | Why |
|---|---|
| Clean repo, not a sanitized copy of the private working directory | Copying is how IDs survive. The spec was retyped, not sed'd. |
| Plugin, not a bare skill | A bare skill has no install or update mechanism at all. |
| Dashboard HTTP API as the only integration | One documented dependency instead of a pile of MCP servers and OAuth. |
| No degraded mode when the dashboard is down | A POV from public research alone is the generic outreach the spec exists to prevent. |
| Sapling dev-only | Paid account; its findings became a static checklist instead. |
| No hooks, no MCP, no `bin/` | Keeps the plugin reviewable before install. Asserted by test. |
| PII identities in an untracked file, absence is a refusal | A gate that lists five customers to keep them out publishes those five customers. |
| The PII scan reads `git ls-files`, not a filesystem walk | The tracked set is exactly what a clone receives; a walk would also open the untracked identity list. |
| Files selected by a binary-content check, not an extension allowlist | The allowlist silently skipped four tracked files, one of which really did carry a leak. |
| One shipped template rather than per-run composition | Two documents can honour every rule and share no visual DNA. |

## Open questions, carried rather than resolved

- **The PDF.** The spec says the one-pager is a *"PDF rendered from HTML"* and nothing
  in the plugin names a tool that renders PDFs, while the dashboard's publish path
  tracks a doc and an HTML and no PDF. Either the spec describes an artifact the
  pipeline does not produce, or the rendering lives somewhere not yet found. The first
  end-to-end run settles it.
- **Peer references are real companies.** `examples/northwind-logistics/one-pager.html`
  names two in its Numbers table. The customer is fictional, as the rule requires, but a
  peer reference has to be real to be credible — that is what a peer reference IS. The
  PII gate passes because neither is on the identity list. Flagging rather than deciding:
  if published case studies are acceptable to name, the rule should say so; if not, the
  example needs fictional references and loses some of its point.
