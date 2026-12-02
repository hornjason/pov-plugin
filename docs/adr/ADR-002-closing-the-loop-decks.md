---
doc-type: adr
status: accepted
created: 2026-12-02
owner: jason
updated: 2026-12-02
---

# ADR-002 — A second format: the long-form POV (closing-the-loop decks)

## Context

The plugin produces one format: a one-page POV and its emails. Two real
partner engagements were argued a different way, as a loop across about ten
slides in two decks (internal and external), built from one HTML deck
template and delivered as PowerPoint and Google Slides. They landed well.
Jason asked on 2026-12-02 for the plugin to replicate that format as a second
option, using the same template. He called it the longer form of the same
point of view; the one-pager is the form that goes in emails.

The original pipeline was HTML, then Playwright screenshots, then a Python
script assembling a PPTX, then a Drive upload. Playwright needs Node and a
browser download; the plugin promises no executable surface
(`.claude/rules/no-executable-surface.md`).

## Decision

1. **A second format, the long-form POV, chosen by asking for it.** The
   existing format is named the one-page POV, the page that goes in an email
   (Jason, 2026-12-02). "Deck", "slides",
   "PowerPoint", "closing the loop", "internal and external deck". The
   one-pager stays the default. The deck works in both modes (ADR-001): facts
   from the dashboard's context call, or from the user's material plus
   research.
2. **The method ships as a reference** (`skills/pov/references/closing-the-loop.md`):
   the thesis as a gap in the account's own published position, the ten-slide
   spine, the claims ledger first, two decks on one spine, the external deck
   not a redacted internal one, and a cheap test that produces one number as
   the next step. Written without the names of the engagements it came from.
3. **One shipped deck template** (`templates/deck.html.tmpl`): the original
   decks' design system with partner colours turned into two variables in a
   separate `<style id="parties">` block, and twelve slide layouts. The first
   `<style>` block is checked byte for byte, as the one-pager's is.
4. **Rendering uses only headless Chrome**, which the one-pager already
   needs. One slide at a time through a URL fragment (`deck.html#s3`) at
   device scale 3 gives 5760 x 3240 PNGs; print gives a PDF with one page per
   slide. No Node, no Playwright.
5. **PowerPoint uses `python-pptx` when it is installed**, through a short
   script written out in full in `references/deck-format.md` and run by the
   user's own session. When it is missing the skill says so and gives the
   install command; it never installs packages itself.
6. **The overflow check is a six-line script inside the template** that marks
   slides whose content does not fit, read back through `chrome --dump-dom`.
   It runs only inside the headless browser rendering the deck and changes
   nothing visible.
7. **Nothing is published.** The decks are local files. Getting the PPTX into
   Google Slides is an upload the user makes, with instructions in the report.

## Decided by default (reply to reverse)

- The deck procedure lives in `references/deck-format.md` and SKILL.md only
  routes to it, so one-pager runs do not load deck instructions.
- PowerPoint slides are full-bleed images, as in the originals, so the look is
  exact and the text is not editable in PowerPoint. Edit the HTML and
  re-render.
- No dashboard endpoint is used for decks; `/pov/score` grades the one-pager
  format and would mis-grade a deck.

## Consequences

- `no-executable-surface.md` holds in the sense it states (no hooks, MCP,
  `bin/` or install scripts), but the plugin now carries two things that run
  when the user asks for a deck: the inline overflow script in the template,
  and the `python-pptx` script in the procedure. Both are visible in plugin
  text. The README says so.
- Deck checks are shell commands plus a model reviewer; there is no
  deterministic deck grader.
- `scripts/sandbox.sh` gains `--format deck`.

## Rejected

- **Ship the Playwright scripts.** Exact replication of the original, but it
  adds Node and a browser download to every colleague's machine for something
  Chrome already does.
- **Native, editable PowerPoint shapes.** Rebuilding each layout as PowerPoint
  shapes is a second renderer to keep in step with the HTML; the originals
  used images for that reason.
- **Upload to Google Slides from the plugin.** Needs Google credentials the
  plugin does not have and should not ask for.
