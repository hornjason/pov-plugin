---
doc-type: reference
status: active
owner: jason
updated: 2026-10-15
---

# POV Plugin

A Claude Code plugin that generates unsolicited customer POVs — a one-page visual
document plus the outreach email that carries it — from account intelligence held in a
locally running dashboard.

Built on 40 research-backed design rules drawn from RAIN Group, Corporate Visions,
Gartner, Forrester, Challenger, and 2025-2026 cold outreach benchmarking. The rules and
their success criteria live in [`specs/POV-SPEC.md`](specs/POV-SPEC.md).

## Install

```bash
claude plugin marketplace add hornjason/pov-plugin
claude plugin install pov@pov-marketplace
```

Or in a session: `/plugin install pov --marketplace hornjason/pov-plugin`

**Updates are not automatic.** Marketplaces outside Anthropic's own have auto-update off
by default. To pull a new version:

```bash
claude plugin update pov@pov-marketplace
```

To turn auto-update on instead: `/plugin` → Marketplaces → select `pov-marketplace` →
Enable auto-update.

## Use

```
run a POV for Northwind Logistics
```

The skill reads the spec, pulls intelligence from your dashboard, builds a convergence
thesis, writes the one-pager and per-persona emails, has the dashboard grade them, and
publishes back to the customer's folder.

### Without a dashboard

Point it at what you know about the account:

```
run a POV for Northwind Logistics using ~/accounts/northwind/ and this call summary
```

With no dashboard reachable, the skill switches to **standalone mode**. It reads your
material (files, folders, pasted notes), builds foundational intelligence with web
search using the same generic research prompts the dashboard uses
(`skills/pov/references/research-prompts.md`), and layers your material on top; where
the two disagree, your material wins. It writes the POV through the same shipped
template, renders a one-page PDF, and checks the result: shell commands for the
arithmetic criteria and a separate reviewer agent for the judgment ones. Everything
lands in `pov-out/<customer>/` on your machine. Nothing is published.

Two limits, said up front:

- **Your material is required.** Public research alone is a refusal, because a POV built
  only from public research is the generic outreach the spec exists to prevent.
- **A standalone score is not comparable to a dashboard score.** The dashboard's gate is
  deterministic code; standalone checks are shell arithmetic plus a model reviewer.
  Criteria with no standalone instrument are reported as unmeasured, never as passes.

### Long-form POV: closing-the-loop decks

The default output is the **one-page POV**, the page you attach to an email. For a
meeting, or a partner or multi-party argument, ask for the **long-form POV**:

```
build a long-form POV for Acme Corp using ~/accounts/acme/
```

It writes a claims ledger and a narrative first, then two decks on one spine, an
**internal** one for the account team and an **external** one for the account, from
one shipped deck template (`templates/deck.html.tmpl`). Each deck comes out as HTML,
one 5760 x 3240 PNG per slide, a PDF, and a PowerPoint file you can upload to Google
Slides. The method is in `skills/pov/references/closing-the-loop.md`. PowerPoint needs
`python-pptx` (`python3 -m pip install --user python-pptx`); without it you still get
the HTML, PNGs and PDF.

## Requirements

**Works best with the dashboard; works without it if you bring your own notes.**
Standalone mode needs headless Chrome (or Chromium) and `perl`, which macOS and most
Linux installs already have.

With the dashboard: it has to be running locally and expose the account intelligence API. The skill
looks for it on port `7777`, then on `7776` (the test instance), trying
`localhost`, `127.0.0.1` and `host.docker.internal` for each. Set
`POV_DASHBOARD_URL` to skip discovery entirely and point it somewhere else —
when that is set it is used as given, with no probing and no fallback. The
endpoints used are listed in
[`skills/pov/references/dashboard-api.md`](skills/pov/references/dashboard-api.md).

If no dashboard is reachable the skill lists every URL it tried, then switches to
standalone mode if you gave it material, or stops and asks for some if you did not.

If **more than one** is reachable it asks which, and will not choose for you. Both
instances answer the health check identically and test data is indistinguishable from
real data in the response, while the last step publishes to the customer's real Drive
folder. Guessing there does not fail loudly; it produces a plausible document in the
right place built from fixtures.

**Your dashboard also has to be new enough.** The plugin drives three
endpoints — `POST /api/customer/:name/pov/context` for the grounded facts,
`POST /api/customer/:name/pov/score` for the conformance gate, and
`POST /api/customer/:name/pov/publish` to write the finished artifact. A
dashboard older than those is reachable but cannot do the job, and the skill
refuses with a message saying so rather than failing somewhere less obvious.

**No model credential is required of you.** The writing happens in your own
Claude Code session — the dashboard supplies the account intelligence and the
grounded research, and grades what you wrote. That split is the whole reason
this is installable by someone who has no cloud project of their own.

It decides that by asking the endpoint, not by comparing a version number. A
version is a label about the software; the endpoint is the software. Anyone
running a locally built dashboard has the API and no release to point at, so a
"version ≥ X" check would turn away the one person who definitely works —
and a future release could ship the route disabled, which the same check would
wave through.

## Changing how the one-pager looks

The one-pager is built from `templates/one-pager.html.tmpl`, which ships in
this repo. That is deliberate: it is what makes two POVs for two different
customers look like the same product rather than two documents that each
happen to follow the same rules.

To use your own, copy it, edit it, and point at the copy:

```bash
export POV_TEMPLATE_PATH=~/my-pov-template.html.tmpl
```

Keep the `{{PLACEHOLDER}}` names — the skill fills those in by name. Everything
else, including the whole stylesheet, is yours to change.

## What's in here

| Path | What |
|---|---|
| `specs/POV-SPEC.md` | The 41 design rules and 43 success criteria |
| `skills/pov/SKILL.md` | The skill |
| `skills/pov/references/dashboard-api.md` | Endpoints the skill consumes |
| `skills/pov/references/humanization.md` | AI-tell checklist, run before any draft ships |
| `skills/pov/references/research-prompts.md` | Generic account-research prompts for standalone mode |
| `templates/one-pager.html.tmpl` | The one-pager template, used in both modes |
| `templates/deck.html.tmpl` | The deck template: design system and twelve slide layouts |
| `skills/pov/references/closing-the-loop.md` | The deck method: the loop, the claims ledger, two decks |
| `skills/pov/references/deck-format.md` | The deck procedure, with every render and check command |
| `skills/pov/references/slide-spec.md` | Slide sizes, colours and the quality check |
| `specs/STANDALONE-SPEC.md` | What standalone mode must do |
| `examples/northwind-logistics/` | A complete worked example, fictional company |

## No executable surface

This plugin ships documentation and a skill. No hooks, no MCP servers, no `bin/`.
Nothing in it runs on install, and a test asserts that stays true — so you can read the
whole thing before you trust it. Standalone mode's checks are shell commands written out
in `SKILL.md`, run by your own session where you can see them. The two files under
`scripts/` are development tools that nothing runs for you.

The long-form POV adds two things that run, and only when you ask for one: a
six-line script inside `templates/deck.html.tmpl` that marks slides whose content
does not fit (it runs in the headless browser rendering the deck), and a short
`python-pptx` script written out in `skills/pov/references/deck-format.md` that your
session runs to assemble the PowerPoint file. Both are in plain sight. ADR-002 has the
reasoning.

## Privacy

No customer data ships in this repo. The worked example is a fictional company. A
test (`test/pov-plugin.test.ts`) scans the whole tree for corporate email addresses,
LinkedIn profile URLs, Drive file IDs, and named real customers, and CI fails if any
appear. `test/pii-scan-mutation.test.ts` proves that scan can actually fail.

## Development

```bash
bun install
bun test
```

Two suites run: a portable one with no external dependency, and rungate's conformity
checks for repo structure and spec drift.

### Test it the way a colleague gets it

```bash
scripts/sandbox.sh                                   # this checkout, fictional notes
scripts/sandbox.sh --material ~/accounts/acme/ --customer "Acme Corp"
scripts/sandbox.sh --source hornjason/pov-plugin     # what GitHub serves today
scripts/sandbox.sh --format deck                     # the long-form POV (decks) instead of the one-pager
```

Every run starts from nothing: a new temporary folder, an empty Claude Code config (no
plugins, settings, memory or skills of yours), and no dashboard (it points the skill at an
address nothing answers on). It installs the plugin from the marketplace the way a
colleague would, runs one POV in standalone mode from the material you name, and checks
what comes out: HTML built from the shipped template with its stylesheet untouched, a
one-page PDF, emails, and a score report that says it is standalone. It uses whatever
model access your shell already has. Results stay in the printed folder.
